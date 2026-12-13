import 'package:flutter/material.dart';
import 'package:microview/core/constants/app_colors.dart';
import 'package:microview/core/constants/doman_constants.dart';
import 'package:microview/domain/settings_service.dart';
import 'package:microview/presentation/screens/parent/parent_audio_screen.dart';

/// Cài đặt cho phụ huynh. App mở settings box trước khi tạo màn hình.
class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key, this.service});

  /// Cho phép gateway hoặc test dùng chung service đã được khởi tạo.
  final SettingsService? service;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late final SettingsService _service;
  late int _cardDisplayMs;
  late bool _soundEnabled;
  bool _savingSpeed = false;
  bool _savingSound = false;

  @override
  void initState() {
    super.initState();
    _service = widget.service ?? SettingsService();
    _cardDisplayMs = _service.cardDisplayMs;
    _soundEnabled = _service.soundEnabled;
  }

  Future<void> _saveSpeed(double value) async {
    setState(() => _savingSpeed = true);
    try {
      await _service.setCardDisplayMs(value.round());
    } catch (_) {
      if (mounted) {
        setState(() => _cardDisplayMs = _service.cardDisplayMs);
        _showSaveError();
      }
    } finally {
      if (mounted) setState(() => _savingSpeed = false);
    }
  }

  Future<void> _saveSound(bool value) async {
    setState(() {
      _soundEnabled = value;
      _savingSound = true;
    });
    try {
      await _service.setSoundEnabled(value);
    } catch (_) {
      if (mounted) {
        setState(() => _soundEnabled = _service.soundEnabled);
        _showSaveError();
      }
    } finally {
      if (mounted) setState(() => _savingSound = false);
    }
  }

  void _showSaveError() {
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Không thể lưu cài đặt. Vui lòng thử lại.')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(title: const Text('Cài đặt')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Thời gian hiển thị mỗi thẻ',
                      style: theme.textTheme.titleMedium),
                  const SizedBox(height: 8),
                  Text('$_cardDisplayMs mili giây',
                      style: theme.textTheme.bodyLarge),
                  Slider(
                    min: DomanConstants.minCardDisplayMs.toDouble(),
                    max: DomanConstants.maxCardDisplayMs.toDouble(),
                    divisions: 15,
                    value: _cardDisplayMs.toDouble(),
                    label: '$_cardDisplayMs mili giây',
                    onChanged: _savingSpeed
                        ? null
                        : (value) => setState(() => _cardDisplayMs = value.round()),
                    onChangeEnd: _savingSpeed ? null : _saveSpeed,
                  ),
                  const Text('Ngắn hơn: nhanh hơn · Dài hơn: chậm hơn'),
                ],
              ),
            ),
          ),
          ListTile(
            leading: const Icon(Icons.mic),
            title: const Text('Giọng nói của cha mẹ'),
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
              settings: const RouteSettings(name: '/parent-audio'),
              builder: (_) => const ParentAudioScreen(),
            )),
          ),
          const SizedBox(height: 8),
          Card(
            child: SwitchListTile(
              title: const Text('Âm thanh'),
              subtitle: const Text('Phát âm thanh trong buổi học'),
              value: _soundEnabled,
              onChanged: _savingSound ? null : _saveSound,
            ),
          ),
        ],
      ),
    );
  }
}
