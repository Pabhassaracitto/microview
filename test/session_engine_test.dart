import 'dart:io';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:microview/core/database/hive_setup.dart';
import 'package:microview/data/models/bit.dart';
import 'package:microview/data/models/child_bit_progress.dart';
import 'package:microview/data/models/child_profile.dart';
import 'package:microview/data/models/session_config.dart';
import 'package:microview/domain/session_engine.dart';

/// Unit test cho `SessionEngine` (PACK-4 / TEST-004-ENGINE).
///
/// Engine đọc `progressRepositoryProvider` + `profileRepositoryProvider` trong
/// `_advance()` khi tự chuyển thẻ ⇒ cần Hive thật (thư mục tạm) giống
/// `widget_test.dart`. `withAudio: false` để không chạm plugin audio/TTS.
void main() {
  late ProviderContainer container;
  late SessionEngine engine;

  setUpAll(() async {
    // just_audio (`AudioService._player`) và flutter_tts gọi
    // `MethodChannel.setMethodCallHandler` khi khởi tạo — asserts nếu chưa có
    // binding. Plain `test()` không tự init binding ⇒ phải ensure ở đây.
    TestWidgetsFlutterBinding.ensureInitialized();

    final dir = await Directory.systemTemp.createTemp('microview_engine_test');
    Hive.init(dir.path);
    Hive.registerAdapter(ChildBitProgressAdapter());
    Hive.registerAdapter(ChildProfileAdapter());
    await Hive.openBox<ChildProfile>(HiveSetup.profilesBox);
    await Hive.openBox<ChildBitProgress>(HiveSetup.progressBox);
    await Hive.openBox(HiveSetup.settingsBox);
  });

  tearDownAll(() async {
    try {
      await Hive.close();
      await Hive.deleteFromDisk();
    } catch (_) {
      // Bỏ qua lỗi dọn dẹp trong môi trường test.
    }
  });

  setUp(() {
    container = ProviderContainer();
    // `sessionEngineProvider` trả về STATE (SessionProgress); `.notifier`
    // mới trả về engine — giống cách app dùng (`ref.read(provider.notifier)`).
    engine = container.read(sessionEngineProvider.notifier);
  });

  tearDown(() {
    container.dispose();
  });

  group('SessionEngine — khởi tạo & cấu hình', () {
    test('mới tạo: idle, chưa có thẻ', () {
      expect(engine.state.state, SessionState.idle);
      expect(engine.state.currentIndex, 0);
      expect(engine.state.totalCards, 0);
      expect(engine.state.currentBit, isNull);
      expect(engine.sessionBits, isEmpty);
    });

    test('startSession với danh sách rỗng: giữ nguyên idle', () {
      engine.startSession(const []);
      expect(engine.state.state, SessionState.idle);
      expect(engine.state.totalCards, 0);
      expect(engine.sessionBits, isEmpty);
    });

    test('startSession → preparing, totalCards = số bit, currentBit = thẻ đầu', () {
      engine.startSession(makeBits(8), makeConfig());

      expect(engine.state.state, SessionState.preparing);
      expect(engine.state.currentIndex, 0);
      expect(engine.state.totalCards, 8);
      expect(engine.sessionBits.length, 8);
      expect(engine.state.currentBit, engine.sessionBits.first);
    });

    test('AC-10: hai lần startSession cho thứ tự khác nhau', () {
      final bits = makeBits(12);
      final orders = <String>{};

      for (var i = 0; i < 12; i++) {
        engine.startSession(bits, makeConfig());
        orders.add(engine.sessionBits.map((b) => b.id).join('|'));
      }

      expect(
        orders.length,
        greaterThan(1),
        reason: '12 lần startSession ra cùng 1 thứ tự ⇒ shuffle không chạy',
      );
    });

    test('AC-10: shuffle giữ nguyên tập bit (không mất / thêm thẻ)', () {
      final bits = makeBits(10);
      engine.startSession(bits, makeConfig());

      expect(engine.sessionBits.map((b) => b.id).toSet(), bits.map((b) => b.id).toSet());
    });

    test('startSession là bản sao: sửa list gốc không ảnh hưởng session', () {
      final bits = makeBits(5);
      engine.startSession(bits, makeConfig());

      bits.clear();

      expect(engine.sessionBits.length, 5);
      expect(engine.state.totalCards, 5);
    });

    test('maxCards < số bit: cắt đúng maxCards', () {
      engine.startSession(makeBits(10), makeConfig(maxCards: 4));

      expect(engine.sessionBits.length, 4);
      expect(engine.state.totalCards, 4);
      expect(engine.state.currentBit, engine.sessionBits.first);
    });

    test('maxCards >= số bit: giữ toàn bộ thẻ', () {
      engine.startSession(makeBits(5), makeConfig(maxCards: 30));

      expect(engine.sessionBits.length, 5);
      expect(engine.state.totalCards, 5);
    });

    test('startPlayback chỉ chạy khi đang preparing', () {
      engine.startPlayback();
      expect(engine.state.state, SessionState.idle);

      engine.startSession(makeBits(3), makeConfig());
      expect(engine.state.state, SessionState.preparing);

      engine.startPlayback();
      expect(engine.state.state, SessionState.running);
    });
  });

  group('SessionEngine — pause / resume / cancel', () {
    test('pause giữ currentIndex + hủy timer; resume tiếp tục từ đó', () async {
      engine.startSession(makeBits(8), makeConfig(speedMs: 25));
      engine.startPlayback();
      expect(engine.state.state, SessionState.running);

      expect(await waitFor(() => engine.state.currentIndex >= 2), isTrue,
          reason: 'engine không tự chuyển thẻ');
      final indexAtPause = engine.state.currentIndex;

      engine.pause();
      expect(engine.state.state, SessionState.paused);
      expect(engine.state.currentIndex, indexAtPause);

      await Future<void>.delayed(const Duration(milliseconds: 120));
      expect(engine.state.currentIndex, indexAtPause,
          reason: 'pause phải hủy timer — không tự chuyển thẻ');

      engine.resume();
      expect(engine.state.state, SessionState.running);
      expect(engine.state.currentIndex, indexAtPause);

      expect(await waitFor(() => engine.state.currentIndex > indexAtPause), isTrue,
          reason: 'resume phải tiếp tục chuyển thẻ từ currentIndex cũ');
    });

    test('cancel() về idle + hủy timer', () async {
      engine.startSession(makeBits(8), makeConfig(speedMs: 25));
      engine.startPlayback();
      expect(await waitFor(() => engine.state.currentIndex >= 1), isTrue,
          reason: 'engine không tự chuyển thẻ');

      engine.cancel();

      expect(engine.state.state, SessionState.idle);
      expect(engine.state.currentIndex, 0);
      expect(engine.state.totalCards, 0);
      expect(engine.state.currentBit, isNull);
      // Lưu ý: cancel() không xoá `_bits` (sessionBits vẫn giữ danh sách) —
      // xem log mục PHÁT HIỆN BUG. Ở đây chỉ assert trạng thái + timer.

      await Future<void>.delayed(const Duration(milliseconds: 120));
      expect(engine.state.state, SessionState.idle, reason: 'cancel phải hủy timer');
      expect(engine.state.currentIndex, 0);
    });

    test('cancel() khi đang preparing cũng về idle', () {
      engine.startSession(makeBits(5), makeConfig());
      expect(engine.state.state, SessionState.preparing);

      engine.cancel();

      expect(engine.state.state, SessionState.idle);
      expect(engine.state.currentIndex, 0);
      expect(engine.state.totalCards, 0);
      expect(engine.state.currentBit, isNull);
    });

    test('hết thẻ → completed, currentIndex = totalCards', () async {
      engine.startSession(makeBits(3), makeConfig(speedMs: 20));
      engine.startPlayback();

      expect(await waitFor(() => engine.state.state == SessionState.completed), isTrue,
          reason: 'engine không chuyển sang completed');

      expect(engine.state.currentIndex, 3);
      expect(engine.state.totalCards, 3);
      expect(engine.state.currentBit, isNull);
    });
  });
}

/// Bit giả lập tối thiểu — engine chỉ đọc `id`, `nameVi`, `audioPathVi`.
List<Bit> makeBits(int count) {
  return List<Bit>.generate(
    count,
    (i) => Bit(
      id: 'bit_$i',
      realmId: 'realm_test',
      categoryId: 'cat_test',
      nameVi: 'Bit $i',
      imagePath: 'assets/bits/test_$i.webp',
      intelligencePrograms: const [],
      createdAt: DateTime(2026, 1, 1),
    ),
  );
}

/// Cấu hình session nhanh, `withAudio: false` (tránh plugin audio/TTS).
SessionConfig makeConfig({int speedMs = 800, int maxCards = 30}) {
  return SessionConfig(
    childProfileId: 'child_1',
    categoryId: 'cat_test',
    bitIds: const [],
    speedMs: speedMs,
    maxCards: maxCards,
    withAudio: false,
  );
}

/// Chờ điều kiện đúng (thay vì sleep cố định — chống flaky).
Future<bool> waitFor(bool Function() condition) async {
  final deadline = DateTime.now().add(const Duration(seconds: 3));
  while (!condition()) {
    if (DateTime.now().isAfter(deadline)) return false;
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  return true;
}
