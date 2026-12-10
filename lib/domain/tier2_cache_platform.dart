/// Chọn phần cài đặt nền tảng cho TIER 2:
/// - Có `dart:io` (Android/iOS/desktop/test VM) → cache file thật + HttpClient.
/// - Còn lại (web) → bản stub: không có ổ đĩa, trả URL để trình duyệt tự cache.
export 'tier2_cache_platform_stub.dart'
    if (dart.library.io) 'tier2_cache_platform_io.dart';
