/// Bản WEB: trình duyệt không cho app ghi file tuỳ ý ra ổ đĩa.
///
/// Trả `null` để `BackupExportResult.filePath == null` (`isSavedToFile == false`);
/// chuỗi `BackupExportResult.json` vẫn đầy đủ để cổng wire nút tải xuống qua
/// Blob (`package:web` đã có) hoặc copy vào clipboard.
Future<String?> writeBackupPlatformFile(String fileName, String contents) async =>
    null;
