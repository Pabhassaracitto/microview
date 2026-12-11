import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:microview/domain/reminder_per_category_service.dart'
    show CategoryReminderSlot;
import 'package:microview/domain/reminder_slot_helper.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

/// Nhắc lịch học 3 buổi/ngày (PRD 6.5, AC-11/34) — local notification,
/// không cần network.
///
/// - Web: flutter_local_notifications không có bản web → mọi call no-op.
/// - P1-9 phần 2: mỗi danh mục active có slot giờ RIÊNG (mặc định 8:00 / 14:00
///   / 19:00) qua [scheduleRemindersPerCategory]; [scheduleReminders] (toàn cục)
///   vẫn giữ cho tương thích và cho các caller chưa chuyển.
/// - "Bỏ qua hôm nay" (AC-35): cancelAll; lần mở app kế tiếp sẽ tự đặt lại.
class NotificationService {
  static final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();
  static bool _ready = false;

  /// PACK-44 — CẦN GATEWAY: hook xác nhận hiển thị (b) — main glue gán hàm
  /// này; plugin gọi khi user BẤM thông báo có payload `cat:<categoryId>`.
  static void Function(String categoryId)? onReminderConfirmed;

  static Future<void> initialize() async {
    tz.initializeTimeZones();

    if (kIsWeb) return;

    try {
      const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
      const iosInit = DarwinInitializationSettings();
      await _plugin.initialize(
        const InitializationSettings(android: androidInit, iOS: iosInit),
        // PACK-44: payload `cat:<categoryId>` — xác nhận hiển thị khi user bấm.
        onDidReceiveNotificationResponse: (response) {
          final payload = response.payload;
          if (payload != null && payload.startsWith('cat:')) {
            final categoryId = payload.substring(4);
            if (categoryId.isNotEmpty) onReminderConfirmed?.call(categoryId);
          }
        },
      );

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
    return stableHash('microview_reminder') + slotIndex;
  }

  /// Đặt lại toàn bộ nhắc nhở theo danh sách slot giờ hiện tại.
  static Future<void> scheduleReminders(List<int> slotHours) async {
    if (kIsWeb || !_ready) return;
    try {
      await _plugin.cancelAll();
      // Chữ ký cũ: danh sách RỖNG nghĩa là "không đặt buổi nào" (đúng hành vi
      // bản trước) — KHÔNG tự áp mặc định như helper dùng cho per-category.
      final slots = normalizeReminderSlots(slotHours, fallbackToDefault: false);
      for (var i = 0; i < slots.length && i < kReminderSlotsPerDay; i++) {
        await _scheduleOne(
          id: _idForSlot(i),
          hour: slots[i],
          title: 'MicroView — đến giờ học!',
          body: 'Buổi học Bits số ${i + 1}/3 đang chờ bé ✨',
        );
      }
    } catch (e) {
      debugPrint('scheduleReminders lỗi (không chặn): $e');
    }
  }

  /// P1-9 phần 2 (PRD 6.5): nhắc nhở PER-CATEGORY.
  ///
  /// [slotsByCategory] = categoryId → 3 giờ riêng; [categoryLabels] = categoryId
  /// → nhãn hiển thị (thiếu nhãn thì dùng luôn categoryId).
  ///
  /// - Hủy TOÀN BỘ nhắc cũ trước (bản toàn cục lẫn bản per-category) để chuyển
  ///   tiếp không bị trùng thông báo, rồi đặt lại theo cấu hình mới.
  /// - ID ổn định theo (categoryId, slotIndex) qua [reminderNotificationId]
  ///   — nằm ở miền 1_000_000..1_999_999, tách khỏi ID toàn cục cũ.
  static Future<void> scheduleRemindersPerCategory(
    Map<String, List<int>> slotsByCategory, {
    Map<String, String> categoryLabels = const {},
  }) async {
    if (kIsWeb || !_ready) return;
    try {
      await _plugin.cancelAll();
      for (final entry in slotsByCategory.entries) {
        final categoryId = entry.key;
        if (categoryId.isEmpty) continue;
        final slots = normalizeReminderSlots(entry.value);
        final label = categoryLabels[categoryId] ?? categoryId;
        for (var i = 0; i < slots.length; i++) {
          await _scheduleOne(
            id: reminderNotificationId(categoryId, i),
            hour: slots[i],
            title: reminderTitle(label),
            body: reminderBody(
              categoryLabel: label,
              slotIndex: i,
              totalSlots: slots.length,
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('scheduleRemindersPerCategory lỗi (không chặn): $e');
    }
  }

  /// PACK-44 — CẦN GATEWAY: đặt lịch LUÂN CHUYỂN per-category cho các ngày
  /// cụ thể (one-shot, KHÔNG lặp hằng ngày — mỗi ngày một vòng quay mới).
  /// Caller ([ReminderRotationCoordinator]) đặt lại HÔM NAY + NGÀY MAI mỗi
  /// lần mở app / đổi cấu hình. Slot đã qua trong cùng ngày bị bỏ.
  static Future<void> schedulePerCategoryDay(
    List<CategoryReminderSlot> plan, {
    Map<String, String> categoryLabels = const {},
    DateTime? now,
  }) async {
    if (kIsWeb || !_ready) return;
    final base = now ?? DateTime.now();
    final today = DateTime(base.year, base.month, base.day);
    try {
      await _plugin.cancelAll();
      // Nhóm theo ngày để ID ổn định theo (categoryId, dayOffset, vị trí).
      final byDay = <int, List<CategoryReminderSlot>>{};
      for (final slot in plan) {
        final offset = slot.at.difference(today).inDays;
        if (offset < 0 || offset > 3) continue;
        byDay.putIfAbsent(offset, () => []).add(slot);
      }
      for (final entry in byDay.entries) {
        final slots = entry.value
          ..sort((a, b) => a.at.compareTo(b.at));
        for (var i = 0; i < slots.length; i++) {
          final slot = slots[i];
          final at = tz.TZDateTime(
            tz.local,
            slot.at.year,
            slot.at.month,
            slot.at.day,
            slot.at.hour,
          );
          if (!at.isAfter(tz.TZDateTime.now(tz.local))) continue;
          final label = categoryLabels[slot.categoryId] ?? slot.categoryId;
          await _plugin.zonedSchedule(
            reminderNotificationId(
                slot.categoryId, entry.key * kReminderSlotsPerDay + i),
            reminderTitle(label),
            reminderBody(
              categoryLabel: label,
              slotIndex: i,
              totalSlots: slots.length,
            ),
            at,
            const NotificationDetails(
              android: AndroidNotificationDetails(
                'session_reminders',
                'Nhắc buổi học',
                channelDescription:
                    'Nhắc buổi học/ngày theo phương pháp Doman',
                importance: Importance.high,
                priority: Priority.high,
              ),
              iOS: DarwinNotificationDetails(),
            ),
            payload: 'cat:${slot.categoryId}',
            uiLocalNotificationDateInterpretation:
                UILocalNotificationDateInterpretation.absoluteTime,
            androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
          );
        }
      }
    } catch (e) {
      debugPrint('schedulePerCategoryDay lỗi (không chặn): $e');
    }
  }

  /// Đặt 1 thông báo lặp lại hằng ngày lúc [hour]:00 (hẹn gần nhất trong tương lai).
  static Future<void> _scheduleOne({
    required int id,
    required int hour,
    required String title,
    required String body,
  }) async {
    final now = tz.TZDateTime.now(tz.local);
    var firstAt = tz.TZDateTime(tz.local, now.year, now.month, now.day, hour);
    if (!firstAt.isAfter(now)) {
      firstAt = firstAt.add(const Duration(days: 1));
    }
    await _plugin.zonedSchedule(
      id,
      title,
      body,
      firstAt,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'session_reminders',
          'Nhắc buổi học',
          channelDescription: 'Nhắc buổi học/ngày theo phương pháp Doman',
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
