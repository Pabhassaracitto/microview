import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:microview/core/database/hive_setup.dart';
import 'package:microview/data/models/bit.dart';
import 'package:microview/data/models/child_bit_progress.dart';
import 'package:microview/data/models/intelligence_program.dart';
import 'package:microview/domain/bit_lifecycle_service.dart';
import 'package:microview/presentation/screens/dashboard/stats_panel.dart';
import 'package:microview/presentation/screens/dashboard/stats_provider.dart';

/// PACK-38 / STAT-038-STATS — dashboard thống kê thật.
///
/// 3 lớp kiểm: (1) bộ gom thuần với dữ liệu giả (ngưỡng phase, tổng lượt
/// xem, hộp rỗng, lọc theo trẻ, realm); (2) `StatsStore` đọc 3 box Hive
/// thật + phát lại khi dữ liệu đổi; (3) `StatsPanel` render số liệu thật.
void main() {
  late Directory tempDir;
  late StatsAggregator aggregator;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('microview_stats_test');
    Hive.init(tempDir.path);
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(IntelligenceProgramAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(BitAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(ChildBitProgressAdapter());
    }
    if (!Hive.isAdapterRegistered(4)) {
      Hive.registerAdapter(BitSourceAdapter());
    }
    if (!Hive.isAdapterRegistered(5)) {
      Hive.registerAdapter(BitPhaseAdapter());
    }
    await Hive.openBox<Bit>(HiveSetup.bitsBox);
    await Hive.openBox<ChildBitProgress>(HiveSetup.progressBox);
    await Hive.openBox(HiveSetup.settingsBox);
  });

  setUp(() async {
    await Hive.box<Bit>(HiveSetup.bitsBox).clear();
    await Hive.box<ChildBitProgress>(HiveSetup.progressBox).clear();
    await Hive.box(HiveSetup.settingsBox).clear();
    aggregator = StatsAggregator();
  });

  tearDownAll(() async {
    try {
      await Hive.close();
      await tempDir.delete(recursive: true);
    } catch (_) {
      // Bỏ qua lỗi dọn dẹp trong môi trường test.
    }
  });

  group('StatsAggregator — dữ liệu giả', () {
    test('đếm phase đúng ngưỡng và tổng lượt xem đúng', () {
      final bits = [
        _bit('b1', 'biology'),
        _bit('b2', 'biology'),
        _bit('b3', 'music'),
        _bit('b4', 'music'),
        _bit('b5', 'music'),
        _bit('b6', 'science'),
        _bit('b7', 'science'),
        _bit('b8', 'biology'),
      ];
      final progress = [
        _progress('child_1', 'b1', 10), // 🌱 biên trên
        _progress('child_1', 'b2', 11), // 📖 biên dưới
        _progress('child_1', 'b3', 25), // 📖 biên trên
        _progress('child_1', 'b4', 26), // 🎓 biên dưới
        _progress('child_1', 'b5', 30), // 🎓 biên trên (chưa retiredAt)
        _progress('child_1', 'b6', 31), // ✅ 31+
        _progress('child_1', 'b7', 30,
            retiredAt: DateTime(2026, 2, 1)), // ✅ đã nghỉ hưu
        _progress('child_2', 'b8', 5), // trẻ khác — phải bị loại
      ];

      final snapshot = aggregator.aggregate(
        childId: 'child_1',
        progress: progress,
        bits: bits,
      );

      expect(snapshot.totalViews, 10 + 11 + 25 + 26 + 30 + 31 + 30);
      expect(snapshot.trackedBits, 7);
      expect(snapshot.catalogBits, 8);
      expect(snapshot.phaseCounts, <BitPhase, int>{
        BitPhase.newBit: 1,
        BitPhase.learning: 2,
        BitPhase.retiring: 2,
        BitPhase.archived: 2,
      });

      // Nhóm theo realm: sắp theo lượt xem giảm dần.
      expect(
        snapshot.byRealm.map((realm) => realm.realmId).toList(),
        ['music', 'science', 'biology'],
      );
      final music = snapshot.byRealm.first;
      expect(music.label, 'Âm nhạc');
      expect(music.emoji, '🎵');
      expect(music.bitCount, 3);
      expect(music.totalViews, 25 + 26 + 30);
      expect(music.trackedBits, 3);
      // b8 chưa học vẫn được đếm trong thư viện của realm.
      expect(snapshot.byRealm.last.bitCount, 3);
      expect(snapshot.byRealm.last.trackedBits, 2);
    });

    test('hộp rỗng không crash — mọi số về 0, đủ 4 phase', () {
      final snapshot = aggregator.aggregate(childId: 'child_1');

      expect(snapshot.totalViews, 0);
      expect(snapshot.trackedBits, 0);
      expect(snapshot.catalogBits, 0);
      expect(snapshot.byRealm, isEmpty);
      expect(snapshot.hasAnyData, isFalse);
      for (final phase in BitPhase.values) {
        expect(snapshot.countFor(phase), 0);
      }
      expect(StatsSnapshot.empty.countFor(BitPhase.archived), 0);
    });

    test('chỉ gom tiến độ của hồ sơ active', () {
      final snapshot = aggregator.aggregate(
        childId: 'child_1',
        progress: [
          _progress('child_1', 'b1', 3),
          _progress('child_2', 'b1', 99),
        ],
        bits: [_bit('b1', 'biology')],
      );

      expect(snapshot.totalViews, 3);
      expect(snapshot.trackedBits, 1);
      expect(snapshot.countFor(BitPhase.newBit), 1);
      expect(snapshot.byRealm.single.totalViews, 3);
    });

    test('childId null → gom mọi bản ghi (không lọc)', () {
      final snapshot = aggregator.aggregate(progress: [
        _progress('child_1', 'b1', 3),
        _progress('child_2', 'b1', 4),
      ]);

      expect(snapshot.totalViews, 7);
      expect(snapshot.trackedBits, 2);
    });

    test('Bit chưa học vẫn đếm trong thư viện và nhóm realm', () {
      final snapshot = aggregator.aggregate(
        childId: 'child_1',
        progress: [_progress('child_1', 'b1', 5)],
        bits: [
          _bit('b1', 'biology'),
          _bit('b2', 'biology'),
          _bit('b3', 'music'),
        ],
      );

      expect(snapshot.catalogBits, 3);
      expect(snapshot.trackedBits, 1);
      expect(snapshot.byRealm.length, 2);
      expect(
        snapshot.byRealm.firstWhere((realm) => realm.realmId == 'biology').bitCount,
        2,
      );
      expect(
        snapshot.byRealm.firstWhere((realm) => realm.realmId == 'music').trackedBits,
        0,
      );
    });

    test('tiến độ của Bit đã xóa khỏi thư viện không mất, gom "Chưa phân loại"',
        () {
      final snapshot = aggregator.aggregate(
        childId: 'child_1',
        progress: [_progress('child_1', 'ghost', 3)],
        bits: [_bit('b1', 'biology')],
      );

      expect(snapshot.totalViews, 3);
      expect(snapshot.trackedBits, 1);
      final orphan =
          snapshot.byRealm.firstWhere((realm) => realm.realmId == 'unknown');
      expect(orphan.label, 'Chưa phân loại');
      expect(orphan.bitCount, 0);
      expect(orphan.totalViews, 3);
    });

    test('phase luôn khớp BitLifecycleService.getPhase (một nguồn sự thật)',
        () {
      final lifecycle = BitLifecycleService();
      for (final views in <int>[0, 1, 10, 11, 25, 26, 30, 31, 50]) {
        final snapshot = aggregator.aggregate(
          childId: 'child_1',
          progress: [_progress('child_1', 'b1', views)],
        );
        expect(snapshot.countFor(lifecycle.getPhase(views, null)), 1,
            reason: '$views lượt xem');
        expect(snapshot.totalViews, views);
      }

      final retired = aggregator.aggregate(
        childId: 'child_1',
        progress: [
          _progress('child_1', 'b1', 12, retiredAt: DateTime(2026, 3, 1)),
        ],
      );
      expect(retired.countFor(BitPhase.archived), 1);
      expect(retired.countFor(BitPhase.learning), 0);
    });
  });

  group('StatsStore — đọc Hive thật', () {
    test('snapshot đọc active_profile_id + bitsBox + progressBox', () async {
      await Hive.box(HiveSetup.settingsBox).put('active_profile_id', 'child_1');
      await Hive.box<Bit>(HiveSetup.bitsBox).putAll({
        'b1': _bit('b1', 'biology'),
        'b2': _bit('b2', 'music'),
      });
      await Hive.box<ChildBitProgress>(HiveSetup.progressBox).putAll({
        'child_1_b1': _progress('child_1', 'b1', 12),
        'child_2_b2': _progress('child_2', 'b2', 99),
      });

      final snapshot = StatsStore(aggregator: aggregator).snapshot();

      expect(snapshot.totalViews, 12);
      expect(snapshot.trackedBits, 1);
      expect(snapshot.catalogBits, 2);
      expect(snapshot.countFor(BitPhase.learning), 1);
      expect(snapshot.byRealm.length, 2);
    });

    test('watch phát lại thống kê khi progressBox đổi (real-time)', () async {
      await Hive.box(HiveSetup.settingsBox).put('active_profile_id', 'child_1');
      await Hive.box<Bit>(HiveSetup.bitsBox).put('b1', _bit('b1', 'biology'));

      final store = StatsStore(aggregator: aggregator);
      final first = Completer<StatsSnapshot>();
      final updated = Completer<StatsSnapshot>();
      final subscription = store.watch().listen((snapshot) {
        if (!first.isCompleted) {
          first.complete(snapshot);
        } else if (snapshot.totalViews > 0 && !updated.isCompleted) {
          updated.complete(snapshot);
        }
      });
      addTearDown(subscription.cancel);

      final initial = await first.future.timeout(const Duration(seconds: 5));
      expect(initial.totalViews, 0);
      expect(initial.catalogBits, 1);

      // Đợi generator kịp gắn listener vào box.watch() sau lần yield đầu.
      await Future<void>.delayed(const Duration(milliseconds: 10));
      await Hive.box<ChildBitProgress>(HiveSetup.progressBox)
          .put('child_1_b1', _progress('child_1', 'b1', 7));

      final snapshot = await updated.future.timeout(const Duration(seconds: 5));
      expect(snapshot.totalViews, 7);
      expect(snapshot.trackedBits, 1);
      expect(snapshot.countFor(BitPhase.newBit), 1);
    });
  });

  group('StatsPanel', () {
    testWidgets('hiển thị số liệu thật, không hardcode', (tester) async {
      await Hive.box(HiveSetup.settingsBox).put('active_profile_id', 'child_1');
      await Hive.box<Bit>(HiveSetup.bitsBox).put('b1', _bit('b1', 'biology'));
      await Hive.box<ChildBitProgress>(HiveSetup.progressBox)
          .put('child_1_b1', _progress('child_1', 'b1', 12));

      await tester.pumpWidget(const ProviderScope(
        child: MaterialApp(
          home: Scaffold(
            body: SingleChildScrollView(child: StatsPanel()),
          ),
        ),
      ));
      await tester.pumpAndSettle();

      expect(find.text('📊 Thống kê học tập'), findsOneWidget);
      expect(find.text('12'), findsOneWidget); // tổng lượt xem
      expect(find.text('📖 1'), findsOneWidget); // 12 lượt → đang học
      expect(find.textContaining('Sinh học • 12 lượt'), findsOneWidget);
      expect(find.byType(Chip), findsOneWidget);
    });
  });
}

Bit _bit(String id, String realmId) {
  return Bit(
    id: id,
    realmId: realmId,
    categoryId: 'insects',
    nameVi: 'Bit $id',
    imagePath: 'assets/bits/biology/insects/$id.webp',
    intelligencePrograms: [
      IntelligenceProgram(level: 1, fact: 'Sự thật về $id'),
    ],
    createdAt: DateTime(2026, 1, 1),
  );
}

ChildBitProgress _progress(
  String childId,
  String bitId,
  int viewCount, {
  DateTime? retiredAt,
}) {
  return ChildBitProgress(
    childId: childId,
    bitId: bitId,
    viewCount: viewCount,
    retiredAt: retiredAt,
    lastViewedAt: DateTime(2026, 1, 1),
  );
}
