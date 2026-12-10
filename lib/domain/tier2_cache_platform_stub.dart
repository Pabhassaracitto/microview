import 'package:microview/domain/tier2_cache_store.dart';

/// Bản WEB của TIER 2.
///
/// Trình duyệt không cho ghi file tuỳ ý và cũng tự cache HTTP, nên ở đây:
/// - Không có cache file (`readPath`/`write` trả `null`).
/// - Không tải nhị phân thủ công (`tier2PlatformDownload` trả `null`);
///   `Tier2Service.resolve` trên web trả thẳng URL Pages để `Image.network`
///   nạp ảnh (cache HTTP của trình duyệt lo phần "tải 1 lần").
class WebTier2CacheStore implements Tier2CacheStore {
  const WebTier2CacheStore();

  @override
  Future<String?> readPath(String fileName) async => null;

  @override
  Future<String?> write(String fileName, List<int> bytes) async => null;
}

/// Kho cache mặc định cho nền tảng hiện tại.
Tier2CacheStore createTier2CacheStore() => const WebTier2CacheStore();

/// Web: không tải nhị phân vào bộ nhớ (ảnh do trình duyệt nạp từ URL).
Future<List<int>?> tier2PlatformDownload(String url) async => null;
