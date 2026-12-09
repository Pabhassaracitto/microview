import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:microview/core/database/hive_setup.dart';
import 'package:microview/data/models/child_bit_progress.dart';
import 'package:microview/data/repositories/progress_repository.dart';

void main() {
  late Directory directory;
  late Box<ChildBitProgress> box;
  late ProgressRepository repository;

  setUpAll(() async {
    directory = await Directory.systemTemp.createTemp('progress_test');
    Hive.init(directory.path);
    Hive.registerAdapter(ChildBitProgressAdapter());
    box = await Hive.openBox<ChildBitProgress>(HiveSetup.progressBox);
    repository = ProgressRepository();
  });

  setUp(() async {
    await box.clear();
  });

  tearDownAll(() async {
    await Hive.close();
    await directory.delete(recursive: true);
  });

  test('tạo tiến độ mới và lưu hai mức biên 1 và 10', () async {
    await repository.setIntelligenceLevel('child', 'bit', 1);
    expect(repository.getForBit('child', 'bit')!.viewCount, 0);
    expect(repository.getForBit('child', 'bit')!.currentIntelligenceProgramLevel, 1);
    await repository.setIntelligenceLevel('child', 'bit', 10);
    await box.close();
    box = await Hive.openBox<ChildBitProgress>(HiveSetup.progressBox);
    repository = ProgressRepository();
    expect(repository.getForBit('child', 'bit')!.currentIntelligenceProgramLevel, 10);
  });

  test('từ chối level ngoài 1..10 và không ghi tiến độ', () async {
    for (final level in [0, 11]) {
      await expectLater(repository.setIntelligenceLevel('child', 'bit', level),
          throwsRangeError);
    }
    expect(repository.getForBit('child', 'bit'), isNull);
  });

  test('giữ lịch sử học và không sửa tiến độ của trẻ khác', () async {
    final lastViewed = DateTime(2020, 1, 1);
    final retired = DateTime(2021, 1, 1);
    await box.put('child_bit', ChildBitProgress(
      childId: 'child', bitId: 'bit', viewCount: 30,
      lastViewedAt: lastViewed, retiredAt: retired,
    ));
    await repository.setIntelligenceLevel('other', 'bit', 3);
    await repository.setIntelligenceLevel('child', 'bit', 7);
    final progress = repository.getForBit('child', 'bit')!;
    expect(progress.currentIntelligenceProgramLevel, 7);
    expect(progress.viewCount, 30);
    expect(progress.lastViewedAt, lastViewed);
    expect(progress.retiredAt, retired);
    expect(repository.getForBit('other', 'bit')!.currentIntelligenceProgramLevel, 3);
  });
}
