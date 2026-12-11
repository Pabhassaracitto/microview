import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:microview/core/database/hive_setup.dart';
import 'package:microview/core/providers/repository_providers.dart';
import 'package:microview/domain/notification_service.dart';
import 'package:microview/domain/reminder_rotation_coordinator.dart';
import 'package:microview/domain/reminder_slot_helper.dart';
import 'package:microview/domain/tts_service.dart';
import 'package:microview/presentation/screens/home/category_labels.dart';

String _formatHour(int hour) => '${hour.toString().padLeft(2, '0')}:00';

/// Schedule Manager (PRD 6.5 — AC-11/34): 3 slot giờ TÙY CHỈNH CHO TỪNG DANH
/// MỤC (P1-9 phần 2), nhắc nhở local notification, "Bỏ qua hôm nay" không
/// penalty.
///
/// Mỗi danh mục active của hồ sơ là một section (mặc định 8:00 / 14:00 / 19:00)
/// — đúng PRD "per category" thay cho slot toàn cục trước đây.
class ScheduleScreen extends ConsumerStatefulWidget {
  const ScheduleScreen({super.key});

  @override
  ConsumerState<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends ConsumerState<ScheduleScreen> {
  bool _enabled = true;
  /// categoryId → 3 giờ nhắc riêng.
  Map<String, List<int>> _slotsByCategory = const {};
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    final profileRepo = ref.read(profileRepositoryProvider);
    _enabled = profileRepo.getRemindersEnabled();
    _slotsByCategory = profileRepo.getReminderSlotsByCategory();
    _loaded = true;
  }

  Future<void> _saveAndReschedule() async {
    final profileRepo = ref.read(profileRepositoryProvider);
    await profileRepo.setRemindersEnabled(_enabled);
    await profileRepo.setReminderSlotsByCategory(_slotsByCategory);
    if (_enabled) {
      // PACK-44 (gateway wire): giờ đổi → đặt lại nhắc LUÂN CHUYỂN
      // per-category (one-shot hôm nay + ngày mai), không dùng lặp cũ.
      await ReminderRotationCoordinator(
        profileRepo,
        ref.read(bitRepositoryProvider),
        Hive.box<dynamic>(HiveSetup.settingsBox),
      ).reschedule();
    } else {
      await NotificationService.cancelAllReminders();
    }
    TtsService.stop();
    if (mounted) setState(() {});
  }


  Future<void> _pickSlot(String categoryId, int index) async {
    final slots = _slotsByCategory[categoryId];
    if (slots == null || index >= slots.length) return;
    final label = kCategoryLabels[categoryId] ?? categoryId;
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: slots[index], minute: 0),
      helpText: 'Giờ buổi ${index + 1} — $label',
    );
    if (picked == null) return;
    // Làm tròn về đầu giờ để giữ nhịp "vài giây/buổi" của Doman.
    final updated = List<int>.of(slots);
    updated[index] = picked.hour;
    setState(() {
      _slotsByCategory = {
        ..._slotsByCategory,
        categoryId: normalizeReminderSlots(updated),
      };
    });
    await _saveAndReschedule();
    if (mounted) {
      final saved = _slotsByCategory[categoryId]!;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text('$label — nhắc lúc ${saved.map(_formatHour).join(' · ')}'),
      ));
    }
  }

  static const _slotEmojis = ['🌅', '☀️', '🌙'];
  static const _slotHints = ['sáng sớm', 'chiều', 'tối — recommended by Doman'];

  Widget _categorySection(String categoryId, List<int> slots) {
    final label = kCategoryLabels[categoryId] ?? categoryId;
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 4, 4),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 4),
              child: Text(
                label,
                style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF333333)),
              ),
            ),
            for (var i = 0; i < slots.length; i++)
              ListTile(
                dense: true,
                onTap: _enabled ? () => _pickSlot(categoryId, i) : null,
                leading: Text(
                  i < _slotEmojis.length ? _slotEmojis[i] : '⏰',
                  style: const TextStyle(fontSize: 20),
                ),
                title: Text('Buổi ${i + 1}'),
                subtitle: Text(
                  i < _slotHints.length ? _slotHints[i] : 'buổi học bổ sung',
                  style: const TextStyle(fontSize: 12),
                ),
                trailing: Text(
                  _formatHour(slots[i]),
                  style: TextStyle(
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                      color:
                          _enabled ? const Color(0xFF4CAF50) : Colors.grey),
                ),
              ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text('Lịch học & nhắc nhở',
            style: TextStyle(
                color: Color(0xFF333333), fontWeight: FontWeight.bold)),
      ),
      body: !_loaded
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                if (kIsWeb)
                  const Card(
                    elevation: 0,
                    color: Color(0xFFFFF8E1),
                    child: ListTile(
                      leading: Text('🌐', style: TextStyle(fontSize: 22)),
                      title: Text('Cần app cài đặt để nhận thông báo',
                          style: TextStyle(fontSize: 14)),
                      subtitle: Text(
                          'Trên web chỉ xem/chỉnh giờ được — nhắc nhở hoạt động trên Android/iOS.',
                          style: TextStyle(fontSize: 12)),
                    ),
                  ),
                SwitchListTile(
                  value: _enabled,
                  onChanged: (v) async {
                    setState(() => _enabled = v);
                    await _saveAndReschedule();
                  },
                  activeColor: const Color(0xFF4CAF50),
                  title: const Text('Nhắc nhở học Bits',
                      style: TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: const Text(
                      'Mỗi danh mục 3 buổi/ngày theo phương pháp Doman (tr.51)',
                      style: TextStyle(fontSize: 12)),
                ),
                const SizedBox(height: 8),
                if (_slotsByCategory.isEmpty)
                  const Card(
                    elevation: 0,
                    child: ListTile(
                      leading: Text('📚', style: TextStyle(fontSize: 22)),
                      title: Text('Chưa có danh mục nào đang học',
                          style: TextStyle(fontSize: 14)),
                      subtitle: Text(
                          'Thêm danh mục ở màn hình chính để đặt giờ nhắc riêng.',
                          style: TextStyle(fontSize: 12)),
                    ),
                  )
                else
                  for (final entry in _slotsByCategory.entries)
                    _categorySection(entry.key, entry.value),
                const SizedBox(height: 8),
                const Card(
                  elevation: 0,
                  child: Padding(
                    padding: EdgeInsets.all(14),
                    child: Text(
                      '"Tốt nhất bạn nên dạy trẻ vào buổi sáng hoặc buổi tối" — Glenn Doman (tr.51)\n\n'
                      'Mỗi danh mục có 3 giờ nhắc riêng. Khi bấm "Bỏ qua hôm nay" ở màn hình chính, '
                      'nhắc nhở còn lại trong ngày được tắt — không mất chuỗi 🔥, hẹn gặp bé ngày mai.',
                      style: TextStyle(fontSize: 12, color: Color(0xFF757575)),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
