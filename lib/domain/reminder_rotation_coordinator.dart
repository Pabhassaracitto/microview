import 'package:hive/hive.dart';
import 'package:microview/data/models/session_config.dart';
import 'package:microview/data/repositories/bit_repository.dart';
import 'package:microview/data/repositories/profile_repository.dart';
import 'package:microview/domain/notification_service.dart';
import 'package:microview/domain/reminder_per_category_service.dart';
import 'package:microview/domain/reminder_slot_helper.dart';
import 'package:microview/presentation/screens/home/category_labels.dart';

/// PACK-44 (SLOT-044-PERCAT) — CẦN GATEWAY: đấu
/// [ReminderPerCategoryService] vào hệ thống nhắc nhở của app.
///
/// Thiết kế cổng chốt (thay cho nhắc lặp hằng ngày per-category cũ):
///
/// 1. **BỘ LỌC THẺ** — category đủ điều kiện nhắc khi có ít nhất 1 Bit thuộc
///    `bitIds` của [SessionConfig] cùng category. Config được dựng từ
///    `activeCategoryIds` của hồ sơ active (toàn bộ Bit đang bật của category)
///    — khớp nguồn dữ liệu thật, không thêm dependency.
///
/// 2. **GIỜ NHẮC** — dùng slot giờ của danh mục active đầu tiên (ScheduleScreen
///    chỉnh được); rỗng/không hợp lệ → helper tự áp mặc định 8/14/19.
///
/// 3. **XÁC NHẬN ĐÃ HIỂN THỊ** — local notification của OS không báo lại khi
///    hiển thị, nên chốt hai tín hiệu:
///    (a) lịch HÔM NAY được `recordReminded` ngay khi chốt (one-shot đã đặt =
///        kế hoạch đã cam kết);
///    (b) user BẤM thông báo (payload `cat:<categoryId>`) → hook
///        [NotificationService.onReminderConfirmed] ghi nhận bổ sung.
///
/// 4. **LUÂN CHUYỂN QUA NGÀY** — mỗi lần gọi [reschedule] đặt lại lịch
///    one-shot cho HÔM NAY + NGÀY MAI (ngày mai tiếp tục vòng quay từ lịch sử
///    đã ghi). Lịch không lặp hằng ngày vì mỗi ngày là một luân chuyển mới.
class ReminderRotationCoordinator {
  ReminderRotationCoordinator(
    this._profileRepo,
    this._bitRepo,
    this._settings,
  );

  final ProfileRepository _profileRepo;
  final BitRepository _bitRepo;
  final Box<dynamic> _settings;

  /// Lập lại toàn bộ nhắc per-category (hôm nay + ngày mai).
  /// An toàn gọi nhiều lần: cancelAll nội bộ + không ném ra ngoài caller.
  Future<void> reschedule() async {
    final profile = _profileRepo.getActive();
    if (profile == null) {
      await NotificationService.cancelAllReminders();
      return;
    }
    if (!_profileRepo.getRemindersEnabled()) {
      // AC-35/bật-tắt nhắc: tắt ⇒ dọn sạch cả nhắc lặp cũ lẫn one-shot mới.
      await NotificationService.cancelAllReminders();
      return;
    }

    final service = ReminderPerCategoryService(_settings);
    final configs = <SessionConfig>[];
    for (final categoryId in profile.activeCategoryIds) {
      final categoryBits = _bitRepo.getByCategory(categoryId);
      if (categoryBits.isEmpty) continue;
      configs.add(SessionConfig(
        childProfileId: profile.id,
        categoryId: categoryId,
        bitIds: categoryBits.map((b) => b.id).toList(),
        speedMs: 800,
        maxCards: 10,
      ));
    }
    if (configs.isEmpty) return;

    final bits = _bitRepo.getAll();
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final tomorrow = today.add(const Duration(days: 1));
    final hours = profile.activeCategoryIds.isNotEmpty
        ? profileRepoSlotsHours(profile)
        : List<int>.of(kDefaultReminderSlots);

    // Hôm nay: lập lịch + ghi nhận kế hoạch đã chốt (luân chuyển ngày mai đúng).
    final todayPlan = service.planDay(
        day: today, bits: bits, configs: configs, slotHours: hours);
    for (final slot in todayPlan) {
      await service.recordReminded(slot.categoryId, slot.at);
    }
    // Ngày mai: tiếp tục vòng quay từ lịch sử (kể cả kế hoạch hôm nay vừa ghi).
    final tomorrowPlan = service.planDay(
        day: tomorrow, bits: bits, configs: configs, slotHours: hours);

    await NotificationService.schedulePerCategoryDay(
      [...todayPlan, ...tomorrowPlan],
      categoryLabels: kCategoryLabels,
      now: now,
    );

    // Xác nhận hiển thị (b): user bấm thông báo → ghi nhận bổ sung.
    NotificationService.onReminderConfirmed = (categoryId) {
      service.recordReminded(categoryId, DateTime.now());
    };
  }

  /// Slot giờ luân chuyển: lấy của danh mục active đầu tiên (ScheduleScreen
  /// chỉnh per-category; giá trị đầu tiên đại diện toàn khung giờ).
  List<int> profileRepoSlotsHours(profile) {
    if (profile.activeCategoryIds.isEmpty) {
      return List<int>.of(kDefaultReminderSlots);
    }
    final slots = _profileRepo
        .getReminderSlotsForCategory(profile.activeCategoryIds.first)
        .toList();
    return slots.isEmpty ? List<int>.of(kDefaultReminderSlots) : slots;
  }
}
