import 'dart:io';

Future<bool> parentAudioFileExists(String path) => File(path).exists();
Future<void> deleteParentAudioFile(String path) async {
  final file = File(path);
  if (await file.exists()) await file.delete();
}
