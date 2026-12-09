import 'dart:js_interop';
import 'package:web/web.dart' as web;

/// Impl TTS cho nền web bằng Web Speech API (speechSynthesis) — flutter_tts
/// không có bản web nên mọi call bị MissingPluginException → im lặng.
///
/// - Browser chặn speechSynthesis khi chưa có user activation → PHẢI gọi
///   unlock() trong gesture chấm đầu tiên (tap BẮT ĐẦU NGAY) — phát một
///   utterance cực ngắn để "mở khóa", đồng thời load danh sách giọng.
/// - Ưu tiên giọng tiếng Việt nếu trình duyệt/OS có (Android có Google TTS).
/// - Firefox Android có thể không có engine TTS → im lặng; audio MP3 ghi
///   sẵn (AudioService) là đường chính, TTS chỉ là fallback.
class TtsPlatform {
  TtsPlatform._();

  static bool _failed = false;
  static web.SpeechSynthesisVoice? _viVoice;
  static bool _voiceHooked = false;

  /// Gọi trong gesture đầu tiên: warm-up + load giọng.
  static Future<void> unlock() async {
    if (_failed) return;
    try {
      final synth = web.window.speechSynthesis;
      _pickVoice(synth);
      if (!_voiceHooked) {
        _voiceHooked = true;
        synth.addEventListener(
            'voiceschanged',
            ((web.Event _) => _pickVoice(synth)).toJS);
      }
      // Utterance cực ngắn (chỉ dấu cách — nghe như im lặng) trong gesture
      // để trình duyệt cho phép các lần speak() sau.
      final warm = web.SpeechSynthesisUtterance(' ');
      if (_viVoice != null) {
        warm.voice = _viVoice!;
      }
      synth.speak(warm);
    } catch (_) {
      _failed = true;
    }
  }

  static void _pickVoice(web.SpeechSynthesis synth) {
    try {
      final voices = synth.getVoices().toDart;
      for (final v in voices) {
        if (v.lang.toLowerCase().startsWith('vi')) {
          _viVoice = v;
          return;
        }
      }
    } catch (_) {}
  }

  static Future<void> speak(String text) async {
    if (_failed) return;
    try {
      final synth = web.window.speechSynthesis;
      synth.cancel();
      final utterance = web.SpeechSynthesisUtterance(text);
      utterance.lang = 'vi-VN';
      utterance.rate = 0.8;
      utterance.pitch = 1.1;
      utterance.volume = 1.0;
      _pickVoice(synth);
      if (_viVoice != null) {
        utterance.voice = _viVoice!;
      }
      synth.speak(utterance);
    } catch (_) {
      // Không tắt hẳn ở runtime — lỗi policy ở 1 lần speak không nuốt hết.
    }
  }

  static Future<void> stop() async {
    if (_failed) return;
    try {
      web.window.speechSynthesis.cancel();
    } catch (_) {}
  }
}
