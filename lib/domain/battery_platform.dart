/// AC-47 — chọn "thiết bị có pin để đọc" theo nền tảng.
///
/// - `dart:io` (Android/iOS/desktop/test VM) → bản thật: chỉ Android + iOS.
/// - Web và phần còn lại → bản stub.
export 'battery_platform_stub.dart'
    if (dart.library.io) 'battery_platform_io.dart';
