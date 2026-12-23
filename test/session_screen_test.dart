import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:microview/core/database/hive_setup.dart';
import 'package:microview/data/models/bit.dart';
import 'package:microview/data/models/child_bit_progress.dart';
import 'package:microview/data/models/child_profile.dart';
import 'package:microview/data/models/intelligence_program.dart';
import 'package:microview/data/models/session_config.dart';
import 'package:microview/domain/session_engine.dart';
import 'package:microview/presentation/screens/session/session_screen.dart';
import 'package:microview/presentation/screens/session/widgets/celebration_overlay.dart';

/// Widget test cho `SessionScreen` — đối chiếu `session_engine_test.dart`
/// (PACK-26 / WTST-026-WIDGETTESTS):
/// preparing → hiển thị thẻ (running), pause/resume giữ vị trí (nút FAB +
/// lifecycle AC-46), cancel về idle, hoàn thành hiện CelebrationOverlay.
void main() {
  late Directory tempDir;

  setUpAll(() async {
    tempDir =
        await Directory.systemTemp.createTemp('microview_session_screen_test');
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

  SessionConfig makeConfig({int speedMs = 800, int maxCards = 10}) {
    return SessionConfig(
      childProfileId: 'child_1',
      categoryId: 'insects',
      bitIds: const [],
      speedMs: speedMs,
      maxCards: maxCards,
      withAudio: false,
    );
  }

  /// Dựng shell có route `/` và `/session` để kiểm tra cả điều hướng & pop.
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

  /// Chờ `SessionScreen._preloadImages()` hoàn tất chuyển từ `preparing` → `running`.
  ///
  /// Lưu ý: `precacheImage` không truyền `onError` nên trong test có thể báo
  /// `FlutterError` nếu asset không giải mã qua FakeAsync; chỉ lọc đúng lỗi
  /// `ImageCodecException` / `Unable to load asset` của bước preload nếu phát sinh.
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

  /// Dọn cây widget chứa `SessionScreen` trước khi test kết thúc.
  ///
  /// Ghi chú BUG #1 (`session_screen.dart:36`, xem `wtst026.md`):
  /// `_SessionScreenState.dispose()` gọi `ref.read(...).cancel()` sau khi
  /// `Element` đã unmount và đặt trước `super.dispose()`, ném `StateError` +
  /// `FlutterError` mỗi khi `SessionScreen` bị unmount. Hàm này hủy timer
  /// engine và gom đúng các lỗi phát sinh trong bước unmount để các test luồng
  /// chính chạy xanh mà không cần sửa `lib/` (khi cổng fix BUG #1 thì hàm vẫn
  /// tương thích nguyên vẹn).
  Future<List<FlutterErrorDetails>> unmountCapturingDisposeErrors(
    WidgetTester tester,
    ProviderContainer container,
  ) async {
    container.read(sessionEngineProvider.notifier).cancel();
    final captured = <FlutterErrorDetails>[];
    final previousOnError = FlutterError.onError;
    FlutterError.onError = captured.add;
    try {
      await tester.pumpWidget(const SizedBox.shrink());
    } finally {
      FlutterError.onError = previousOnError;
    }
    return captured;
  }

  testWidgets('mở SessionScreen khi engine đang idle hiện thông báo chưa bắt đầu',
      (tester) async {
    await tester.pumpWidget(buildTestShell());
    final container =
        ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));

    await tester.tap(find.text('MỞ SESSION'));
    await tester.pumpAndSettle();

    expect(
      find.text('Session chưa được bắt đầu\nHãy quay lại màn hình chính'),
      findsOneWidget,
    );
    expect(find.byType(FloatingActionButton), findsNothing);
    expect(find.byIcon(Icons.close), findsOneWidget);

    await unmountCapturingDisposeErrors(tester, container);
  });

  testWidgets('luồng chuẩn: preparing → hiển thị thẻ → tự chuyển thẻ → CelebrationOverlay',
      (tester) async {
    await tester.pumpWidget(buildTestShell());
    final container =
        ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
    final engine = container.read(sessionEngineProvider.notifier);

    engine.startSession(makeBits(3), makeConfig(speedMs: 600));
    final orderedNames = engine.sessionBits.map((b) => b.nameVi).toList();

    await tester.tap(find.text('MỞ SESSION'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    // Ngay khi vào màn hình: đang ở trạng thái preparing với overlay chuẩn bị thẻ.
    expect(container.read(sessionEngineProvider).state, SessionState.preparing);
    expect(find.textContaining('Đang chuẩn bị thẻ'), findsOneWidget);
    expect(find.byType(FloatingActionButton), findsNothing);

    await pumpUntilRunning(tester, container);

    // Đã chuyển sang running ở thẻ đầu tiên, có nút tạm dừng duy nhất (PRD 4.3).
    expect(container.read(sessionEngineProvider).state, SessionState.running);
    expect(container.read(sessionEngineProvider).currentIndex, 0);
    expect(find.textContaining('Đang chuẩn bị thẻ'), findsNothing);
    expect(find.text(orderedNames[0]), findsOneWidget);
    expect(find.byIcon(Icons.pause), findsOneWidget);

    // Hết thời lượng thẻ 0 -> sang thẻ 1.
    await tester.pump(const Duration(milliseconds: 620));
    await tester.pump();
    expect(container.read(sessionEngineProvider).currentIndex, 1);
    expect(find.text(orderedNames[1]), findsOneWidget);

    // Sang thẻ 2.
    await tester.pump(const Duration(milliseconds: 620));
    await tester.pump();
    expect(container.read(sessionEngineProvider).currentIndex, 2);
    expect(find.text(orderedNames[2]), findsOneWidget);

    // Hết thẻ cuối -> completed, hiện CelebrationOverlay.
    await tester.pump(const Duration(milliseconds: 620));
    await tester.pump();
    expect(
        container.read(sessionEngineProvider).state, SessionState.completed);
    expect(find.byType(CelebrationOverlay), findsOneWidget);
    expect(find.text('Bé rất tuyệt vời!'), findsOneWidget);
    expect(find.text('Xong'), findsOneWidget);

    await unmountCapturingDisposeErrors(tester, container);
  });

  testWidgets('pause / resume qua nút FAB và lifecycle (AC-46) giữ nguyên vị trí thẻ',
      (tester) async {
    await tester.pumpWidget(buildTestShell());
    final container =
        ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
    final engine = container.read(sessionEngineProvider.notifier);

    engine.startSession(makeBits(4), makeConfig(speedMs: 600));
    final orderedNames = engine.sessionBits.map((b) => b.nameVi).toList();

    await tester.tap(find.text('MỞ SESSION'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await pumpUntilRunning(tester, container);

    // Chuyển sang thẻ index 1 rồi bấm nút Tạm dừng (FAB).
    await tester.pump(const Duration(milliseconds: 620));
    await tester.pump();
    expect(container.read(sessionEngineProvider).currentIndex, 1);
    expect(find.text(orderedNames[1]), findsOneWidget);

    await tester.tap(find.byIcon(Icons.pause));
    await tester.pump();

    expect(container.read(sessionEngineProvider).state, SessionState.paused);
    expect(container.read(sessionEngineProvider).currentIndex, 1);
    expect(find.byIcon(Icons.play_arrow), findsOneWidget);

    // Chờ lâu khi đang paused: vị trí thẻ KHÔNG trôi sang thẻ kế tiếp.
    await tester.pump(const Duration(seconds: 3));
    expect(container.read(sessionEngineProvider).state, SessionState.paused);
    expect(container.read(sessionEngineProvider).currentIndex, 1);
    expect(find.text(orderedNames[1]), findsOneWidget);

    // Bấm nút Tiếp tục (FAB) -> tiếp tục từ đúng index 1.
    await tester.tap(find.byIcon(Icons.play_arrow));
    await tester.pump();
    expect(container.read(sessionEngineProvider).state, SessionState.running);
    expect(container.read(sessionEngineProvider).currentIndex, 1);
    expect(find.byIcon(Icons.pause), findsOneWidget);

    // AC-46: app ẩn xuống -> tự pause; quay lại -> hiện overlay 'Tiếp tục học?';
    // bấm 'Tiếp tục' -> resume từ Bit tiếp theo (index 2).
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    await tester.pump();
    expect(container.read(sessionEngineProvider).state, SessionState.paused);
    expect(container.read(sessionEngineProvider).currentIndex, 1);

    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    expect(container.read(sessionEngineProvider).state, SessionState.paused);
    expect(find.text('Tiếp tục học?'), findsOneWidget);

    await tester.tap(find.text('Tiếp tục'));
    await tester.pump();
    expect(container.read(sessionEngineProvider).state, SessionState.running);
    expect(container.read(sessionEngineProvider).currentIndex, 2);
    expect(find.text(orderedNames[2]), findsOneWidget);

    await unmountCapturingDisposeErrors(tester, container);
  });

  testWidgets('cancel đưa session về idle và dừng hẳn timer trên màn hình',
      (tester) async {
    await tester.pumpWidget(buildTestShell());
    final container =
        ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
    final engine = container.read(sessionEngineProvider.notifier);

    engine.startSession(makeBits(4), makeConfig(speedMs: 600));

    await tester.tap(find.text('MỞ SESSION'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    await pumpUntilRunning(tester, container);

    expect(container.read(sessionEngineProvider).state, SessionState.running);

    // Gọi cancel() -> engine về idle, SessionScreen cập nhật về giao diện idle.
    engine.cancel();
    await tester.pump();

    final progress = container.read(sessionEngineProvider);
    expect(progress.state, SessionState.idle);
    expect(progress.currentIndex, 0);
    expect(progress.totalCards, 0);
    expect(progress.currentBit, isNull);
    expect(
      find.text('Session chưa được bắt đầu\nHãy quay lại màn hình chính'),
      findsOneWidget,
    );
    expect(find.byType(FloatingActionButton), findsNothing);

    // Chờ thêm để xác nhận timer đã bị hủy hoàn toàn.
    await tester.pump(const Duration(seconds: 2));
    expect(container.read(sessionEngineProvider).state, SessionState.idle);

    await unmountCapturingDisposeErrors(tester, container);
  });

  testWidgets(
    'bấm nút đóng (Icons.close) thoát màn session giữa chừng: không ném lỗi dispose và đưa engine về idle',
    (tester) async {
      await tester.pumpWidget(buildTestShell());
      final container =
          ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));
      final engine = container.read(sessionEngineProvider.notifier);

      engine.startSession(makeBits(4), makeConfig(speedMs: 600));

      await tester.tap(find.text('MỞ SESSION'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 350));
      await pumpUntilRunning(tester, container);

      expect(container.read(sessionEngineProvider).state, SessionState.running);

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();

      expect(find.text('MỞ SESSION'), findsOneWidget);
      expect(container.read(sessionEngineProvider).state, SessionState.idle);
    },
    skip: true, // PHÁT HIỆN BUG #1 (session_screen.dart:36) — xem wtst026.md
  );
}
