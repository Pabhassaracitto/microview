import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive/hive.dart';
import 'package:microview/data/models/bit.dart';
import 'package:microview/data/models/session_config.dart';
import 'package:microview/domain/reminder_per_category_service.dart';

Bit bit(String id, String category) => Bit(
      id: id,
      realmId: 'realm',
      categoryId: category,
      nameVi: id,
      imagePath: 'image',
      intelligencePrograms: const [],
      createdAt: DateTime.utc(2026),
    );

SessionConfig config(String category, List<String> ids) => SessionConfig(
      childProfileId: 'child',
      categoryId: category,
      bitIds: ids,
      speedMs: 800,
      maxCards: 10,
    );

void main() {
  late Directory directory;
  late Box<dynamic> box;
  late ReminderPerCategoryService service;
  final day = DateTime.utc(2026, 12, 11);
  final bits = [bit('a1', 'a'), bit('a2', 'a'), bit('b1', 'b')];
  final configs = [config('a', ['a1']), config('b', ['b1'])];

  setUp(() async {
    directory = await Directory.systemTemp.createTemp('reminder-test');
    Hive.init(directory.path);
    box = await Hive.openBox<dynamic>('settings');
    service = ReminderPerCategoryService(box);
  });

  tearDown(() async {
    await Hive.close();
    await directory.delete(recursive: true);
  });

  test('ba buổi mặc định, luân chuyển; lập lịch lại không ghi Hive', () {
    final slots = service.planDay(day: day, bits: bits, configs: configs);
    expect(slots.map((slot) => slot.at.hour), [8, 14, 19]);
    expect(slots.map((slot) => slot.categoryId), ['a', 'b', 'a']);
    expect(slots.every((slot) => slot.at.isUtc), isTrue);
    expect(box.get(kLastCategoryRemindedKey), isNull);
    expect(service.planDay(day: day, bits: bits, configs: configs)
        .map((slot) => slot.categoryId), ['a', 'b', 'a']);
  });

  test('chỉ danh mục có bit được chọn trong config tương ứng', () {
    final slots = service.planDay(
      day: day,
      bits: bits,
      configs: [config('a', ['missing', 'b1']), config('b', ['b1'])],
    );
    expect(slots.map((slot) => slot.categoryId), ['b', 'b', 'b']);
    expect(service.planDay(day: day, bits: [], configs: configs), isEmpty);
    expect(service.planDay(day: day, bits: bits, configs: []), isEmpty);
  });

  test('giờ hợp lệ duy nhất, tối đa ba; cấu hình rỗng không nhắc', () {
    final slots = service.planDay(
      day: day, bits: bits, configs: configs, slotHours: [19, 8, 14, 8, 25, -1, 20],
    );
    expect(slots.map((slot) => slot.at.hour), [8, 14, 19]);
    expect(service.planDay(day: day, bits: bits, configs: configs, slotHours: []), isEmpty);
  });

  test('lịch sử lưu Hive, ưu tiên chưa nhắc rồi cũ nhất; không ghi lùi', () async {
    await service.recordReminded('a', DateTime.utc(2026, 12, 10, 8));
    expect(service.planDay(day: day, bits: bits, configs: configs)
        .map((slot) => slot.categoryId), ['b', 'a', 'b']);
    await service.recordReminded('b', DateTime.utc(2026, 12, 10, 14));
    await service.recordReminded('a', DateTime.utc(2026, 12, 9));
    await box.close();
    box = await Hive.openBox<dynamic>('settings');
    service = ReminderPerCategoryService(box);
    expect(service.planDay(day: day, bits: bits, configs: configs)
        .map((slot) => slot.categoryId), ['a', 'b', 'a']);
  });

  test('bỏ qua lịch sử hỏng và từ chối categoryId rỗng', () async {
    await box.put(kLastCategoryRemindedKey, {'a': 'bad', 'b': 0});
    expect(service.planDay(day: day, bits: bits, configs: configs).first.categoryId, 'a');
    await expectLater(service.recordReminded('', day), throwsArgumentError);
  });
}
