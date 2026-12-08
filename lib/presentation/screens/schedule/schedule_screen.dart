import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:microview/core/providers/repository_providers.dart';
import 'package:microview/domain/notification_service.dart';
import 'package:microview/domain/tts_service.dart';

String _formatHour(int hour) => '${hour.toString().padLeft(2, '0')}:00';

/// Schedule Manager (PRD 6.5 — AC-11/34): 3 slot giờ tùy chỉnh,
/// nhắc nhở local notification, "Bỏ qua hôm nay" không penalty.
class ScheduleScreen extends ConsumerStatefulWidget {
  const ScheduleScreen({super.key});

  @override
  ConsumerState<ScheduleScreen> createState() => _ScheduleScreenState();
}

class _ScheduleScreenState extends ConsumerState<ScheduleScreen> {
  bool _enabled = true;
  List<int> _slots = const [8, 14, 19];
  bool _loaded = false;

  @override
  void initState() {
    super.initState();
    final profileRepo = ref.read(profileRepositoryProvider);
    _enabled = profileRepo.getRemindersEnabled();
    _slots = profileRepo.getReminderSlots();
    _loaded = true;
  }

  Future<void> _saveAndReschedule() async {
    final profileRepo = ref.read(profileRepositoryProvider);
    await profileRepo.setRemindersEnabled(_enabled);
    await profileRepo.setReminderSlots(_slots);
    if (_enabled) {
      await NotificationService.scheduleReminders(_slots);
    } else {
      await NotificationService.cancelAllReminders();
    }
    TtsService.stop();
    if (mounted) setState(() {});
  }

  Future<void> _pickSlot(int index) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: _slots[index], minute: 0),
      helpText: 'Chọn giờ buổi ${index + 1}',
    );
    if (picked == null) return;
    // Làm tròn về đầu giờ để giữ nhịp "vài giây/buổi" của Doman.
    setState(() => _slots[index] = picked.hour);
    await _saveAndReschedule();
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content:
              Text('Buổi ${index + 1} nhắc lúc ${_formatHour(_slots[index])}')));
    }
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
                  subtitle: const Text('3 buổi/ngày theo phương pháp Doman (tr.51)',
                      style: TextStyle(fontSize: 12)),
                ),
                const SizedBox(height: 8),
                for (var i = 0; i < 3; i++)
                  Card(
                    elevation: 0,
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      onTap: _enabled ? () => _pickSlot(i) : null,
                      leading: Text(
                        ['🌅', '☀️', '🌙'][i],
                        style: const TextStyle(fontSize: 24),
                      ),
                      title: Text('Buổi ${i + 1}'),
                      subtitle: Text(
                        ['sáng sớm', 'chiều', 'tối — recommended by Doman'][i],
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: Text(
                        _formatHour(_slots[i]),
                        style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: _enabled
                                ? const Color(0xFF4CAF50)
                                : Colors.grey),
                      ),
                    ),
                  ),
                const SizedBox(height: 8),
                const Card(
                  elevation: 0,
                  child: Padding(
                    padding: EdgeInsets.all(14),
                    child: Text(
                      '"Tốt nhất bạn nên dạy trẻ vào buổi sáng hoặc buổi tối" — Glenn Doman (tr.51)\n\n'
                      'Khi bấm "Bỏ qua hôm nay" ở màn hình chính, nhắc nhở còn lại '
                      'trong ngày được tắt — không mất chuỗi 🔥, hẹn gặp bé ngày mai.',
                      style: TextStyle(fontSize: 12, color: Color(0xFF757575)),
                    ),
                  ),
                ),
              ],
            ),
    );
  }
}
