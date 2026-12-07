import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin = FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    tz.initializeTimeZones();

    // flutter_local_notifications không có bản web — bỏ qua để app web chạy được.
    if (kIsWeb) return;

    try {
      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosInit = DarwinInitializationSettings();
      await _plugin.initialize(const InitializationSettings(android: androidInit, iOS: iosInit));
    } catch (e) {
      debugPrint('NotificationService.initialize lỗi (không chặn app): $e');
    }
  }

  static Future<void> scheduleSessionReminders({
    required String categoryName,
    required int categoryIndex,
  }) async {
    // Logic đặt lịch 3 lần/ngày theo DomanConstants (P1-9 Schedule Manager)
    if (kIsWeb) return; // chưa hỗ trợ web
  }
}
