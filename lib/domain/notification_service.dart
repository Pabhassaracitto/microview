import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// Nhắc lịch học 3 buổi/ngày (PRD 6.5, AC-11/34) — local notification,
/// không cần network.
///
/// - Web: flutter_local_notifications không có bản web → mọi call no-op.
/// - MVP: slot giờ là TOÀN CỤC (mặc định 8:00 / 14:00 / 19:00, tùy chỉnh được
///   qua ScheduleScreen) áp cho tất cả danh mục active — khác PRD "per
///   category"; ghi chú deviation trong kanban.
/// - "Bỏ qua hôm nay" (AC-35): cancelAll; lần mở app kế tiếp sẽ tự đặt lại.
class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _ready = false;

  static Future<void> initialize() async {
    tz.initializeTimeZones();

    if (kIsWeb) return;

    try {
      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosInit = DarwinInitializationSettings();
      await _plugin
          .initialize(const InitializationSettings(android: androidInit, iOS: iosInit));

      // Android 13+ cần xin quyền hiển thị thông báo.
      await _plugin
          .resolvePlatformSpecificImplementation<
              AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();

      _ready = true;
    } catch (e) {
      debugPrint('NotificationService.initialize lỗi (không chặn app): $e');
    }
  }

  /// ID thông báo ổn định giữa các lần chạy (hashCode của Dart KHÔNG ổn định).
  static int _idForSlot(int slotIndex) {
    const salt = 'microview_reminder';
    var sum = 0;
    for (final c in salt.codeUnits) {
      sum = (sum * 31 + c) & 0x7FFFFFFF;
    }
    return (sum + slotIndex) % 1000000;
  }

  /// Đặt lại toàn bộ nhắc nhở theo danh sách slot giờ hiện tại.
  static Future<void> scheduleReminders(List<int> slotHours) async {
    if (kIsWeb || !_ready) return;
    try {
      await _plugin.cancelAll();
      for (var i = 0; i < slotHours.length && i < 3; i++) {
        final hour = slotHours[i];
        final now = tz.TZDateTime.now(tz.local);
        var firstAt =
            tz.TZDateTime(tz.local, now.year, now.month, now.day, hour);
        if (!firstAt.isAfter(now)) {
          firstAt = firstAt.add(const Duration(days: 1));
        }
        await _plugin.zonedSchedule(
          _idForSlot(i),
          'MicroView — đến giờ học!',
          'Buổi học Bits số ${i + 1}/3 đang chờ bé ✨',
          firstAt,
          const NotificationDetails(
            android: AndroidNotificationDetails(
              'session_reminders',
              'Nhắc buổi học',
              channelDescription: 'Nhắc 3 buổi học/ngày theo phương pháp Doman',
              importance: Importance.high,
              priority: Priority.high,
            ),
            iOS: DarwinNotificationDetails(),
          ),
          // Lặp lại mỗi ngày cùng giờ.
          matchDateTimeComponents: DateTimeComponents.time,
          uiLocalNotificationDateInterpretation:
              UILocalNotificationDateInterpretation.absoluteTime,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    } catch (e) {
      debugPrint('scheduleReminders lỗi (không chặn): $e');
    }
  }

  /// AC-35: "Bỏ qua hôm nay" → hủy nhắc còn lại; lần mở app kế tiếp tự đặt lại.
  static Future<void> cancelAllReminders() async {
    if (kIsWeb || !_ready) return;
    try {
      await _plugin.cancelAll();
    } catch (e) {
      debugPrint('cancelAllReminders lỗi: $e');
    }
  }

  static Future<void> scheduleSessionReminders({
    required String categoryName,
    required int categoryIndex,
  }) async {
    // Giữ nguyên chữ ký cũ cho tương thích — logic thật ở scheduleReminders.
  }
}
