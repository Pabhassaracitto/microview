/// Chọn cách dựng ảnh TIER 2 theo nền tảng:
/// - Web: chỉ có URL ⇒ `Image.network`.
/// - Native (có `dart:io`): URL hoặc file cache ⇒ `Image.network`/`Image.file`.
export 'tier2_image_view_stub.dart'
    if (dart.library.io) 'tier2_image_view_io.dart';
