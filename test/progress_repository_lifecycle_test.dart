import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:microview/core/database/hive_setup.dart';
import 'package:microview/data/models/child_bit_progress.dart';
import 'package:microview/data/repositories/progress_repository.dart';

/// Unit test cho `ProgressRepository` — phần lifecycle (PACK-4 / TEST-004-ENGINE).
///
/// **Tên file khác pack (`progress_repository_test.dart`)**: nhánh cổng
/// `arena/f249f525-microview` đã có `test/progress_repository_test.dart` (của
/// INTEL-002, test `setIntelligenceLevel`). Đặt tên khác để tránh xung đột
/// add/add khi cổng hợp nhất; nội dung vẫn đúng phạm vi PACK-4.
///
/// Hive tạm (thư mục temp) giống `widget_test.dart`.
void main() {
  late ProgressRepository repo;

  setUpAll(() async {
    final dir = await Directory.systemTemp.createTemp('microview_progress_test');
    Hive.init(dir.path);
    Hive.registerAdapter(ChildBitProgressAdapter());
    await Hive.openBox<ChildBitProgress>(HiveSetup.progressBox);
  });

  tearDownAll(() async {
    try {
      await Hive.close();
      await Hive.deleteFromDisk();
    } catch (_) {
      // Bỏ qua lỗi dọn dẹp trong môi trường test.
    }
  });

  setUp(() async {
    await Hive.box<ChildBitProgress>(HiveSetup.progressBox).clear();
    repo = ProgressRepository();
  });

  group('ProgressRepository.recordView', () {
    test('lần đầu: viewCount = 1, lastViewedAt gần thời điểm gọi', () async {
      await repo.recordView('child_1', 'bit_a');

      final p = repo.getForBit('child_1', 'bit_a')!;
      expect(p.viewCount, 1);
      expect(p.retiredAt, isNull);
      expect(p.currentIntelligenceProgramLevel, 1);
      expect(
        p.lastViewedAt.difference(DateTime.now()).inMilliseconds.abs(),
        lessThan(1000),
      );
    });

    test('viewCount tăng dần + lastViewedAt cập nhật', () async {
      await repo.recordView('child_1', 'bit_a');
      final first = repo.getForBit('child_1', 'bit_a')!.lastViewedAt;

      await Future<void>.delayed(const Duration(milliseconds: 20));
      await repo.recordView('child_1', 'bit_a');

      final second = repo.getForBit('child_1', 'bit_a')!;
      expect(second.viewCount, 2);
      expect(second.lastViewedAt.isAfter(first), isTrue);
    });

    test('mỗi (child, bit) một bản ghi riêng', () async {
      await repo.recordView('child_1', 'bit_a');
      await repo.recordView('child_1', 'bit_b');
      await repo.recordView('child_2', 'bit_a');

      expect(repo.getForBit('child_1', 'bit_a')!.viewCount, 1);
      expect(repo.getForBit('child_1', 'bit_b')!.viewCount, 1);
      expect(repo.getForBit('child_2', 'bit_a')!.viewCount, 1);
      expect(repo.getAllByChild('child_1').length, 2);
      expect(repo.getAllByChild('child_2').length, 1);
    });
  });

  group('ProgressRepository — nghỉ hưu (30 views)', () {
    test('29 views: chưa nghỉ hưu', () async {
      await recordViews(repo, 'child_1', 'bit_a', 29);
      final p = repo.getForBit('child_1', 'bit_a')!;
      expect(p.viewCount, 29);
      expect(p.retiredAt, isNull);
    });

    test('30 views: nghỉ hưu (retiredAt != null)', () async {
      await recordViews(repo, 'child_1', 'bit_a', 30);
      final p = repo.getForBit('child_1', 'bit_a')!;
      expect(p.viewCount, 30);
      expect(p.retiredAt, isNotNull);
    });

    test('retiredAt chỉ ghi 1 lần — view 31, 32 không ghi đè', () async {
      await recordViews(repo, 'child_1', 'bit_a', 30);
      final retiredAt = repo.getForBit('child_1', 'bit_a')!.retiredAt;
      expect(retiredAt, isNotNull);

      await Future<void>.delayed(const Duration(milliseconds: 20));
      await recordViews(repo, 'child_1', 'bit_a', 2);

      final p = repo.getForBit('child_1', 'bit_a')!;
      expect(p.viewCount, 32);
      expect(
        p.retiredAt!.difference(retiredAt!).inMilliseconds.abs(),
        lessThan(1),
        reason: 'retiredAt bị ghi đè ở lượt view sau — phải giữ nguyên',
      );
    });

    test('takePendingRetirements: trả bit vừa nghỉ hưu rồi xóa hàng đợi', () async {
      await recordViews(repo, 'child_1', 'bit_a', 31);

      final pending = repo.takePendingRetirements('child_1');
      expect(pending.length, 1, reason: 'nghỉ hưu 1 lần nhưng hàng đợi bị trùng');
      expect(pending.single.bitId, 'bit_a');
      expect(pending.single.retiredAt, isNotNull);

      expect(repo.takePendingRetirements('child_1'), isEmpty,
          reason: 'takePendingRetirements phải xóa hàng đợi');
    });

    test('getNeedingRetirement: bit đủ 30 views nhưng retiredAt còn null', () async {
      await Hive.box<ChildBitProgress>(HiveSetup.progressBox).put(
        'child_1_bit_x',
        ChildBitProgress(
          childId: 'child_1',
          bitId: 'bit_x',
          viewCount: 30,
          lastViewedAt: DateTime(2026, 1, 1),
        ),
      );
      await Hive.box<ChildBitProgress>(HiveSetup.progressBox).put(
        'child_1_bit_y',
        ChildBitProgress(
          childId: 'child_1',
          bitId: 'bit_y',
          viewCount: 29,
          lastViewedAt: DateTime(2026, 1, 1),
        ),
      );

      final needing = repo.getNeedingRetirement('child_1');
      expect(needing.single.bitId, 'bit_x');
    });
  });

  group('ProgressRepository.extendRetirement', () {
    test('hủy nghỉ hưu: retiredAt = null, viewCount về 20', () async {
      await recordViews(repo, 'child_1', 'bit_a', 30);
      expect(repo.getForBit('child_1', 'bit_a')!.retiredAt, isNotNull);

      await repo.extendRetirement('child_1', 'bit_a');

      final p = repo.getForBit('child_1', 'bit_a')!;
      expect(p.retiredAt, isNull);
      expect(p.viewCount, 20);
    });

    test('viewCount <= 20: giữ nguyên viewCount', () async {
      await recordViews(repo, 'child_1', 'bit_a', 15);

      await repo.extendRetirement('child_1', 'bit_a');

      final p = repo.getForBit('child_1', 'bit_a')!;
      expect(p.viewCount, 15);
      expect(p.retiredAt, isNull);
    });

    test('bit chưa có tiến độ: no-op, không throw', () async {
      await repo.extendRetirement('child_1', 'missing');
      expect(repo.getForBit('child_1', 'missing'), isNull);
    });

    test('học thêm 10 lượt sau extendRetirement → nghỉ hưu lại', () async {
      await recordViews(repo, 'child_1', 'bit_a', 30);
      // Dọn hàng đợi pending của lần nghỉ hưu đầu (kịch bản chuẩn UI:
      // prompt "Nghỉ hưu?" hiện trước rồi user mới chọn extend).
      expect(repo.takePendingRetirements('child_1').single.bitId, 'bit_a');

      await repo.extendRetirement('child_1', 'bit_a');
      expect(repo.getForBit('child_1', 'bit_a')!.viewCount, 20);

      await recordViews(repo, 'child_1', 'bit_a', 10);

      final p = repo.getForBit('child_1', 'bit_a')!;
      expect(p.viewCount, 30);
      expect(p.retiredAt, isNotNull);
      expect(repo.takePendingRetirements('child_1').single.bitId, 'bit_a');
    });

    // TEST-004 BUG #2 — ĐÃ FIX: extendRetirement phải tự dọn hàng đợi pending,
    // bit vừa gỡ nghỉ hưu không được còn nằm trong prompt "Nghỉ hưu?" (tránh
    // đẩy trùng bitId khi học thêm và nghỉ hưu lần nữa).
    test('extendRetirement tự dọn hàng đợi pending (không cần take trước)', () async {
      await recordViews(repo, 'child_1', 'bit_a', 30);
      expect(repo.getForBit('child_1', 'bit_a')!.retiredAt, isNotNull);

      await repo.extendRetirement('child_1', 'bit_a');

      // Hàng đợi pending đã được dọn bởi chính extendRetirement.
      expect(repo.takePendingRetirements('child_1'), isEmpty);

      // Học thêm 10 lượt → nghỉ hưu lại, hàng đợi KHÔNG trùng bitId.
      await recordViews(repo, 'child_1', 'bit_a', 10);
      final pending = repo.takePendingRetirements('child_1');
      expect(pending.length, 1);
      expect(pending.single.bitId, 'bit_a');
    });
  });

  group('ProgressRepository.unlockNextIntelligenceLevel', () {
    test('1 → 10 dần, trần 10', () async {
      await repo.recordView('child_1', 'bit_a');
      expect(repo.getForBit('child_1', 'bit_a')!.currentIntelligenceProgramLevel, 1);

      for (var expected = 2; expected <= 10; expected++) {
        final level = await repo.unlockNextIntelligenceLevel('child_1', 'bit_a');
        expect(level, expected);
        expect(
          repo.getForBit('child_1', 'bit_a')!.currentIntelligenceProgramLevel,
          expected,
        );
      }

      expect(await repo.unlockNextIntelligenceLevel('child_1', 'bit_a'), 10,
          reason: 'vượt trần 10 phải giữ ở 10');
      expect(repo.getForBit('child_1', 'bit_a')!.currentIntelligenceProgramLevel, 10);
    });

    test('bit chưa có tiến độ: trả 0', () async {
      expect(await repo.unlockNextIntelligenceLevel('child_1', 'missing'), 0);
    });
  });

  group('ProgressRepository — helper còn lại', () {
    test('getReintroducible: chỉ bit nghỉ hưu quá 30 ngày', () async {
      final now = DateTime.now();
      await Hive.box<ChildBitProgress>(HiveSetup.progressBox).put(
        'child_1_old',
        ChildBitProgress(
          childId: 'child_1',
          bitId: 'old',
          viewCount: 30,
          retiredAt: now.subtract(const Duration(days: 31)),
          lastViewedAt: now,
        ),
      );
      await Hive.box<ChildBitProgress>(HiveSetup.progressBox).put(
        'child_1_new',
        ChildBitProgress(
          childId: 'child_1',
          bitId: 'new',
          viewCount: 30,
          retiredAt: now,
          lastViewedAt: now,
        ),
      );

      final reintroducible = repo.getReintroducible('child_1');
      expect(reintroducible.single.bitId, 'old');
    });

    test('getSummary: đếm đúng 4 phase', () {
      final summary = repo.getSummary([
        ChildBitProgress(
          childId: 'c',
          bitId: 'a',
          viewCount: 5,
          lastViewedAt: DateTime(2026, 1, 1),
        ),
        ChildBitProgress(
          childId: 'c',
          bitId: 'b',
          viewCount: 20,
          lastViewedAt: DateTime(2026, 1, 1),
        ),
        ChildBitProgress(
          childId: 'c',
          bitId: 'd',
          viewCount: 28,
          lastViewedAt: DateTime(2026, 1, 1),
        ),
        ChildBitProgress(
          childId: 'c',
          bitId: 'e',
          viewCount: 40,
          retiredAt: DateTime(2026, 1, 1),
          lastViewedAt: DateTime(2026, 1, 1),
        ),
      ]);

      expect(summary.newCount, 1);
      expect(summary.learningCount, 1);
      expect(summary.retiringCount, 1);
      expect(summary.archivedCount, 1);
      expect(summary.total, 4);
    });
  });
}

/// Ghi `n` lượt xem cho một bit (recordView là async).
Future<void> recordViews(
  ProgressRepository repo,
  String childId,
  String bitId,
  int n,
) async {
  for (var i = 0; i < n; i++) {
    await repo.recordView(childId, bitId);
  }
}
