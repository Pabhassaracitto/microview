import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:microview/core/database/hive_setup.dart';
import 'package:microview/core/providers/repository_providers.dart';
import 'package:microview/data/models/bit.dart';
import 'package:microview/data/models/child_bit_progress.dart';
import 'package:microview/data/models/child_profile.dart';
import 'package:microview/data/models/intelligence_program.dart';
import 'package:microview/data/models/session_config.dart';
import 'package:microview/domain/session_engine.dart';
import 'package:microview/presentation/screens/session/session_screen.dart';
import 'package:microview/presentation/screens/session/widgets/celebration_overlay.dart';

/// Test AC-46 (FEAT-097-SESAUTOPAUSE):
/// - App bị ngắt (cuộc gọi / chuyển app) ⇒ auto-pause, dừng timer + audio,
///   không tính lượt xem dở dang.
/// - Quay lại app ⇒ hiện overlay 'Tiếp tục học?' [Tiếp tục / Kết thúc phiên].
/// - Tiếp tục ⇒ resume từ Bit tiếp theo (không lặp lại bit đang dở).
/// - Kết thúc phiên ⇒ hủy phiên sạch sẽ, giữ nguyên lượt xem đã hoàn thành.
void main() {
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp
        .createTemp('microview_session_autopause_test');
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
    await Hive.box<ChildProfile>(HiveSetup.profilesBox).put(
      'child_1',
      ChildProfile(
        id: 'child_1',
        name: 'Bé Test',
        birthDate: DateTime(2023, 1, 1),
        createdAt: DateTime(2026, 1, 1),
      ),
    );
  });

  tearDownAll(() async {
    try {
      await Hive.close();
      await tempDir.delete(recursive: true);
    } catch (_) {
      // Bỏ qua lỗi dọn dẹp trong môi trường test.
    }
  });

  const sampleImages = [
    'assets/bits/biology/insects/bio_insect_ant_001.webp',
    'assets/bits/biology/insects/bio_insect_cicada_001.webp',
    'assets/bits/biology/insects/bio_insect_cricket_001.webp',
    'assets/bits/biology/insects/bio_insect_ladybug_001.webp',
  ];

  List<Bit> makeBits(int count) {
    return List<Bit>.generate(
      count,
      (i) => Bit(
        id: 'bit_$i',
        realmId: 'biology',
        categoryId: 'insects',
        nameVi: 'Thẻ số $i',
        imagePath: sampleImages[i % sampleImages.length],
        intelligencePrograms: [
          IntelligenceProgram(level: 1, fact: 'Sự thật $i.'),
        ],
        createdAt: DateTime(2026, 1, 1),
      ),
    );
  }

  SessionConfig makeConfig({int speedMs = 600, int maxCards = 10}) {
    return SessionConfig(
      childProfileId: 'child_1',
      categoryId: 'insects',
      bitIds: const [],
      speedMs: speedMs,
      maxCards: maxCards,
      withAudio: false,
    );
  }

  Widget buildTestShell() {
    return ProviderScope(
      child: MaterialApp(
        initialRoute: '/',
        routes: {
          '/': (context) => Scaffold(
                body: Center(
                  child: ElevatedButton(
                    onPressed: () => Navigator.pushNamed(context, '/session'),
                    child: const Text('MỞ SESSION'),
                  ),
                ),
              ),
          '/session': (context) => const SessionScreen(),
        },
      ),
    );
  }

  Future<void> pumpUntilRunning(
    WidgetTester tester,
    ProviderContainer container,
  ) async {
    final unexpectedErrors = <FlutterErrorDetails>[];
    final previousOnError = FlutterError.onError;
    FlutterError.onError = (details) {
      final library = details.library ?? '';
      if (library.contains('image resource service')) {
        return;
      }
      unexpectedErrors.add(details);
    };
    try {
      var elapsedMs = 0;
      while (container.read(sessionEngineProvider).state ==
              SessionState.preparing &&
          elapsedMs < 8500) {
        await tester.pump(const Duration(milliseconds: 250));
        elapsedMs += 250;
      }
    } finally {
      FlutterError.onError = previousOnError;
    }
    for (final err in unexpectedErrors) {
      FlutterError.reportError(err);
    }
  }

  testWidgets(
      'ngắt foreground (inactive/paused) tự pause, không tính lượt dở; '
      'resumed hiện "Tiếp tục học?" và "Tiếp tục" sang Bit kế tiếp',
      (tester) async {
    await tester.pumpWidget(buildTestShell());
    final container =
        ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
    final engine = container.read(sessionEngineProvider.notifier);
    final progressRepo = container.read(progressRepositoryProvider);

    engine.startSession(makeBits(4), makeConfig(speedMs: 600));
    final orderedIds = engine.sessionBits.map((b) => b.id).toList();
    final orderedNames = engine.sessionBits.map((b) => b.nameVi).toList();

    await tester.tap(find.text('MỞ SESSION'));
    await tester.pump();
    await pumpUntilRunning(tester, container);

    // Thẻ 0 chạy đủ thời gian → ghi nhận 1 lượt xem và sang thẻ 1.
    await tester.pump(const Duration(milliseconds: 620));
    await tester.pump();
    expect(container.read(sessionEngineProvider).currentIndex, 1);
    expect(find.text(orderedNames[1]), findsOneWidget);
    expect(progressRepo.getForBit('child_1', orderedIds[0])?.viewCount, 1);
    expect(progressRepo.getForBit('child_1', orderedIds[1]), isNull);

    // Đang xem dở thẻ 1 (250ms) thì cuộc gọi đến / app khác giành foreground.
    await tester.pump(const Duration(milliseconds: 250));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();

    var session = container.read(sessionEngineProvider);
    expect(session.state, SessionState.paused);
    expect(session.interrupted, isTrue);
    expect(session.currentIndex, 1);

    // Chờ lâu trong nền: timer đã dừng, không tự sang thẻ và không ghi lượt dở.
    await tester.pump(const Duration(seconds: 3));
    expect(container.read(sessionEngineProvider).state, SessionState.paused);
    expect(container.read(sessionEngineProvider).currentIndex, 1);
    expect(progressRepo.getForBit('child_1', orderedIds[1]), isNull);

    // Quay lại app: hiện overlay 'Tiếp tục học?' [Tiếp tục / Kết thúc phiên].
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    expect(container.read(sessionEngineProvider).state, SessionState.paused);
    expect(find.text('Tiếp tục học?'), findsOneWidget);
    expect(find.text('Tiếp tục'), findsOneWidget);
    expect(find.text('Kết thúc phiên'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);

    // Đợi khi overlay đang mở: vẫn đứng yên, không tính lượt thẻ dở.
    await tester.pump(const Duration(seconds: 2));
    expect(container.read(sessionEngineProvider).state, SessionState.paused);
    expect(progressRepo.getForBit('child_1', orderedIds[1]), isNull);

    // Bấm 'Tiếp tục' → nhảy sang Bit tiếp theo (index 2), không lặp bit 1.
    await tester.tap(find.text('Tiếp tục'));
    await tester.pump();

    session = container.read(sessionEngineProvider);
    expect(session.state, SessionState.running);
    expect(session.interrupted, isFalse);
    expect(session.currentIndex, 2);
    expect(find.text('Tiếp tục học?'), findsNothing);
    expect(find.text(orderedNames[2]), findsOneWidget);
    expect(find.text(orderedNames[1]), findsNothing);
    expect(progressRepo.getForBit('child_1', orderedIds[1]), isNull);

    // Thẻ 2 và thẻ 3 chạy hết thời gian bình thường → completed.
    await tester.pump(const Duration(milliseconds: 620));
    await tester.pump();
    expect(container.read(sessionEngineProvider).currentIndex, 3);
    expect(progressRepo.getForBit('child_1', orderedIds[2])?.viewCount, 1);

    await tester.pump(const Duration(milliseconds: 620));
    await tester.pump();
    expect(
        container.read(sessionEngineProvider).state, SessionState.completed);
    expect(find.byType(CelebrationOverlay), findsOneWidget);

    // Kiểm đếm lượt xem cuối phiên: bit 0, 2, 3 = 1 lượt; bit 1 bị ngắt = không tính.
    expect(progressRepo.getForBit('child_1', orderedIds[0])?.viewCount, 1);
    expect(progressRepo.getForBit('child_1', orderedIds[1]), isNull);
    expect(progressRepo.getForBit('child_1', orderedIds[2])?.viewCount, 1);
    expect(progressRepo.getForBit('child_1', orderedIds[3])?.viewCount, 1);

    await tester.tap(find.text('Xong'));
    await tester.pumpAndSettle();
  });

  testWidgets(
      'bấm "Kết thúc phiên" trên overlay hủy phiên sạch sẽ và không tính lượt bit dở',
      (tester) async {
    await tester.pumpWidget(buildTestShell());
    final container =
        ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
    final engine = container.read(sessionEngineProvider.notifier);
    final progressRepo = container.read(progressRepositoryProvider);

    engine.startSession(makeBits(3), makeConfig(speedMs: 600));
    final orderedIds = engine.sessionBits.map((b) => b.id).toList();

    await tester.tap(find.text('MỞ SESSION'));
    await tester.pump();
    await pumpUntilRunning(tester, container);

    // Hoàn thành thẻ 0, sang thẻ 1 rồi bị ngắt.
    await tester.pump(const Duration(milliseconds: 620));
    await tester.pump();
    expect(container.read(sessionEngineProvider).currentIndex, 1);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    expect(find.text('Tiếp tục học?'), findsOneWidget);
    await tester.tap(find.text('Kết thúc phiên'));
    await tester.pumpAndSettle();

    expect(find.text('MỞ SESSION'), findsOneWidget);
    expect(container.read(sessionEngineProvider).state, SessionState.idle);
    expect(progressRepo.getForBit('child_1', orderedIds[0])?.viewCount, 1);
    expect(progressRepo.getForBit('child_1', orderedIds[1]), isNull);
  });

  testWidgets(
      'tạm dừng thủ công (FAB) không bật overlay khi quay lại và giữ đúng Bit hiện tại',
      (tester) async {
    await tester.pumpWidget(buildTestShell());
    final container =
        ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
    final engine = container.read(sessionEngineProvider.notifier);

    engine.startSession(makeBits(3), makeConfig(speedMs: 600));
    final orderedNames = engine.sessionBits.map((b) => b.nameVi).toList();

    await tester.tap(find.text('MỞ SESSION'));
    await tester.pump();
    await pumpUntilRunning(tester, container);

    // Chuyển sang thẻ 1 rồi bấm FAB tạm dừng thủ công.
    await tester.pump(const Duration(milliseconds: 620));
    await tester.pump();
    await tester.tap(find.byIcon(Icons.pause));
    await tester.pump();

    expect(container.read(sessionEngineProvider).state, SessionState.paused);
    expect(container.read(sessionEngineProvider).interrupted, isFalse);

    // App bị ẩn rồi quay lại khi đang tạm dừng thủ công: giữ nguyên trạng thái.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    expect(find.text('Tiếp tục học?'), findsNothing);
    expect(find.byIcon(Icons.play_arrow), findsOneWidget);
    expect(container.read(sessionEngineProvider).currentIndex, 1);

    // Bấm FAB phát tiếp → giữ đúng thẻ index 1.
    await tester.tap(find.byIcon(Icons.play_arrow));
    await tester.pump();
    expect(container.read(sessionEngineProvider).state, SessionState.running);
    expect(container.read(sessionEngineProvider).currentIndex, 1);
    expect(find.text(orderedNames[1]), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
  });

  testWidgets(
      'ngắt ở Bit cuối cùng: bấm "Tiếp tục" hoàn thành phiên mà không lặp và không tính lượt bit dở',
      (tester) async {
    await tester.pumpWidget(buildTestShell());
    final container =
        ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
    final engine = container.read(sessionEngineProvider.notifier);
    final progressRepo = container.read(progressRepositoryProvider);

    engine.startSession(makeBits(2), makeConfig(speedMs: 600));
    final orderedIds = engine.sessionBits.map((b) => b.id).toList();

    await tester.tap(find.text('MỞ SESSION'));
    await tester.pump();
    await pumpUntilRunning(tester, container);

    // Sang thẻ cuối (index 1).
    await tester.pump(const Duration(milliseconds: 620));
    await tester.pump();
    expect(container.read(sessionEngineProvider).currentIndex, 1);

    // Bị ngắt bằng hidden → resumed.
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await tester.pump();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();

    expect(find.text('Tiếp tục học?'), findsOneWidget);
    await tester.tap(find.text('Tiếp tục'));
    await tester.pump();

    expect(
        container.read(sessionEngineProvider).state, SessionState.completed);
    expect(find.byType(CelebrationOverlay), findsOneWidget);
    expect(progressRepo.getForBit('child_1', orderedIds[0])?.viewCount, 1);
    expect(progressRepo.getForBit('child_1', orderedIds[1]), isNull);

    await tester.tap(find.text('Xong'));
    await tester.pumpAndSettle();
  });
}
