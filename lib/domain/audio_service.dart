import 'package:just_audio/just_audio.dart';
import 'package:microview/domain/tts_service.dart';

/// Phát audio ghi sẵn của Bit (schema 7.3 — AC-28: audio thật > TTS).
/// Lỗi asset (file thiếu) → fallback TTS — session không bao giờ im lặng.
class AudioService {
  AudioService._();

  static final AudioPlayer _player = AudioPlayer();

  /// Fire-and-forget: đặt asset + phát; lỗi → đọc bằng TTS fallbackText.
  static Future<void> play(String assetPath, {String? fallbackText}) async {
    try {
      await _player.setAsset(assetPath);
      await _player.play();
    } catch (e) {
      if (fallbackText != null && fallbackText.isNotEmpty) {
        await TtsService.speak(fallbackText);
      }
    }
  }

  static Future<void> stop() async {
    try {
      await _player.stop();
    } catch (_) {}
  }
}
