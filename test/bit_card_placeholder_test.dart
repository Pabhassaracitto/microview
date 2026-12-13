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
import 'package:microview/presentation/screens/session/widgets/bit_card_widget.dart';
import 'package:microview/presentation/shared/bit_image_placeholder.dart';

/// PACK-99 · AC-42 — ảnh corrupt/missing ⇒ placeholder pastel + TÊN Bit,
/// session CHẠY TIẾP (không crash, không dừng, không kẹt bước preload).
void main() {
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('microview_ac42_test');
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
    // In-memory backend: thao tác Hive bên trong FakeAsync không treo trên I/O.
    await Hive.openBox<Bit>(HiveSetup.bitsBox, bytes: Uint8List(0));
    await Hive.openBox<ChildProfile>(HiveSetup.profilesBox,
        bytes: Uint8List(0));
    await Hive.openBox<ChildBitProgress>(HiveSetup.progressBox,
        bytes: Uint8List(0));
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

  Bit makeBit({
    required String id,
    required String name,
    required String image,
  }) {
    return Bit(
      id: id,
      realmId: 'biology',
      categoryId: 'insects',
      nameVi: name,
      imagePath: image,
      intelligencePrograms: [
        IntelligenceProgram(level: 1, fact: 'Sự thật $name.'),
      ],
      createdAt: DateTime(2026, 1, 1),
    );
  }

  Widget wrap(Widget child) => MaterialApp(
        home: Scaffold(backgroundColor: Colors.white, body: child),
      );

  /// Bơm chuỗi `AC-42: …` mà code in qua `debugPrint` (ảnh lỗi đã được
  /// `errorBuilder` bắt ⇒ không có FlutterError nào được ném — nếu có thì
  /// test vẫn đỏ qua `tester.takeException()`).
  Future<List<String>> pumpCapturingAc42Logs(
    WidgetTester tester,
    Widget child,
  ) async {
    final logs = <String>[];
    final previous = debugPrint;
    debugPrint = (String? message, {int? wrapWidth}) {
      if (message != null && message.startsWith('AC-42')) logs.add(message);
    };
    try {
      await tester.pumpWidget(child);
      // errorBuilder của Image.asset / Image.memory chạy sau khi load lỗi.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 50));
    } finally {
      debugPrint = previous;
    }
    return logs;
  }

  testWidgets(
      'AC-42: path KHÔNG tồn tại ⇒ placeholder pastel + tên Bit (1 lần), log warning',
      (tester) async {
    const name = 'Con kiến dũng cảm';
    final bit = makeBit(
      id: 'bit_missing',
      name: name,
      image: 'assets/bits/khong/ton/tai_ac42.webp',
    );

    final logs =
        await pumpCapturingAc42Logs(tester, wrap(BitCardWidget(bit: bit)));

    expect(find.byType(BitImagePlaceholder), findsOneWidget,
        reason: 'ảnh thiếu ⇒ khối màu pastel + tên thay cho icon xám');
    // Tên hiện ĐÚNG 1 lần (nhãn tên dưới ảnh đã ẩn — tên nằm trong placeholder).
    expect(find.text(name), findsOneWidget);
    expect(tester.takeException(), isNull, reason: 'không được ném ra ngoài');
    expect(
        logs, isNotEmpty, reason: 'phải log warning AC-42 khi placeholder hiện');
    expect(logs.first, contains('bit_missing'));

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
      'AC-42: base64 HỎNG ⇒ bắt FormatException ⇒ placeholder + tên, không ném lỗi',
      (tester) async {
    const name = 'Bé tự tạo';
    final bit = makeBit(
      id: 'cus_hong',
      name: name,
      image: 'data:image/png;base64,%%%khong-phai-base64%%%',
    );

    final logs =
        await pumpCapturingAc42Logs(tester, wrap(BitCardWidget(bit: bit)));

    expect(tester.takeException(), isNull, reason: 'không được ném ra ngoài');
    expect(find.byType(BitImagePlaceholder), findsOneWidget);
    expect(find.text(name), findsOneWidget);
    expect(logs, isNotEmpty);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
      'AC-42: base64 hợp lệ nhưng KHÔNG phải ảnh ⇒ errorBuilder ⇒ placeholder + tên',
      (tester) async {
    const name = 'Thẻ lỗi giải mã';
    final bit = makeBit(
      id: 'cus_aaa',
      name: name,
      image: 'data:image/png;base64,AAAA',
    );

    await pumpCapturingAc42Logs(tester, wrap(BitCardWidget(bit: bit)));

    expect(tester.takeException(), isNull);
    expect(find.byType(BitImagePlaceholder), findsOneWidget);
    expect(find.text(name), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
  });

  testWidgets(
      'AC-42 + session: ảnh bit 1 lỗi ⇒ session VÀO running với placeholder, hết thời lượng ⇒ TIẾN TỚI bit kế',
      (tester) async {
    final bits = [
      makeBit(
        id: 'bit_hong',
        name: 'Thẻ ảnh lỗi',
        image: 'assets/bits/khong/ton/tai_session_ac42.webp',
      ),
      makeBit(
        id: 'bit_ok',
        name: 'Thẻ ảnh tốt',
        image: 'assets/bits/khong/ton/tai_session_khac_ac42.webp',
      ),
    ];

    await tester.pumpWidget(ProviderScope(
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
    ));
    final container =
        ProviderScope.containerOf(tester.element(find.byType(MaterialApp)));

    final engine = container.read(sessionEngineProvider.notifier);
    engine.startSession(
      bits,
      SessionConfig(
        childProfileId: 'child_1',
        categoryId: 'insects',
        bitIds: const [],
        speedMs: 600,
        maxCards: 10,
        withAudio: false,
      ),
    );
    // Engine xáo thứ tự (AC-10) — kiểm theo danh sách THẬT của session.
    final ordered = engine.sessionBits.map((b) => b.nameVi).toList();
    final brokenName = ordered.first;
    final nextName = ordered[1];

    await tester.tap(find.text('MỞ SESSION'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 50));

    // Preload: ảnh lỗi KHÔNG được chặn session (lỗi gom trong preloadOne).
    var elapsedMs = 0;
    while (container.read(sessionEngineProvider).state ==
            SessionState.preparing &&
        elapsedMs < 8500) {
      await tester.pump(const Duration(milliseconds: 250));
      elapsedMs += 250;
    }
    // Frame thứ hai: placeholder báo lỗi ⇒ nhãn tên dưới ảnh ẩn đi.
    await tester.pump();

    expect(container.read(sessionEngineProvider).state, SessionState.running,
        reason: 'AC-42: ảnh lỗi ⇒ session vẫn chạy, không dừng ở preparing');
    expect(container.read(sessionEngineProvider).currentIndex, 0);
    expect(find.byType(BitCardWidget), findsOneWidget);
    expect(find.byType(BitImagePlaceholder), findsOneWidget,
        reason: 'ảnh bit 1 lỗi ⇒ placeholder pastel + tên, không icon xám');
    expect(find.text(brokenName), findsWidgets,
        reason: 'placeholder phải hiển thị TÊN Bit lỗi');

    // Hết thời lượng thẻ ⇒ tiến tới bit kế tiếp (session CHẠY TIẾP).
    await tester.pump(const Duration(milliseconds: 620));
    await tester.pump();
    expect(container.read(sessionEngineProvider).currentIndex, 1);
    expect(find.text(nextName), findsWidgets);

    // Dọn: hủy timer engine rồi gỡ cây widget (dispose() của BUG #1 đã biết).
    container.read(sessionEngineProvider.notifier).cancel();
    final previous = FlutterError.onError;
    FlutterError.onError = (_) {};
    try {
      await tester.pumpWidget(const SizedBox.shrink());
    } finally {
      FlutterError.onError = previous;
    }
  });
}
