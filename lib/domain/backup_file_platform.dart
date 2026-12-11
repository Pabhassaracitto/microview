/// Chọn phần ghi file backup theo nền tảng (cùng pattern
/// `tier2_cache_platform.dart`):
/// - Có `dart:io` (Android/iOS/desktop/test VM) → ghi file tạm thật.
/// - Web → stub trả `null`; caller dùng chuỗi JSON trực tiếp (tải xuống/copy).
export 'backup_file_platform_stub.dart'
    if (dart.library.io) 'backup_file_platform_io.dart';
