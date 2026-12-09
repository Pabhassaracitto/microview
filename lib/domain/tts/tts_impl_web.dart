import 'dart:js_interop';
import 'package:web/web.dart' as web;

/// Impl TTS cho nền web bằng Web Speech API (speechSynthesis) — flutter_tts
/// không có bản web nên mọi call bị MissingPluginException → im lặng.
///
/// - Ưu tiên giọng tiếng Việt nếu trình duyệt/OS có (Android có Google TTS).
/// - Không có giọng vi → vẫn đọc với hint lang=vi-VN (giọng mặc định).
/// - Trình duyệt không hỗ trợ → _failed → no-op vĩnh viễn (AC-43).
class TtsPlatform {
  TtsPlatform._();

  static bool _failed = false;

  static Future<void> speak(String text) async {
    if (_failed) return;
    try {
      final synth = web.window.speechSynthesis;
      synth.cancel();
      final utterance = web.SpeechSynthesisUtterance(text);
      utterance.lang = 'vi-VN';
      utterance.rate = 0.8; // Web Speech nhanh hơn flutter_tts cùng giá trị
      utterance.pitch = 1.1;
      utterance.volume = 1.0;
      final voices = synth.getVoices().toDart;
      for (final v in voices) {
        if (v.lang.toLowerCase().startsWith('vi')) {
          utterance.voice = v;
          break;
        }
      }
      synth.speak(utterance);
    } catch (_) {
      _failed = true;
    }
  }

  static Future<void> stop() async {
    if (_failed) return;
    try {
      web.window.speechSynthesis.cancel();
    } catch (_) {}
  }
}
