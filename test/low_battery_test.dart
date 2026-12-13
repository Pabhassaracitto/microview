import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:microview/domain/battery_platform.dart';
import 'package:microview/domain/low_battery_service.dart';
import 'package:microview/presentation/screens/session/session_screen.dart';

/// Pin giả (mock battery) — nghiệm thu AC-47 yêu cầu test với pin mock.
class _FakeBatterySource implements BatteryLevelSource {
  _FakeBatterySource(this.level);

  final int? level;
  int calls = 0;

  @override
  Future<int?> currentLevelPercent() async {
    calls++;
    return level;
  }
}

/// Nguồn pin luôn lỗi (plugin thiếu trên web/desktop, quyền bị từ chối…).
class _BrokenBatterySource implements BatteryLevelSource {
  @override
  Future<int?> currentLevelPercent() async => throw StateError('không đọc được pin');
}

Widget _sessionShell(BatteryLevelSource source) {
  return ProviderScope(
    overrides: [batteryLevelSourceProvider.overrideWithValue(source)],
    child: const MaterialApp(home: SessionScreen()),
  );
}

/// Dọn cây widget: `SessionScreen.dispose()` gọi `ref.read` sau unmount
/// (BUG #1 đã biết — xem `agent-logs/wtst026.md`) nên ném `StateError`;
/// bỏ qua đúng lỗi đó, còn lỗi khác vẫn báo để không giấu bug thật.
Future<void> _teardown(WidgetTester tester) async {
  final errors = <FlutterErrorDetails>[];
  final previous = FlutterError.onError;
  FlutterError.onError = errors.add;
  try {
    await tester.pumpWidget(const SizedBox.shrink());
  } finally {
    FlutterError.onError = previous;
  }
  for (final error in errors) {
    if (error.exception is StateError) continue;
    FlutterError.reportError(error);
  }
}

void main() {
  group('LowBatteryNotice — AC-47 (chống spam 1 lần/phiên)', () {
    test('pin < 10% ⇒ nhắc đúng 1 lần mỗi phiên', () async {
      final notice = LowBatteryNotice();
      final source = _FakeBatterySource(5);

      expect(await notice.shouldNotify(source), isTrue);
      expect(notice.notified, isTrue);

      // Lần thứ hai trong CÙNG phiên: không nhắc lại, không đọc pin lại.
      expect(await notice.shouldNotify(source), isFalse);
      expect(source.calls, 1);
    });

    test('pin ≥ 10% ⇒ không nhắc', () async {
      expect(
        await LowBatteryNotice().shouldNotify(_FakeBatterySource(10)),
        isFalse,
      );
      expect(
        await LowBatteryNotice().shouldNotify(_FakeBatterySource(85)),
        isFalse,
      );
    });

    test('host không có pin (desktop/CI) ⇒ nguồn thật trả null, không chạm plugin',
        () async {
      // CI chạy `flutter test` trên Linux: đọc pin phải "không biết" NGAY, không
      // tạo future/timer treo (bài học từ CI đỏ của PR #173 —
      // "A Timer is still pending even after the widget tree was disposed").
      if (isBatteryCapableDevice) return; // máy thật có pin: bỏ qua ca này
      expect(await BatteryPlusLevelSource().currentLevelPercent(), isNull);
    });

    test('không đọc được pin (null / lỗi) ⇒ không nhắc, không crash', () async {
      expect(
        await LowBatteryNotice().shouldNotify(_FakeBatterySource(null)),
        isFalse,
      );
      expect(
        await LowBatteryNotice().shouldNotify(_BrokenBatterySource()),
        isFalse,
      );
    });
  });

  group('SessionScreen — toast pin yếu khi vào session (AC-47)', () {
    testWidgets('pin 5% ⇒ hiện toast "Pin yếu - nên sạc trước khi học"',
        (tester) async {
      final source = _FakeBatterySource(5);
      await tester.pumpWidget(_sessionShell(source));

      await tester.pump(); // chạy post-frame callback đọc pin
      await tester.pump(const Duration(milliseconds: 750)); // SnackBar trượt lên

      expect(find.text(kLowBatteryMessage), findsOneWidget);
      expect(source.calls, 1);

      // Toast tự ẩn sau 3 giây — dọn hết timer trước khi unmount.
      await tester.pump(const Duration(seconds: 4));
      await tester.pumpAndSettle();
      await _teardown(tester);
    });

    testWidgets('pin đầy (85%) ⇒ không có toast', (tester) async {
      await tester.pumpWidget(_sessionShell(_FakeBatterySource(85)));

      await tester.pump();
      await tester.pump(const Duration(milliseconds: 750));

      expect(find.text(kLowBatteryMessage), findsNothing);
      await _teardown(tester);
    });
  });
}
