import 'package:flutter_tts/flutter_tts.dart';

/// TTS đọc tên Bit — fallback theo AC-28 (ưu tiên ghi âm cha mẹ, làm sau).
/// AC-12: gọi NGAY khi thẻ xuất hiện (fire-and-forget, không chặn timer).
/// Nếu nền tảng không có TTS (thiết bị lạ) → tự vô hiệu, không crash.
class TtsService {
  TtsService._();

  static final FlutterTts _tts = FlutterTts();
  static bool _ready = false;
  static bool _failed = false;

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
