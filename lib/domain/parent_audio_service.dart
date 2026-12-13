import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:hive/hive.dart';
import 'package:path_provider/path_provider.dart';
import 'package:record/record.dart';
import 'package:microview/domain/parent_audio_files.dart';

abstract class ParentRecorder {
  Future<bool> hasPermission();
  Future<void> start(String path);
  Future<String?> stop();
  Future<void> dispose();
}

abstract class ParentAudioStorage {
  Future<String> newPath(String bitId);
  Future<String?> get(String bitId);
  Future<void> put(String bitId, String path);
  Future<void> remove(String bitId);
  Future<bool> exists(String path);
  Future<void> deleteFile(String path);
}

class _Recorder implements ParentRecorder {
  final AudioRecorder _recorder = AudioRecorder();
  @override
  Future<bool> hasPermission() => _recorder.hasPermission();
  @override
  Future<void> start(String path) =>
      _recorder.start(const RecordConfig(), path: path);
  @override
  Future<String?> stop() => _recorder.stop();
  @override
  Future<void> dispose() => _recorder.dispose();
}

class _Storage implements ParentAudioStorage {
  static Future<Box<dynamic>>? _opening;
  Future<Box<dynamic>> get _box => _opening ??=
      Hive.openBox<dynamic>('parent_audio').catchError((Object error) {
        _opening = null;
        throw error;
      });
  @override
  Future<String> newPath(String bitId) async {
    final dir = await getApplicationDocumentsDirectory();
    final safeId = base64Url.encode(utf8.encode(bitId)).replaceAll('=', '');
    return '${dir.path}/parent_${safeId}_${DateTime.now().microsecondsSinceEpoch}.m4a';
  }
  @override
  Future<String?> get(String bitId) async => (await _box).get(bitId) as String?;
  @override
  Future<void> put(String bitId, String path) async => (await _box).put(bitId, path);
  @override
  Future<void> remove(String bitId) async => (await _box).delete(bitId);
  @override
  Future<bool> exists(String path) => parentAudioFileExists(path);
  @override
  Future<void> deleteFile(String path) => deleteParentAudioFile(path);
}

/// Recording is saved under a unique name; the old recording survives failed writes.
class ParentAudioService {
  ParentAudioService({ParentRecorder? recorder, ParentAudioStorage? storage})
      : _recorder = recorder ?? _Recorder(),
        _storage = storage ?? _Storage();

  final ParentRecorder _recorder;
  final ParentAudioStorage _storage;
  Timer? _timer;
  String? _bitId;
  String? _pendingPath;
  Future<String?>? _stopping;
  bool get isRecording => _bitId != null;
  bool get supported => !kIsWeb;

  Future<void> start(String bitId, {void Function()? onLimit}) async {
    if (!supported) throw UnsupportedError('Ghi âm không hỗ trợ trên web');
    if (bitId.isEmpty || isRecording || _stopping != null) {
      throw StateError('Không thể bắt đầu ghi âm');
    }
    if (!await _recorder.hasPermission()) {
      throw StateError('Cần cấp quyền microphone');
    }
    final path = await _storage.newPath(bitId);
    await _recorder.start(path);
    _bitId = bitId;
    _pendingPath = path;
    _timer = Timer(const Duration(seconds: 15), () async {
      try { await stop(); } catch (_) {} finally { onLimit?.call(); }
    });
  }

  Future<String?> stop() {
    if (_stopping != null) return _stopping!;
    if (_bitId == null) return Future.value(null);
    final id = _bitId!;
    final pending = _pendingPath;
    _timer?.cancel();
    _bitId = null;
    _pendingPath = null;
    final future = _finish(id, pending);
    _stopping = future;
    return future.whenComplete(() => _stopping = null);
  }

  Future<String?> _finish(String id, String? pending) async {
    String? path;
    try {
      path = await _recorder.stop();
      if (path == null || !await _storage.exists(path)) {
        if (pending != null) await _storage.deleteFile(pending);
        return null;
      }
      final old = await _storage.get(id);
      await _storage.put(id, path);
      if (old != null && old != path) {
        try { await _storage.deleteFile(old); } catch (_) {}
      }
      return path;
    } catch (_) {
      if (path != null || pending != null) {
        try { await _storage.deleteFile(path ?? pending!); } catch (_) {}
      }
      rethrow;
    }
  }

  Future<String?> pathFor(String bitId) async {
    if (!supported) return null;
    final path = await _storage.get(bitId);
    return path != null && await _storage.exists(path) ? path : null;
  }

  Future<void> delete(String bitId) async {
    final path = await _storage.get(bitId);
    await _storage.remove(bitId);
    if (path != null) await _storage.deleteFile(path);
  }

  Future<void> dispose() async {
    _timer?.cancel();
    if (isRecording || _stopping != null) await stop();
    await _recorder.dispose();
  }
}
