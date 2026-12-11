import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:microview/core/database/hive_setup.dart';
import 'package:microview/domain/settings_service.dart';

void main() {
  late Directory directory;
  late Box<dynamic> box;
  late SettingsService service;

  setUpAll(() async {
    directory = await Directory.systemTemp.createTemp('settings_test');
    Hive.init(directory.path);
    box = await Hive.openBox<dynamic>(HiveSetup.settingsBox);
    service = SettingsService();
  });

  setUp(() async {
    await box.clear();
  });

  tearDownAll(() async {
    await Hive.close();
    await directory.delete(recursive: true);
  });

  test('mặc định 800 ms và bật âm thanh', () {
    expect(service.cardDisplayMs, 800);
    expect(service.soundEnabled, isTrue);
  });

  test('lưu cài đặt qua đóng và mở lại box', () async {
    await service.setCardDisplayMs(1200);
    await service.setSoundEnabled(false);
    await box.put('active_profile_id', 'child');
    await box.close();
    box = await Hive.openBox<dynamic>(HiveSetup.settingsBox);
    service = SettingsService();
    expect(service.cardDisplayMs, 1200);
    expect(service.soundEnabled, isFalse);
    expect(box.get('active_profile_id'), 'child');
  });

  test('giới hạn giá trị ghi và đọc trong 500–2000 ms', () async {
    await service.setCardDisplayMs(100);
    expect(box.get(SettingsService.cardDisplayMsKey), 500);
    await service.setCardDisplayMs(3000);
    expect(box.get(SettingsService.cardDisplayMsKey), 2000);
    await box.put(SettingsService.cardDisplayMsKey, 499);
    expect(service.cardDisplayMs, 500);
    await box.put(SettingsService.cardDisplayMsKey, 2001);
    expect(service.cardDisplayMs, 2000);
    for (final value in [500, 2000]) {
      await service.setCardDisplayMs(value);
      expect(service.cardDisplayMs, value);
    }
  });

  test('giá trị sai kiểu dùng mặc định an toàn', () async {
    await box.put(SettingsService.cardDisplayMsKey, '800');
    await box.put(SettingsService.soundEnabledKey, 'false');
    expect(service.cardDisplayMs, 800);
    expect(service.soundEnabled, isTrue);
  });
}
