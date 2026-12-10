/// Hợp đồng (interface) cho phần phụ thuộc NỀN TẢNG của TIER 2.
///
/// Tách riêng khỏi `tier2_service.dart` để:
/// - File này THUẦN Dart (không `dart:io`) ⇒ unit test không cần plugin,
///   web build không bị kéo `dart:io` vào.
/// - Phần cài đặt thật (ổ đĩa + HTTP) nằm ở `tier2_cache_platform_io.dart`,
///   bản web ở `tier2_cache_platform_stub.dart` — chọn bằng conditional export.
library;

/// Hàm tải nhị phân từ một URL. Trả `null` khi lỗi/mất mạng (không ném).
typedef Tier2Downloader = Future<List<int>?> Function(String url);

/// Kho cache cục bộ cho ảnh TIER 2 (mỗi nền tảng tự cài đặt).
abstract class Tier2CacheStore {
  /// Đường dẫn file đã cache trên máy, `null` nếu chưa có (cache miss).
  Future<String?> readPath(String fileName);

  /// Ghi [bytes] thành [fileName] trong cache; trả đường dẫn đọc lại được,
  /// `null` nếu không ghi được (hết chỗ, quyền, nền tảng không có ổ đĩa).
  Future<String?> write(String fileName, List<int> bytes);
}
