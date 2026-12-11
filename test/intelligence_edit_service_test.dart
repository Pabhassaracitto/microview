import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:microview/core/database/hive_setup.dart';
import 'package:microview/data/models/bit.dart';
import 'package:microview/data/models/child_bit_progress.dart';
import 'package:microview/data/models/child_profile.dart';
import 'package:microview/data/models/intelligence_program.dart';
import 'package:microview/domain/intelligence_edit_service.dart';

/// Unit test cho `IntelligenceEditService` (AC-25 / INTE-051).
void main() {
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('microview_intel_edit_svc');
    Hive.init(tempDir.path);
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(IntelligenceProgramAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(BitAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(ChildBitProgressAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(ChildProfileAdapter());
    }
    if (!Hive.isAdapterRegistered(4)) {
      Hive.registerAdapter(BitSourceAdapter());
    }
    if (!Hive.isAdapterRegistered(5)) {
      Hive.registerAdapter(BitPhaseAdapter());
    }
    await Hive.openBox<Bit>(HiveSetup.bitsBox, bytes: Uint8List(0));
    await Hive.openBox<ChildBitProgress>(HiveSetup.progressBox,
        bytes: Uint8List(0));
    await Hive.openBox<ChildProfile>(HiveSetup.profilesBox,
        bytes: Uint8List(0));
    await Hive.openBox(HiveSetup.settingsBox, bytes: Uint8List(0));
  });

  setUp(() async {
    await Hive.box<Bit>(HiveSetup.bitsBox).clear();
    await Hive.box<Bit>(HiveSetup.bitsBox).put('ant', makeBit());
  });

  tearDownAll(() async {
    try {
      await Hive.close();
      await tempDir.delete(recursive: true);
    } catch (_) {
      // Bỏ qua lỗi dọn dẹp trong môi trường test.
    }
  });

  late IntelligenceEditService service;

  setUp(() {
    service = IntelligenceEditService();
  });

  test('isValidFact: rỗng hoặc toàn khoảng trắng là không hợp lệ', () {
    expect(IntelligenceEditService.isValidFact(''), isFalse);
    expect(IntelligenceEditService.isValidFact('   \n\t'), isFalse);
    expect(IntelligenceEditService.isValidFact(' Kiến có 6 chân '), isTrue);
  });

  test('sửa một level: lưu đúng fact, trim, giữ nguyên các level khác', () async {
    await service.updateFacts('ant', {3: '  Kiến thợ đi tìm thức ăn.  '});

    final bit = service.getBit('ant')!;
    expect(bit.intelligencePrograms.map((p) => p.level).toList(),
        [1, 2, 3, 4, 5]);
    expect(bit.intelligencePrograms[2].fact, 'Kiến thợ đi tìm thức ăn.');
    expect(bit.intelligencePrograms[0].fact, 'Sự thật 1 của Con kiến.');
    expect(bit.intelligencePrograms[1].fact, 'Sự thật 2 của Con kiến.');
    expect(bit.intelligencePrograms[3].fact, 'Sự thật 4 của Con kiến.');
    expect(bit.intelligencePrograms[4].fact, 'Sự thật 5 của Con kiến.');
  });

  test('không ghi đè field khác của Bit và isUnlocked của từng level', () async {
    await service.updateFacts('ant', {1: 'Mới'});

    final bit = service.getBit('ant')!;
    expect(bit.id, 'ant');
    expect(bit.realmId, 'biology');
    expect(bit.categoryId, 'insects');
    expect(bit.nameVi, 'Con kiến');
    expect(bit.nameEn, 'Ant');
    expect(bit.imagePath, 'assets/bits/biology/insects/bio_insect_ant_001.webp');
    expect(bit.audioPathVi, 'assets/audio/ant.mp3');
    expect(bit.source, BitSource.custom);
    expect(bit.createdAt, DateTime(2026, 1, 1));
    expect(bit.intelligencePrograms[0].isUnlocked, isTrue);
    expect(bit.intelligencePrograms[1].isUnlocked, isFalse);
  });

  test('sửa nhiều level cùng lúc và đọc lại từ Hive đúng', () async {
    await service.updateFacts('ant', {2: 'Hai', 5: 'Năm'});

    final reread = Hive.box<Bit>(HiveSetup.bitsBox).get('ant')!;
    final byLevel = {
      for (final p in reread.intelligencePrograms) p.level: p.fact,
    };
    expect(byLevel[2], 'Hai');
    expect(byLevel[5], 'Năm');
    expect(byLevel[1], 'Sự thật 1 của Con kiến.');
    expect(byLevel[4], 'Sự thật 4 của Con kiến.');
  });

  test('fact rỗng hoặc khoảng trắng: ném ArgumentError, dữ liệu không đổi',
      () async {
    final before = service.getBit('ant')!.intelligencePrograms
        .map((p) => p.fact)
        .toList();

    await expectLater(
      service.updateFacts('ant', {1: '   '}),
      throwsArgumentError,
    );
    await expectLater(
      service.updateFacts('ant', {2: 'Hợp lệ', 4: ''}),
      throwsArgumentError,
    );

    final after = service.getBit('ant')!.intelligencePrograms
        .map((p) => p.fact)
        .toList();
    expect(after, before);
  });

  test('level ngoài 1–10: ném RangeError', () async {
    await expectLater(
      service.updateFacts('ant', {0: 'X'}),
      throwsRangeError,
    );
    await expectLater(
      service.updateFacts('ant', {11: 'X'}),
      throwsRangeError,
    );
  });

  test('Bit không tồn tại hoặc thiếu level: ném StateError, không ghi',
      () async {
    await expectLater(
      service.updateFacts('khong_co', {1: 'X'}),
      throwsStateError,
    );

    await Hive.box<Bit>(HiveSetup.bitsBox).put('short', makeBit(id: 'short', factCount: 2));
    await expectLater(
      service.updateFacts('short', {1: 'OK', 7: 'X'}),
      throwsStateError,
    );
    expect(service.getBit('short')!.intelligencePrograms[0].fact,
        'Sự thật 1 của Con kiến.');
  });

  test('map rỗng: ném ArgumentError', () async {
    await expectLater(
      service.updateFacts('ant', {}),
      throwsArgumentError,
    );
  });
}

Bit makeBit({String id = 'ant', int factCount = 5}) {
  return Bit(
    id: id,
    realmId: 'biology',
    categoryId: 'insects',
    nameVi: 'Con kiến',
    nameEn: 'Ant',
    imagePath: 'assets/bits/biology/insects/bio_insect_ant_001.webp',
    audioPathVi: 'assets/audio/ant.mp3',
    intelligencePrograms: List<IntelligenceProgram>.generate(
      factCount,
      (i) => IntelligenceProgram(
        level: i + 1,
        fact: 'Sự thật ${i + 1} của Con kiến.',
        isUnlocked: i == 0,
      ),
    ),
    source: BitSource.custom,
    createdAt: DateTime(2026, 1, 1),
  );
}
