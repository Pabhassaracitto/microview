import 'dart:io';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:microview/core/database/hive_setup.dart';
import 'package:microview/data/models/bit.dart';
import 'package:microview/data/models/intelligence_program.dart';
import 'package:microview/data/repositories/bit_repository.dart';
import 'package:microview/domain/custom_bit_service.dart';

Future<Uint8List> testImage() async {
  final recorder = ui.PictureRecorder();
  final canvas = ui.Canvas(recorder);
  canvas.drawColor(const ui.Color(0xffffffff), ui.BlendMode.src);
  canvas.drawRect(const ui.Rect.fromLTWH(400, 400, 200, 200), ui.Paint()..color = const ui.Color(0xff000000));
  final picture = recorder.endRecording();
  final image = await picture.toImage(1024, 1024);
  final bytes = (await image.toByteData(format: ui.ImageByteFormat.png))!.buffer.asUint8List();
  image.dispose();
  picture.dispose();
  return bytes;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  late Box<Bit> box;
  late CustomBitService service;
  setUpAll(() async {
    dir = await Directory.systemTemp.createTemp('custom_bit');
    Hive.init(dir.path);
    Hive.registerAdapter(BitAdapter());
    Hive.registerAdapter(BitSourceAdapter());
    Hive.registerAdapter(IntelligenceProgramAdapter());
    box = await Hive.openBox<Bit>(HiveSetup.bitsBox);
    service = CustomBitService(BitRepository());
  });
  setUp(() async => box.clear());
  tearDownAll(() async { await Hive.close(); await dir.delete(recursive: true); });

  test('lưu Hive, đọc lại và id khác nhau trong cùng giây', () async {
    final bytes = await testImage();
    Future<Bit> create() => service.create(nameVi: 'Hổ Đông Dương', nameEn: 'Indochinese tiger',
      facts: ['Một', 'Hai', 'Ba'], imageBytes: bytes, approved: true);
    final first = await create();
    final second = await create();
    expect(first.id, isNot(second.id));
    await box.close();
    box = await Hive.openBox<Bit>(HiveSetup.bitsBox);
    final stored = BitRepository().getById(first.id)!;
    expect(stored.source, BitSource.custom);
    expect(stored.categoryId, 'custom');
    expect(stored.imagePath, startsWith('data:image/png;base64,'));
    expect(stored.intelligencePrograms.map((p) => p.fact), ['Một', 'Hai', 'Ba']);
  });

  test('thiếu dữ kiện, tên chung và chưa duyệt đều bị chặn', () async {
    final bytes = await testImage();
    Future<Bit> create(String name, List<String> facts, bool approved) => service.create(
      nameVi: name, nameEn: 'Tiger', facts: facts, imageBytes: bytes, approved: approved);
    await expectLater(create('Hổ', ['Một', '', 'Ba'], true), throwsFormatException);
    await expectLater(create('con vật', ['Một', 'Hai', 'Ba'], true), throwsFormatException);
    await expectLater(create('Hổ', ['Một', 'Hai', 'Ba'], false), throwsFormatException);
    expect(box.isEmpty, isTrue);
  });
}
