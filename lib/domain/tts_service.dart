import 'tts/tts_impl_native.dart'
    if (dart.library.html) 'tts/tts_impl_web.dart' as impl;

/// TTS đọc tên Bit — fallback theo AC-28 (ưu tiên ghi âm cha mẹ, làm sau).
/// AC-12: gọi NGAY khi thẻ xuất hiện (fire-and-forget, không chặn timer).
///
/// Nền tảng (conditional import):
/// - Web: Web Speech API (flutter_tts KHÔNG có bản web — MissingPluginException
///   khiến âm thanh im lặng hoàn toàn — bug user báo).
/// - Android/iOS: flutter_tts vi-VN.
/// Thiếu TTS / lỗi init → tự vô hiệu, không crash (tinh thần AC-43).
class TtsService {
  TtsService._();

  static Future<void> speak(String text) => impl.TtsPlatform.speak(text);

  static Future<void> stop() => impl.TtsPlatform.stop();

  /// GỌI TRONG GESTURE CHẤM ĐẦU TIÊN (tap BẮT ĐẦU NGAY): làm ấm Web Speech
  /// API — trình duyệt chặn speechSynthesis nếu không có user activation;
  /// phát một utterance cực ngắn trong gesture sẽ mở khóa các lần đọc sau.
  /// Native: không cần (no-op).
  static Future<void> unlock() => impl.TtsPlatform.unlock();
}
