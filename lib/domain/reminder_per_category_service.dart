import 'package:hive/hive.dart';
import 'package:microview/data/models/bit.dart';
import 'package:microview/data/models/session_config.dart';
import 'package:microview/domain/reminder_slot_helper.dart';

/// Tách biệt lịch dự kiến khỏi thông báo thực tế: lập lịch không ghi lịch sử.
const String kLastCategoryRemindedKey = 'reminder_category_last_reminded_at';

class CategoryReminderSlot {
  const CategoryReminderSlot({required this.categoryId, required this.at});

  final String categoryId;
  final DateTime at;
}

/// Cổng cung cấp settings box đã mở và các cấu hình thực sự được phép học.
/// SessionConfig hiện không có trường cardDisplay chọn danh mục; danh sách
/// bitIds của từng config là nguồn lọc thẻ cụ thể, không phải speedMs.
class ReminderPerCategoryService {
  ReminderPerCategoryService(this.settings);

  final Box<dynamic> settings;

  Map<String, DateTime> _readHistory() {
    final raw = settings.get(kLastCategoryRemindedKey);
    if (raw is! Map) return {};
    final history = <String, DateTime>{};
    for (final entry in raw.entries) {
      if (entry.key is String && entry.value is int) {
        try {
          history[entry.key as String] = DateTime.fromMillisecondsSinceEpoch(
            entry.value as int,
            isUtc: true,
          );
        } on RangeError {
          // Dữ liệu cũ/hỏng không được làm hỏng toàn bộ lịch.
        }
      }
    }
    return history;
  }

  /// Lịch của ngày [day], tối đa ba giờ cấu hình (mặc định 8, 14, 19).
  /// Các danh mục phải có ít nhất một Bit nằm trong bitIds của config cùng
  /// categoryId. Danh mục chưa từng nhắc ưu tiên trước, sau đó lần nhắc cũ
  /// nhất; hòa thì so categoryId. Lịch sử giả lập chỉ sống trong lần gọi.
  /// Trả toàn bộ slot trong ngày, kể cả slot đã qua: caller chọn slot tương lai.
  List<CategoryReminderSlot> planDay({
    required DateTime day,
    required Iterable<Bit> bits,
    required Iterable<SessionConfig> configs,
    List<int> slotHours = kDefaultReminderSlots,
  }) {
    final allowed = <String, Set<String>>{};
    for (final config in configs) {
      if (config.categoryId.isEmpty) continue;
      allowed.putIfAbsent(config.categoryId, () => <String>{}).addAll(config.bitIds);
    }
    final categories = <String>{};
    for (final bit in bits) {
      if (allowed[bit.categoryId]?.contains(bit.id) ?? false) {
        categories.add(bit.categoryId);
      }
    }
    if (categories.isEmpty) return [];

    final ordered = categories.toList()..sort();
    final history = _readHistory();
    final hours = normalizeReminderSlots(slotHours, fallbackToDefault: false);
    final result = <CategoryReminderSlot>[];
    // Xếp lần lượt ít được nhắc nhất, không gán thời gian tương lai vào Hive.
    final queue = List<String>.of(ordered)
      ..sort((a, b) {
        final left = history[a];
        final right = history[b];
        if (left == null && right != null) return -1;
        if (left != null && right == null) return 1;
        final comparison = left == null ? 0 : left.compareTo(right!);
        return comparison == 0 ? a.compareTo(b) : comparison;
      });
    for (final hour in hours) {
      final category = queue.removeAt(0);
      final at = day.isUtc
          ? DateTime.utc(day.year, day.month, day.day, hour)
          : DateTime(day.year, day.month, day.day, hour);
      result.add(CategoryReminderSlot(categoryId: category, at: at));
      queue.add(category);
    }
    return result;
  }

  /// Chỉ gọi sau khi có bằng chứng nhắc thực sự; lập lịch/cancel không gọi.
  /// Không cho một callback cũ ghi lùi thời điểm đã xác nhận.
  Future<void> recordReminded(String categoryId, DateTime at) async {
    if (categoryId.isEmpty) throw ArgumentError.value(categoryId, 'categoryId');
    final history = _readHistory();
    final previous = history[categoryId];
    if (previous != null && !at.isAfter(previous)) return;
    history[categoryId] = at.toUtc();
    await settings.put(kLastCategoryRemindedKey, {
      for (final entry in history.entries)
        entry.key: entry.value.millisecondsSinceEpoch,
    });
  }
}
