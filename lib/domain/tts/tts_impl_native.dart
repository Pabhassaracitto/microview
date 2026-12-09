import 'package:flutter_tts/flutter_tts.dart';

/// Impl TTS cho Android/iOS bằng flutter_tts (vi-VN).
class TtsPlatform {
  TtsPlatform._();

  static final FlutterTts _tts = FlutterTts();
  static bool _ready = false;
  static bool _failed = false;

  /// Native không cần gesture unlock — flutter_tts tự xin quyền khi nói.
  static Future<void> unlock() async {}

  static Future<void> _ensure() async {
    if (_ready || _failed) return;
    try {
      await _tts.setLanguage('vi-VN');
      await _tts.setSpeechRate(0.55);
      await _tts.setVolume(1.0);
      await _tts.setPitch(1.1);
      _ready = true;
    } catch (e) {
      // MissingPluginException hoặc lỗi init → tắt hẳn, mọi call sau no-op.
      _failed = true;
    }
  }

  static Future<void> speak(String text) async {
    await _ensure();
    if (!_ready) return;
    try {
      await _tts.stop();
      await _tts.speak(text);
    } catch (_) {
      // runtime lỗi một lần — không làm session chết (AC-43 tinh thần).
    }
  }

  static Future<void> stop() async {
    if (!_ready) return;
    try {
      await _tts.stop();
    } catch (_) {}
  }
}
