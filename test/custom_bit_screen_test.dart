import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:microview/core/database/hive_setup.dart';
import 'package:microview/data/models/bit.dart';
import 'package:microview/data/models/intelligence_program.dart';
import 'package:microview/presentation/screens/custom/custom_bit_screen.dart';
import 'custom_bit_service_test.dart' as fixtures;

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  setUpAll(() async {
    dir = await Directory.systemTemp.createTemp('custom_screen');
    Hive.init(dir.path);
    Hive.registerAdapter(BitAdapter());
    Hive.registerAdapter(BitSourceAdapter());
    Hive.registerAdapter(IntelligenceProgramAdapter());
    await Hive.openBox<Bit>(HiveSetup.bitsBox);
  });
  tearDownAll(() async { await Hive.close(); await dir.delete(recursive: true); });

  testWidgets('chọn ảnh giả và không lưu khi thiếu dữ kiện', (tester) async {
    // fixtures.testImage() gọi picture.toImage + toByteData (engine raster):
    // phải chạy trong real-async (runAsync) — fake-async không bao giờ hoàn tất.
    final bytes = await tester.runAsync(() => fixtures.testImage());
    await tester.pumpWidget(ProviderScope(child: MaterialApp(home: CustomBitScreen(pickImage: () async => bytes))));
    await tester.tap(find.text('Chọn ảnh từ thư viện'));
    // ui.instantiateImageCodec decode trên engine thread: trong FakeAsync của
    // testWidgets future này không bao giờ hoàn tất ⇒ pumpAndSettle treo.
    // Nhường real-async (runAsync) và poll cho tới khi ảnh nạp xong.
    for (var i = 0; i < 16; i++) {
      await tester.runAsync(
          () => Future<void>.delayed(const Duration(milliseconds: 500)));
      await tester.pump();
      if (find.text('Crop vuông thủ công').evaluate().isNotEmpty) break;
    }
    await tester.pumpAndSettle(
        const Duration(milliseconds: 100), EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 5));
    expect(find.text('Crop vuông thủ công'), findsOneWidget);
    // Nút 'Duyệt và lưu' nằm dưới đáy ListView lười-build — chưa có trong tree
    // cho tới khi cuộn tới. scrollUntilVisible mặc định find.byType(Scrollable)
    // khớp NHIỀU element (ListView + Scrollable của mỗi TextField) ⇒ drag trực
    // tiếp trên ListView cho tới khi nút được build.
    for (var i = 0; i < 6; i++) {
      if (find.text('Duyệt và lưu').evaluate().isNotEmpty) break;
      await tester.drag(find.byType(ListView), const Offset(0, -400));
      await tester.pump();
    }
    await tester.pumpAndSettle(
        const Duration(milliseconds: 100), EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 5));
    await tester.tap(find.text('Duyệt và lưu'));
    // Lưu thiếu tên: service validate throw ngay (microtask) — settle nhanh.
    await tester.pumpAndSettle(
        const Duration(milliseconds: 100), EnginePhase.sendSemanticsUpdate,
        const Duration(seconds: 5));
    expect(find.text('Tên tiếng Việt cần cụ thể.'), findsOneWidget);
    expect(Hive.box<Bit>(HiveSetup.bitsBox).isEmpty, isTrue);
  });
}
