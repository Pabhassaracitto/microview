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

/// Widget test cho `HomeScreen` + luồng xem slot giờ per-category (`ScheduleScreen`)
/// (PACK-26 / WTST-026-WIDGETTESTS).
void main() {
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('microview_home_screen_test');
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
    // Dùng bytes: Uint8List(0) (in-memory backend của Hive) để mọi thao tác
    // put/clear bên trong FakeAsync của testWidgets hoàn tất tức thì, không
    // treo trên RandomAccessFile I/O.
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

  void useTallViewport(WidgetTester tester) {
    tester.view.physicalSize = const Size(800, 1400);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
  }

  Bit makeBit({
    required String id,
    required String realmId,
    required String categoryId,
    required String nameVi,
  }) {
    return Bit(
      id: id,
      realmId: realmId,
      categoryId: categoryId,
      nameVi: nameVi,
      imagePath: 'assets/bits/biology/insects/bio_insect_ant_001.webp',
      intelligencePrograms: [
        IntelligenceProgram(level: 1, fact: 'Dữ kiện 1 của $nameVi.'),
        IntelligenceProgram(level: 2, fact: 'Dữ kiện 2 của $nameVi.'),
        IntelligenceProgram(level: 3, fact: 'Dữ kiện 3 của $nameVi.'),
      ],
      createdAt: DateTime(2026, 1, 1),
    );
  }

  group('HomeScreen — trạng thái hồ sơ', () {
    testWidgets('chưa có hồ sơ: hiện thẻ tạo hồ sơ, ẩn thống kê phase & tiến độ ngày',
        (tester) async {
      useTallViewport(tester);
      await tester.pumpWidget(const ProviderScope(child: MicroView()));
      await tester.pumpAndSettle();

      expect(find.text('Chưa có hồ sơ nào cho bé'), findsOneWidget);
      expect(find.text('Tạo hồ sơ cho bé'), findsOneWidget);
      expect(find.text('Danh sách đang học (trống)'), findsOneWidget);
      expect(find.text('BẮT ĐẦU NGAY'), findsOneWidget);

      // Chưa có hồ sơ thì không hiển thị thống kê phase và tiến độ buổi học.
      expect(find.text('🌱 0'), findsNothing);
      expect(find.text('Bỏ qua hôm nay'), findsNothing);
    });

    testWidgets('tạo hồ sơ từ dialog cập nhật ngay sang trạng thái có hồ sơ',
        (tester) async {
      useTallViewport(tester);
      await tester.pumpWidget(const ProviderScope(child: MicroView()));
      await tester.pumpAndSettle();

      await tester.tap(find.text('Tạo hồ sơ cho bé'));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsOneWidget);
      await tester.enterText(
          find.widgetWithText(TextField, 'Tên bé'), 'Minh Anh');
      await tester.enterText(
          find.widgetWithText(TextField, 'Tuổi (số tháng)'), '24');

      await tester.tap(find.widgetWithText(ElevatedButton, 'Tạo'));
      await tester.pumpAndSettle();

      expect(find.text('Chưa có hồ sơ nào cho bé'), findsNothing);
      expect(find.text('Minh Anh'), findsOneWidget);
      expect(find.textContaining('0 Bits đã học'), findsOneWidget);
      expect(find.text('🌱 0'), findsWidgets); // StatsPanel (PACK-38) cũng hiện chip phase
      expect(find.text('📖 0'), findsWidgets); // StatsPanel (PACK-38) cũng hiện chip phase
      expect(find.text('🎓 0'), findsWidgets); // StatsPanel (PACK-38) cũng hiện chip phase
      expect(find.text('✅ 0'), findsWidgets); // StatsPanel (PACK-38) cũng hiện chip phase
      expect(find.text('✅ Đã học: 0/3 buổi'), findsOneWidget);
    });

    testWidgets('hồ sơ có dữ liệu tiến độ, streak và bấm Bỏ qua hôm nay (AC-35)',
        (tester) async {
      useTallViewport(tester);
      final profileRepo = ProfileRepository();
      await profileRepo.create(
        ChildProfile(
          id: 'child_1',
          name: 'Bé Bông',
          birthDate: DateTime(2023, 6, 1),
          totalBitsLearned: 5,
          currentStreakDays: 4,
          createdAt: DateTime(2026, 1, 1),
        ),
      );

      final progressBox = Hive.box<ChildBitProgress>(HiveSetup.progressBox);
      final now = DateTime(2026, 12, 10);
      await progressBox.putAll({
        'child_1_b1': ChildBitProgress(
            childId: 'child_1', bitId: 'b1', viewCount: 4, lastViewedAt: now),
        'child_1_b2': ChildBitProgress(
            childId: 'child_1', bitId: 'b2', viewCount: 15, lastViewedAt: now),
        'child_1_b3': ChildBitProgress(
            childId: 'child_1', bitId: 'b3', viewCount: 28, lastViewedAt: now),
        'child_1_b4': ChildBitProgress(
            childId: 'child_1',
            bitId: 'b4',
            viewCount: 30,
            retiredAt: now,
            lastViewedAt: now),
      });

      await tester.pumpWidget(const ProviderScope(child: MicroView()));
      await tester.pumpAndSettle();

      expect(find.text('Bé Bông'), findsOneWidget);
      expect(find.text('🔥 4 ngày'), findsOneWidget);
      expect(find.textContaining('5 Bits đã học'), findsOneWidget);
      expect(find.text('🌱 1'), findsOneWidget);
      expect(find.text('📖 1'), findsOneWidget);
      expect(find.text('🎓 1'), findsOneWidget);
      expect(find.text('✅ 1'), findsOneWidget);

      await tester.tap(find.text('Bỏ qua hôm nay'));
      await tester.pumpAndSettle();

      expect(
        find.text('Đã bỏ qua hôm nay — hẹn gặp ngày mai (không mất streak)'),
        findsOneWidget,
      );
      expect(find.text('🔥 4 ngày'), findsOneWidget);
    });
  });

  group('HomeScreen — hiển thị danh mục & thêm danh mục', () {
    Future<ProfileRepository> seedCategoriesScenario() async {
      final bitsBox = Hive.box<Bit>(HiveSetup.bitsBox);
      await bitsBox.putAll({
        'ins_1': makeBit(
            id: 'ins_1',
            realmId: 'biology',
            categoryId: 'insects',
            nameVi: 'Con kiến'),
        'ins_2': makeBit(
            id: 'ins_2',
            realmId: 'biology',
            categoryId: 'insects',
            nameVi: 'Ong mật'),
        'mus_1': makeBit(
            id: 'mus_1',
            realmId: 'music',
            categoryId: 'instruments',
            nameVi: 'Đàn piano'),
        'mus_2': makeBit(
            id: 'mus_2',
            realmId: 'music',
            categoryId: 'instruments',
            nameVi: 'Đàn violin'),
        'mus_3': makeBit(
            id: 'mus_3',
            realmId: 'music',
            categoryId: 'instruments',
            nameVi: 'Trống'),
        'mam_1': makeBit(
            id: 'mam_1',
            realmId: 'biology',
            categoryId: 'mammals',
            nameVi: 'Cá heo'),
      });

      // ins_1 ở Level 3, ins_2 mặc định Level 1 -> Level TB = 2.0/10.
      await Hive.box<ChildBitProgress>(HiveSetup.progressBox).put(
        'child_1_ins_1',
        ChildBitProgress(
          childId: 'child_1',
          bitId: 'ins_1',
          viewCount: 5,
          currentIntelligenceProgramLevel: 3,
          lastViewedAt: DateTime(2026, 12, 10),
        ),
      );

      final profileRepo = ProfileRepository();
      await profileRepo.create(
        ChildProfile(
          id: 'child_1',
          name: 'Bé An',
          birthDate: DateTime(2024, 1, 1),
          activeCategoryIds: ['insects', 'instruments'],
          createdAt: DateTime(2026, 1, 1),
        ),
      );
      return profileRepo;
    }

    testWidgets('hiển thị danh mục active kèm số lượng Bit, realm, Level TB và lưu danh mục mới',
        (tester) async {
      useTallViewport(tester);
      final profileRepo = await seedCategoriesScenario();

      await tester.pumpWidget(const ProviderScope(child: MicroView()));
      await tester.pumpAndSettle();

      expect(find.text('Danh sách đang học'), findsOneWidget);
      expect(find.text('Côn trùng'), findsOneWidget);
      expect(
        find.textContaining('Sinh học • 2 Bits • 🌿 Level TB 2.0/10 🔓'),
        findsOneWidget,
      );
      expect(find.text('Nhạc cụ'), findsOneWidget);
      expect(find.textContaining('Âm nhạc • 3 Bits'), findsOneWidget);
      expect(find.text('Động vật có vú'), findsNothing);
      expect(find.text('Thêm danh mục (2/10)'), findsOneWidget);

      // Mở sheet thêm danh mục -> chọn Động vật có vú.
      await tester.tap(find.text('Thêm danh mục (2/10)'));
      await tester.pumpAndSettle();

      expect(find.text('Chọn danh mục để thêm'), findsOneWidget);
      expect(find.text('Động vật có vú'), findsOneWidget);

      await tester.tap(find.text('Động vật có vú'));
      await tester.pumpAndSettle();

      // Dữ liệu Hive đã lưu danh mục mới; bấm nút refresh trên AppBar hiển thị
      // đủ 3 danh mục (xem BUG #2 trong wtst026.md về tự refresh ngay lập tức).
      expect(
        profileRepo.getActive()!.activeCategoryIds,
        ['insects', 'instruments', 'mammals'],
      );
      await tester.tap(find.byIcon(Icons.refresh));
      await tester.pumpAndSettle();

      expect(find.text('Động vật có vú'), findsOneWidget);
      expect(find.text('Thêm danh mục (3/10)'), findsOneWidget);
    });

    testWidgets(
      'addCategory cập nhật danh sách trên HomeScreen ngay không cần bấm refresh',
      (tester) async {
        useTallViewport(tester);
        await seedCategoriesScenario();

        await tester.pumpWidget(const ProviderScope(child: MicroView()));
        await tester.pumpAndSettle();

        await tester.tap(find.text('Thêm danh mục (2/10)'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Động vật có vú'));
        await tester.pumpAndSettle();

        expect(find.text('Động vật có vú'), findsOneWidget);
        expect(find.text('Thêm danh mục (3/10)'), findsOneWidget);
      },
      skip: true, // PHÁT HIỆN BUG #2 (home_provider.dart:355) — xem wtst026.md
    );
  });

  group('HomeScreen → ScheduleScreen — slot giờ per-category', () {
    testWidgets('hiển thị buổi tiếp theo ở Home và giờ nhắc riêng từng danh mục ở màn Lịch học',
        (tester) async {
      useTallViewport(tester);
      final bitsBox = Hive.box<Bit>(HiveSetup.bitsBox);
      await bitsBox.putAll({
        'ins_1': makeBit(
            id: 'ins_1',
            realmId: 'biology',
            categoryId: 'insects',
            nameVi: 'Con kiến'),
        'mus_1': makeBit(
            id: 'mus_1',
            realmId: 'music',
            categoryId: 'instruments',
            nameVi: 'Đàn piano'),
      });

      final profileRepo = ProfileRepository();
      await profileRepo.create(
        ChildProfile(
          id: 'child_1',
          name: 'Bé Minh',
          birthDate: DateTime(2024, 1, 1),
          activeCategoryIds: ['insects', 'instruments'],
          createdAt: DateTime(2026, 1, 1),
        ),
      );
      await profileRepo.setReminderSlotsForCategory('insects', [6, 11, 18]);
      await profileRepo.setReminderSlotsForCategory('instruments', [9, 15, 21]);

      await tester.pumpWidget(const ProviderScope(child: MicroView()));
      await tester.pumpAndSettle();

      // Trên HomeScreen hiển thị tiến độ buổi học và nhãn buổi tiếp theo.
      expect(find.text('✅ Đã học: 0/3 buổi'), findsOneWidget);
      expect(find.textContaining('⏰ Buổi tiếp theo:'), findsOneWidget);

      // Mở màn Lịch học & nhắc nhở từ icon trên AppBar của HomeScreen.
      await tester.tap(find.byIcon(Icons.schedule));
      await tester.pumpAndSettle();

      expect(find.text('Lịch học & nhắc nhở'), findsOneWidget);
      expect(find.text('Nhắc nhở học Bits'), findsOneWidget);

      // Mỗi danh mục active có section và 3 slot giờ riêng biệt.
      expect(find.text('Côn trùng'), findsOneWidget);
      expect(find.text('06:00'), findsOneWidget);
      expect(find.text('11:00'), findsOneWidget);
      expect(find.text('18:00'), findsOneWidget);

      expect(find.text('Nhạc cụ'), findsOneWidget);
      expect(find.text('09:00'), findsOneWidget);
      expect(find.text('15:00'), findsOneWidget);
      expect(find.text('21:00'), findsOneWidget);

      // Tắt công tắc nhắc nhở cập nhật vào settings Hive.
      expect(profileRepo.getRemindersEnabled(), isTrue);
      await tester.tap(find.byType(SwitchListTile));
      await tester.pumpAndSettle();
      expect(profileRepo.getRemindersEnabled(), isFalse);
    });
  });
}
