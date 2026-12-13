import 'package:battery_plus/battery_plus.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:microview/domain/battery_platform.dart';

/// AC-47 (PRD v4 — bảng lỗi "Low battery <10%"): ngưỡng pin yếu, câu toast và
/// thời lượng toast. Chỉ NHẮC — session học KHÔNG bị chặn (mức Warning).
const int kLowBatteryThresholdPercent = 10;
const String kLowBatteryMessage = 'Pin yếu - nên sạc trước khi học';
const Duration kLowBatteryToastDuration = Duration(seconds: 3);

/// Nguồn đọc mức pin — tách interface để test bơm pin giả (mock battery).
abstract class BatteryLevelSource {
  /// Phần trăm pin 0..100, hoặc `null` khi không đọc được (nền tảng không hỗ
  /// trợ / plugin chưa đăng ký / quá hạn chờ).
  Future<int?> currentLevelPercent();
}

/// Bản thật dùng `battery_plus` trên thiết bị có pin (Android/iOS, web).
///
/// Mọi lỗi đều nuốt về `null` — đọc pin không bao giờ được làm hỏng session.
/// Desktop/CI (`isBatteryCapableDevice == false`) ⇒ trả `null` NGAY: không gọi
/// plugin, không tạo timer (bài học từ CI: `battery_plus` treo vô hạn trên host
/// Linux không có pin ⇒ timer timeout còn treo ⇒ test báo "Timer is still
/// pending").
class BatteryPlusLevelSource implements BatteryLevelSource {
  BatteryPlusLevelSource({Battery? battery}) : _battery = battery ?? Battery();

  final Battery _battery;

  @override
  Future<int?> currentLevelPercent() async {
    if (!isBatteryCapableDevice) return null;
    try {
      return await _battery.batteryLevel.timeout(const Duration(seconds: 2));
    } catch (_) {
      return null;
    }
  }
}

/// Cho test override bằng pin giả (nghiệm thu AC-47: "test PASS (mock battery)").
final batteryLevelSourceProvider = Provider<BatteryLevelSource>(
  (ref) => BatteryPlusLevelSource(),
);

/// Chống spam (AC-47: "chỉ 1 lần/phiên học").
///
/// Một instance sống theo một màn session = một phiên học, nên cờ `_notified`
/// tự reset khi phụ huynh vào phiên mới.
class LowBatteryNotice {
  bool _notified = false;

  /// Đã nhắc nhở trong phiên này chưa.
  bool get notified => _notified;

  /// Trả `true` đúng MỘT lần/phiên, khi đọc được pin và pin `< 10%`.
  /// Lần gọi thứ hai (hoặc pin ≥ ngưỡng / không đọc được) ⇒ `false`.
  Future<bool> shouldNotify(BatteryLevelSource source) async {
    if (_notified) return false;
    int? level;
    try {
      level = await source.currentLevelPercent();
    } catch (_) {
      return false; // lỗi đọc pin ⇒ im lặng, session chạy tiếp (AC-47)
    }
    if (level == null || level >= kLowBatteryThresholdPercent) return false;
    _notified = true;
    return true;
  }
}
