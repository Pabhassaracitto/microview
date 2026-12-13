import 'package:flutter_test/flutter_test.dart';
import 'package:microview/domain/parent_audio_service.dart';

class FakeRecorder implements ParentRecorder {
  String? path;
  @override
  Future<bool> hasPermission() async => true;
  @override
  Future<void> start(String path) async { this.path = path; }
  @override
  Future<String?> stop() async => path;
  @override
  Future<void> dispose() async {}
}

class FakeStorage implements ParentAudioStorage {
  final paths = <String, String>{};
  final files = <String>{};
  int sequence = 0;
  @override
  Future<String> newPath(String bitId) async {
    final path = '$bitId-${sequence++}.m4a';
    files.add(path);
    return path;
  }
  @override
  Future<String?> get(String bitId) async => paths[bitId];
  @override
  Future<void> put(String bitId, String path) async { paths[bitId] = path; }
  @override
  Future<void> remove(String bitId) async { paths.remove(bitId); }
  @override
  Future<bool> exists(String path) async => files.contains(path);
  @override
  Future<void> deleteFile(String path) async { files.remove(path); }
}

void main() {
  test('record and stop persists path; overwrite and delete clean up files', () async {
    final storage = FakeStorage();
    final service = ParentAudioService(recorder: FakeRecorder(), storage: storage);
    await service.start('bit');
    expect(await service.stop(), 'bit-0.m4a');
    expect(storage.paths['bit'], 'bit-0.m4a');
    await service.start('bit');
    await service.stop();
    expect(storage.files, {'bit-1.m4a'});
    await service.delete('bit');
    expect(storage.paths, isEmpty);
    expect(storage.files, isEmpty);
    await service.dispose();
  });

  test('parent file is selected only when it exists, otherwise fallback', () async {
    final storage = FakeStorage();
    final service = ParentAudioService(recorder: FakeRecorder(), storage: storage);
    storage.paths['bit'] = 'parent.m4a';
    storage.files.add('parent.m4a');
    expect(await service.pathFor('bit'), 'parent.m4a');
    storage.files.clear();
    expect(await service.pathFor('bit'), isNull);
    expect(await service.pathFor('unknown'), isNull);
    await service.dispose();
  });
}
