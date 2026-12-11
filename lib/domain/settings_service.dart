import 'package:hive/hive.dart';
import 'package:microview/core/constants/doman_constants.dart';
import 'package:microview/core/database/hive_setup.dart';

/// Cài đặt dùng chung cho ứng dụng, lưu cùng settings box hiện có.
class SettingsService {
  SettingsService({Box<dynamic>? settingsBox})
      : _box = settingsBox ?? Hive.box<dynamic>(HiveSetup.settingsBox);

  static const cardDisplayMsKey = 'card_display_ms';
  static const soundEnabledKey = 'sound_enabled';

  final Box<dynamic> _box;

  int get cardDisplayMs {
    final value = _box.get(cardDisplayMsKey);
    if (value is! int) return DomanConstants.defaultCardDisplayMs;
    return value.clamp(
      DomanConstants.minCardDisplayMs,
      DomanConstants.maxCardDisplayMs,
    );
  }

  Future<void> setCardDisplayMs(int value) => _box.put(
        cardDisplayMsKey,
        value.clamp(
          DomanConstants.minCardDisplayMs,
          DomanConstants.maxCardDisplayMs,
        ),
      );

  bool get soundEnabled {
    final value = _box.get(soundEnabledKey);
    return value is bool ? value : true;
  }

  Future<void> setSoundEnabled(bool value) => _box.put(soundEnabledKey, value);
}
