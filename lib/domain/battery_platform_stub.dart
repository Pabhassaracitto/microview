/// Bản WEB của phép dò "thiết bị có pin".
///
/// Trình duyệt có Battery Status API (qua `battery_plus`) → thử đọc; lỗi/không
/// hỗ trợ thì `BatteryPlusLevelSource` tự trả `null` ⇒ im lặng.
bool get isBatteryCapableDevice => true;
