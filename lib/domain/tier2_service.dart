import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:microview/domain/tier2_cache_platform.dart';
import 'package:microview/domain/tier2_cache_store.dart';

/// TIER 1 = ảnh nằm trong bundle (`assets/bits/...`, ~4.2MB, 110 bits).
/// TIER 2 = ảnh của nội dung MỞ RỘNG (PACK-9..14) — KHÔNG bundle, nằm ở
/// `assets/tier2/...` trong repo và được tải on-demand từ GitHub Pages.
///
/// Quyết thiết kế (cổng chốt ở PR #20/#22, PACK-15): mọi path TIER 2 phải bắt
/// đầu bằng [kTier2PathPrefix]; path khác giữ nguyên (TIER 1 không đổi hành vi).
const String kTier2PathPrefix = 'assets/tier2/';

/// Gốc URL Pages của repo (deploy-web.yml: `--base-href "/microview/"`).
const String kTier2BaseUrl = 'https://pabhassaracitto.github.io/microview/';

/// Dịch path ảnh TIER 2 → nguồn hiển thị được (`String?` là đường dẫn file đã
/// cache trên máy, hoặc URL trên web), tải 1 lần rồi dùng lại cache.
///
/// Trả `null` khi: offline + chưa từng tải, HTTP lỗi, hoặc không ghi được
/// cache ⇒ UI hiển thị placeholder emoji của realm (AC-42 — session vẫn chạy).
///
/// Không nén/không sửa ảnh (quy tắc "chỉ ảnh đẹp"): tải nguyên byte rồi ghi
/// nguyên byte.
class Tier2Service {
  final Tier2Downloader _downloader;
  final Tier2CacheStore _cache;
  final String baseUrl;

  /// Gộp các lần gọi song song cùng một path (mở 2 thẻ liên tiếp không tải 2 lần).
  final Map<String, Future<String?>> _inFlight = {};

  Tier2Service({
    Tier2Downloader? downloader,
    Tier2CacheStore? cache,
    this.baseUrl = kTier2BaseUrl,
  })  : _downloader = downloader ?? tier2PlatformDownload,
        _cache = cache ?? createTier2CacheStore();

  /// Path này có phải TIER 2 (ảnh tải on-demand) hay không.
  static bool isTier2Path(String path) => path.startsWith(kTier2PathPrefix);

  /// URL Pages đầy đủ của một path TIER 2.
  static String tier2Url(String path, {String baseUrl = kTier2BaseUrl}) =>
      '$baseUrl$path';

  /// Tên file cache: giữ phần sau `assets/tier2/`, đổi `/` → `_` để nằm phẳng
  /// trong một thư mục cache (không đụng cấu trúc thư mục gốc).
  static String cacheFileName(String path) {
    final relative = isTier2Path(path)
        ? path.substring(kTier2PathPrefix.length)
        : path;
    return relative.replaceAll('/', '_');
  }

  /// Nguồn hiển thị cho [path].
  /// - Path TIER 1 (không bắt đầu `assets/tier2/`) ⇒ trả nguyên [path].
  /// - Web ⇒ trả URL (trình duyệt tự cache, không ghi được ổ đĩa).
  /// - Native ⇒ cache hit trả path file; cache miss thì tải rồi ghi cache.
  /// - Tải/ghi thất bại ⇒ `null`.
  Future<String?> resolve(String path) async {
    if (path.isEmpty) return path;
    if (!isTier2Path(path)) return path;

    final url = tier2Url(path, baseUrl: baseUrl);
    if (kIsWeb) return url;

    final fileName = cacheFileName(path);
    final cached = await _cache.readPath(fileName);
    if (cached != null) return cached;

    final pending = _inFlight[fileName];
    if (pending != null) return pending;

    final future = _downloadAndCache(url, fileName);
    _inFlight[fileName] = future;
    try {
      return await future;
    } finally {
      _inFlight.remove(fileName);
    }
  }

  Future<String?> _downloadAndCache(String url, String fileName) async {
    final bytes = await _downloader(url);
    if (bytes == null || bytes.isEmpty) return null;
    // Ghi cache thất bại ⇒ vẫn KHÔNG có nguồn hiển thị ổn định ⇒ null để UI
    // hiện placeholder, thay vì trả URL nửa vời (native không đọc được URL).
    return _cache.write(fileName, bytes);
  }
}

/// Instance dùng chung cho UI (widget không cần tự khởi tạo mỗi lần build).
final Tier2Service defaultTier2Service = Tier2Service();
