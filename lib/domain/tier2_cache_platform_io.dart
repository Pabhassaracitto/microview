import 'dart:io';

import 'package:microview/domain/tier2_cache_store.dart';

/// Bản NATIVE (Android/iOS/desktop) của TIER 2 — không cần plugin:
/// `Directory.systemTemp` trỏ vào thư mục cache của app trên từng nền tảng
/// (Android: `.../cache`, iOS: `NSTemporaryDirectory`), nên KHÔNG phải thêm
/// `path_provider` vào `pubspec.yaml` (file nam châm — agent không được sửa).
class FileTier2CacheStore implements Tier2CacheStore {
  final Directory directory;

  FileTier2CacheStore({Directory? directory})
      : directory = directory ??
            Directory(
              '${Directory.systemTemp.path}${Platform.pathSeparator}'
              'microview_tier2',
            );

  /// Chỉ giữ tên file — chống `../` thoát khỏi thư mục cache.
  String _safeName(String fileName) {
    final normalized = fileName.replaceAll('\\', '/');
    return normalized.split('/').last;
  }

  @override
  Future<String?> readPath(String fileName) async {
    final name = _safeName(fileName);
    if (name.isEmpty) return null;
    try {
      final file = File('${directory.path}${Platform.pathSeparator}$name');
      if (!await file.exists()) return null;
      return file.path;
    } catch (_) {
      return null;
    }
  }

  @override
  Future<String?> write(String fileName, List<int> bytes) async {
    final name = _safeName(fileName);
    if (name.isEmpty) return null;
    try {
      await directory.create(recursive: true);
      final file = File('${directory.path}${Platform.pathSeparator}$name');
      await file.writeAsBytes(bytes, flush: true);
      return file.path;
    } catch (_) {
      return null;
    }
  }
}

/// Kho cache mặc định cho nền tảng hiện tại.
Tier2CacheStore createTier2CacheStore() => FileTier2CacheStore();

/// Tải nhị phân bằng `HttpClient` có sẵn của Dart (không cần package `http` —
/// `pubspec.yaml` là file nam châm). Lỗi mạng/HTTP ≠ 200 ⇒ `null`, KHÔNG ném.
Future<List<int>?> tier2PlatformDownload(String url) async {
  final client = HttpClient();
  try {
    final request = await client
        .getUrl(Uri.parse(url))
        .timeout(const Duration(seconds: 15));
    final response =
        await request.close().timeout(const Duration(seconds: 15));
    if (response.statusCode != HttpStatus.ok) return null;
    final bytes = <int>[];
    await for (final chunk in response) {
      bytes.addAll(chunk);
    }
    return bytes.isEmpty ? null : bytes;
  } catch (_) {
    return null;
  } finally {
    client.close(force: true);
  }
}
