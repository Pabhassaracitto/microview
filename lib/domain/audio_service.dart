import 'package:just_audio/just_audio.dart';
import 'package:microview/domain/tts_service.dart';
import 'package:microview/domain/parent_audio_service.dart';

/// Phát audio ghi sẵn của Bit (schema 7.3 — AC-28: audio thật > TTS).
/// Lỗi asset (file thiếu) → fallback TTS — session không bao giờ im lặng.
class AudioService {
  AudioService._();

  static final AudioPlayer _player = AudioPlayer();
  static final ParentAudioService _parentAudio = ParentAudioService();
  static int _generation = 0;

  /// Parent recording, then bundled audio, then speech. A stop or a newer
  /// card invalidates an outstanding storage lookup.
  static Future<void> playBit(String bitId, String? assetPath, String text) async {
    final generation = ++_generation;
    String? path;
    try { path = await _parentAudio.pathFor(bitId); } catch (_) {}
    if (generation != _generation) return;
    if (path != null) {
      try {
        await _player.setFilePath(path);
        if (generation != _generation) return;
        await _player.play();
        return;
      } catch (_) {}
    }
    if (generation != _generation) return;
    if (assetPath != null && assetPath.isNotEmpty) {
      try {
        await _player.setAsset(assetPath);
        if (generation != _generation) return;
        await _player.play();
        return;
      } catch (_) {}
    }
    if (generation == _generation && text.isNotEmpty) await TtsService.speak(text);
  }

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
    _generation++;
    try {
      await _player.stop();
    } catch (_) {}
  }
}
