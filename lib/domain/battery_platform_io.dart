import 'dart:io' show Platform;

/// AC-47 nhắm **thiết bị di động** (pin thật của máy): Android + iOS.
///
/// Desktop (Linux/macOS/Windows) ⇒ `false`: không đọc pin (máy dev/CI không có
/// pin hoặc pin không đáng nhắc). Nhờ vậy `flutter test` trên CI Linux KHÔNG
/// bao giờ chạm tới plugin `battery_plus` — không tạo timer/future treo.
bool get isBatteryCapableDevice => Platform.isAndroid || Platform.isIOS;
