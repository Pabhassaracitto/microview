/// Helper THUẦN (không phụ thuộc Hive/plugin) cho nhắc nhở PER-CATEGORY
/// (P1-9 phần 2, PRD 6.5) — tách riêng để unit test được mà không cần
/// khởi tạo Hive/flutter_local_notifications.
///
/// Ba thứ được chuẩn hóa ở đây:
/// 1. Khóa Hive lưu slot giờ của từng danh mục (`reminder_slots_<categoryId>`).
/// 2. Chuẩn hóa danh sách giờ do user chỉnh (0..23, sắp xếp, tối đa 3 slot).
/// 3. ID notification ỔN ĐỊNH theo cặp (categoryId, slotIndex) — hashCode Dart
///    không ổn định giữa các lần chạy nên phải tự băm chuỗi.
library;

/// Mặc định Doman: sáng / chiều / tối (PRD 6.5 — 3 buổi/ngày).
const List<int> kDefaultReminderSlots = [8, 14, 19];

/// Số buổi tối đa mỗi ngày (3 buổi/ngày — Doman).
const int kReminderSlotsPerDay = 3;

/// Tiền tố khóa Hive cho slot giờ từng danh mục.
const String kReminderSlotsKeyPrefix = 'reminder_slots_';

/// Khóa Hive của slot giờ riêng cho một danh mục.
String reminderSlotsKey(String categoryId) =>
    '$kReminderSlotsKeyPrefix$categoryId';

/// Chuẩn hóa danh sách giờ nhắc: chỉ nhận số nguyên 0..23, bỏ trùng, sắp xếp
/// tăng dần, tối đa [kReminderSlotsPerDay] slot.
///
/// [fallbackToDefault] = true (mặc định — dùng cho cấu hình per-category):
/// rỗng/không hợp lệ → `[8, 14, 19]` (không bao giờ trả rỗng — nếu rỗng thì
/// "bật nhắc nhở" sẽ im lặng, user không hiểu vì sao). false (dùng cho API
/// toàn cục cũ): rỗng → rỗng, giữ đúng hành vi `scheduleReminders([])`.
List<int> normalizeReminderSlots(dynamic raw,
    {bool fallbackToDefault = true}) {
  List<int> fallback() =>
      fallbackToDefault ? List<int>.of(kDefaultReminderSlots) : <int>[];

  if (raw is! List) return fallback();

  final seen = <int>{};
  final result = <int>[];
  for (final value in raw) {
    if (value is! int || value < 0 || value > 23) continue;
    if (!seen.add(value)) continue;
    result.add(value);
  }
  if (result.isEmpty) return fallback();
  result.sort();
  return result.take(kReminderSlotsPerDay).toList();
}

/// Băm chuỗi ổn định (giống pattern `_idForSlot` cũ) — cùng input ⇒ cùng ID
/// trên mọi lần chạy, mọi nền tảng.
int stableHash(String input) {
  var sum = 0;
  for (final c in input.codeUnits) {
    sum = (sum * 31 + c) & 0x7FFFFFFF;
  }
  return sum;
}

/// ID notification cho (categoryId, slotIndex).
///
/// - Ổn định: cùng cặp ⇒ cùng ID (hủy/đặt lại đúng thông báo cũ).
/// - Không đụng ID toàn cục cũ (`_idForSlot` nằm trong 0..999_999): miền mới
///   là 1_000_000..1_999_999 để bản cũ và bản mới không hủy nhầm của nhau
///   trong giai đoạn chuyển tiếp.
int reminderNotificationId(String categoryId, int slotIndex) {
  final base = stableHash('microview_reminder_cat:$categoryId');
  return 1000000 + ((base * 31 + slotIndex) % 1000000);
}

/// Tiêu đề thông báo cho một buổi học của một danh mục.
String reminderTitle(String categoryLabel) => 'MicroView — giờ học $categoryLabel';

/// Nội dung thông báo: buổi thứ mấy / tổng số buổi + tên danh mục.
String reminderBody({
  required String categoryLabel,
  required int slotIndex,
  required int totalSlots,
}) {
  final total = totalSlots > 0 ? totalSlots : kReminderSlotsPerDay;
  return 'Buổi ${slotIndex + 1}/$total — $categoryLabel đang chờ bé ✨';
}

/// Buổi nào trong ngày (chỉ để hiển thị phụ trong UI chọn giờ).
String reminderPartOfDay(int hour) {
  if (hour < 11) return 'sáng';
  if (hour < 17) return 'chiều';
  return 'tối';
}
