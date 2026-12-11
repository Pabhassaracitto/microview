import 'dart:convert';
import 'dart:io';

/// Thư mục con trong thư mục tạm của app chứa file backup vừa xuất.
const String kBackupTempSubdirectory = 'microview_backups';

/// Ghi file backup vào thư mục tạm mặc định trên nền tảng native.
///
/// Giống quyết định đã nghiệm thu ở PACK-15 (`tier2_cache_platform_io.dart`):
/// `path_provider` chỉ nằm ở `pubspec.lock` (transitive), KHÔNG khai trong
/// `pubspec.yaml` (file nam châm của cổng) và gọi plugin sẽ ném
/// `MissingPluginException` trong `flutter test`. `Directory.systemTemp` trên
/// Android/iOS chính là thư mục tạm do hệ điều hành cấp cho app (`cacheDir` /
/// `NSTemporaryDirectory`) — đủ để đính kèm/chia sẻ file mà không cần plugin.
///
/// Cổng muốn đổi thư mục (vd. `getTemporaryDirectory()` / `getApplicationDocumentsDirectory()`
/// khi thêm `path_provider` chính thức) chỉ cần gọi [writeBackupToDirectory]
/// hoặc tiêm `BackupFileWriter` vào `BackupService`.
Future<String?> writeBackupPlatformFile(String fileName, String contents) {
  final directory = Directory(
    '${Directory.systemTemp.path}${Platform.pathSeparator}'
    '$kBackupTempSubdirectory',
  );
  return writeBackupToDirectory(directory, fileName, contents);
}

/// Ghi [contents] (UTF-8) thành [fileName] bên trong [directory].
/// Trả đường dẫn file đã ghi; `null` nếu tên file rỗng hoặc ghi thất bại.
Future<String?> writeBackupToDirectory(
  Directory directory,
  String fileName,
  String contents,
) async {
  final safeName = _baseName(fileName);
  if (safeName.isEmpty) return null;
  try {
    await directory.create(recursive: true);
    final file = File('${directory.path}${Platform.pathSeparator}$safeName');
    await file.writeAsString(contents, encoding: utf8, flush: true);
    return file.path;
  } catch (_) {
    // Hết dung lượng / không có quyền ghi ⇒ null, không ném lỗi lên UI.
    return null;
  }
}

/// Chỉ giữ phần tên file — chống `../` hay `\` thoát khỏi thư mục tạm.
String _baseName(String fileName) {
  final name = fileName.replaceAll('\\', '/').split('/').last.trim();
  if (name.isEmpty || name == '.' || name == '..') return '';
  return name;
}
