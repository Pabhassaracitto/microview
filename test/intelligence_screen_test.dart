import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:microview/app.dart';
import 'package:microview/core/database/hive_setup.dart';
import 'package:microview/data/models/bit.dart';
import 'package:microview/data/models/child_bit_progress.dart';
import 'package:microview/data/models/child_profile.dart';
import 'package:microview/data/models/intelligence_program.dart';
import 'package:microview/data/repositories/profile_repository.dart';
import 'package:microview/data/repositories/progress_repository.dart';
import 'package:microview/presentation/screens/intelligence/intelligence_screen.dart';

/// Widget test cho `IntelligenceScreen` (AC-24 + AC-25 / INTEL-002)
/// (PACK-26 / WTST-026-WIDGETTESTS).
void main() {
  late Directory tempDir;

  setUpAll(() async {
    tempDir =
        await Directory.systemTemp.createTemp('microview_intel_screen_test');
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
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(ChildProfileAdapter());
    }
    if (!Hive.isAdapterRegistered(4)) {
      Hive.registerAdapter(BitSourceAdapter());
    }
    if (!Hive.isAdapterRegistered(5)) {
      Hive.registerAdapter(BitPhaseAdapter());
    }
    await Hive.openBox<Bit>(HiveSetup.bitsBox, bytes: Uint8List(0));
    await Hive.openBox<ChildProfile>(HiveSetup.profilesBox, bytes: Uint8List(0));
    await Hive.openBox<ChildBitProgress>(
      HiveSetup.progressBox,
      bytes: Uint8List(0),
    );
    await Hive.openBox(HiveSetup.settingsBox, bytes: Uint8List(0));
  });

  setUp(() async {
    await HiveSetup.clearAll();
  });

  tearDownAll(() async {
    try {
      await Hive.close();
      await tempDir.delete(recursive: true);
    } catch (_) {
      // Bỏ qua lỗi dọn dẹp trong môi trường test.
    }
  });

  Bit makeBit({
    required String id,
    required String realmId,
    required String categoryId,
    required String nameVi,
    int factCount = 3,
  }) {
    return Bit(
      id: id,
      realmId: realmId,
      categoryId: categoryId,
      nameVi: nameVi,
      imagePath: 'assets/bits/biology/insects/bio_insect_ant_001.webp',
      intelligencePrograms: List<IntelligenceProgram>.generate(
        factCount,
        (i) => IntelligenceProgram(
          level: i + 1,
          fact: 'Sự thật ${i + 1} của $nameVi.',
        ),
      ),
      createdAt: DateTime(2026, 1, 1),
    );
  }

  testWidgets('chưa có hồ sơ: hiển thị thông báo Chưa có hồ sơ', (tester) async {
    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: IntelligenceScreen()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Chương trình thông minh'), findsOneWidget);
    expect(find.text('Chưa có hồ sơ'), findsOneWidget);
  });

  testWidgets(
      'hiển thị danh sách bit của danh mục active + Level x/10 + lượt xem + progress bar',
      (tester) async {
    await Hive.box<Bit>(HiveSetup.bitsBox).putAll({
      'ant': makeBit(
          id: 'ant',
          realmId: 'biology',
          categoryId: 'insects',
          nameVi: 'Con kiến'),
      'bee': makeBit(
          id: 'bee',
          realmId: 'biology',
          categoryId: 'insects',
          nameVi: 'Ong mật'),
      'dolphin': makeBit(
          id: 'dolphin',
          realmId: 'biology',
          categoryId: 'mammals',
          nameVi: 'Cá heo'),
    });

    await ProfileRepository().create(
      ChildProfile(
        id: 'child_1',
        name: 'Bé Lam',
        birthDate: DateTime(2023, 5, 1),
        activeCategoryIds: ['insects'],
        createdAt: DateTime(2026, 1, 1),
      ),
    );

    await Hive.box<ChildBitProgress>(HiveSetup.progressBox).put(
      'child_1_bee',
      ChildBitProgress(
        childId: 'child_1',
        bitId: 'bee',
        viewCount: 18,
        currentIntelligenceProgramLevel: 5,
        lastViewedAt: DateTime(2026, 12, 10),
      ),
    );

    await tester.pumpWidget(const ProviderScope(child: MicroView()));
    await tester.pumpAndSettle();

    // Điều hướng từ HomeScreen sang IntelligenceScreen qua icon trường học.
    await tester.tap(find.byIcon(Icons.school));
    await tester.pumpAndSettle();

    expect(find.text('Chương trình thông minh'), findsOneWidget);
    expect(find.text('Côn trùng'), findsOneWidget);
    expect(find.text('2 Bits'), findsOneWidget);

    // Bit chưa học -> mặc định Level 1/10, 0 lượt xem.
    expect(find.text('Con kiến'), findsOneWidget);
    expect(find.text('🌿 Level 1/10 • 0 lượt xem'), findsOneWidget);

    // Bit đã có tiến độ -> Level 5/10, 18 lượt xem.
    expect(find.text('Ong mật'), findsOneWidget);
    expect(find.text('🌿 Level 5/10 • 18 lượt xem'), findsOneWidget);
    expect(find.text('3 dữ kiện có sẵn trong thẻ này'), findsNWidgets(2));

    // Danh mục chưa active không xuất hiện.
    expect(find.text('Cá heo'), findsNothing);

    // Kiểm tra giá trị thanh tiến trình (0.1 và 0.5).
    final bars = tester
        .widgetList<LinearProgressIndicator>(
            find.byType(LinearProgressIndicator))
        .toList();
    expect(bars.length, 2);
    expect(bars[0].value, closeTo(0.1, 1e-6));
    expect(bars[1].value, closeTo(0.5, 1e-6));
  });

  testWidgets('tap vào dòng bit mở dialog chỉnh Level (INTEL-002): Hủy giữ nguyên, Lưu cập nhật UI & Hive',
      (tester) async {
    await Hive.box<Bit>(HiveSetup.bitsBox).put(
      'ant',
      makeBit(
          id: 'ant',
          realmId: 'biology',
          categoryId: 'insects',
          nameVi: 'Con kiến'),
    );
    await ProfileRepository().create(
      ChildProfile(
        id: 'child_1',
        name: 'Bé Lam',
        birthDate: DateTime(2023, 5, 1),
        activeCategoryIds: ['insects'],
        createdAt: DateTime(2026, 1, 1),
      ),
    );

    await tester.pumpWidget(
      const ProviderScope(
        child: MaterialApp(home: IntelligenceScreen()),
      ),
    );
    await tester.pumpAndSettle();

    // 1. Tap dòng bit -> dialog chỉnh Level mở ra.
    await tester.tap(find.text('Con kiến'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsOneWidget);
    expect(find.text('Chỉnh Level: Con kiến'), findsOneWidget);
    expect(find.text('Level 1/10'), findsOneWidget);
    expect(find.byType(Slider), findsOneWidget);
    expect(find.widgetWithText(TextButton, 'Hủy'), findsOneWidget);
    expect(find.widgetWithText(TextButton, 'Lưu'), findsOneWidget);

    // Kéo Slider sang phải nhưng bấm Hủy -> không lưu.
    await tester.drag(find.byType(Slider), const Offset(600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Level 10/10'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Hủy'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('🌿 Level 1/10 • 0 lượt xem'), findsOneWidget);
    expect(ProgressRepository().getForBit('child_1', 'ant'), isNull);

    // 2. Mở lại dialog, kéo Slider lên 10 và bấm Lưu -> cập nhật Hive + progress bar.
    await tester.tap(find.text('Con kiến'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Slider), const Offset(600, 0));
    await tester.pumpAndSettle();
    expect(find.text('Level 10/10'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Lưu'));
    await tester.pumpAndSettle();

    expect(find.byType(AlertDialog), findsNothing);
    expect(find.text('🌿 Level 10/10 • 0 lượt xem'), findsOneWidget);

    final bar = tester.widget<LinearProgressIndicator>(
      find.byType(LinearProgressIndicator),
    );
    expect(bar.value, closeTo(1.0, 1e-6));
    expect(
      ProgressRepository()
          .getForBit('child_1', 'ant')!
          .currentIntelligenceProgramLevel,
      10,
    );
  });
}
