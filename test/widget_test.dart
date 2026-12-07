import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:microview/app.dart';
import 'package:microview/core/database/hive_setup.dart';
import 'package:microview/data/models/bit.dart';
import 'package:microview/data/models/child_bit_progress.dart';
import 'package:microview/data/models/child_profile.dart';
import 'package:microview/data/models/intelligence_program.dart';

/// Smoke test thật cho MicroView (thay thế template counter cũ).
///
/// Dashboard (HomeScreen) giờ watch(homeProvider) → HomeNotifier đọc Hive
/// boxes, nên test phải khởi tạo Hive với thư mục tạm + seed một hồ sơ
/// trước khi pump app.
void main() {
  setUpAll(() async {
    final dir = await Directory.systemTemp.createTemp('microview_test');
    Hive.init(dir.path);
    Hive.registerAdapter(IntelligenceProgramAdapter());
    Hive.registerAdapter(BitAdapter());
    Hive.registerAdapter(ChildBitProgressAdapter());
    Hive.registerAdapter(ChildProfileAdapter());
    Hive.registerAdapter(BitSourceAdapter());
    Hive.registerAdapter(BitPhaseAdapter());
    await Hive.openBox<Bit>(HiveSetup.bitsBox);
    await Hive.openBox<ChildProfile>(HiveSetup.profilesBox);
    await Hive.openBox<ChildBitProgress>(HiveSetup.progressBox);
    await Hive.openBox(HiveSetup.settingsBox);

    // Seed một hồ sơ để Dashboard có dữ liệu thật.
    await Hive.box<ChildProfile>(HiveSetup.profilesBox).put(
      'test_child',
      ChildProfile(
        id: 'test_child',
        name: 'Bé Test',
        birthDate: DateTime(2022, 1, 1),
        createdAt: DateTime.now(),
      ),
    );
    await Hive.box(HiveSetup.settingsBox).put('active_profile_id', 'test_child');
  });

  tearDownAll(() async {
    try {
      await Hive.close();
      await Hive.deleteFromDisk();
    } catch (_) {
      // bỏ qua lỗi dọn dẹp trong môi trường test
    }
  });

  testWidgets('Home hiển thị dữ liệu hồ sơ thật (không hardcode)',
      (tester) async {
    await tester.pumpWidget(const ProviderScope(child: MicroView()));
    await tester.pumpAndSettle();

    // AppBar + nút bắt đầu session
    expect(find.text('MicroView'), findsOneWidget);
    expect(find.text('BẮT ĐẦU NGAY'), findsOneWidget);

    // Tên hồ sơ vừa seed — chứng minh Dashboard dùng dữ liệu thật
    expect(find.text('Bé Test'), findsOneWidget);

    // Chips thống kê phase với hồ sơ mới chưa có tiến độ
    expect(find.text('🌱 0'), findsOneWidget);
    expect(find.text('✅ 0'), findsOneWidget);
  });
}
