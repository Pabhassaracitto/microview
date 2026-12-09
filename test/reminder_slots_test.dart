import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:microview/core/database/hive_setup.dart';
import 'package:microview/data/models/child_profile.dart';
import 'package:microview/data/repositories/profile_repository.dart';
import 'package:microview/domain/reminder_slot_helper.dart';

/// P1-9 phần 2 (PRD 6.5) — nhắc nhở PER-CATEGORY.
///
/// Bao phủ: helper slot giờ thuần (`reminder_slot_helper.dart`) +
/// `ProfileRepository` đọc/ghi slot riêng từng danh mục trên Hive tạm.
void main() {
  group('helper slot giờ (thuần)', () {
    test('mặc định Doman là 8/14/19', () {
      expect(kDefaultReminderSlots, [8, 14, 19]);
      expect(normalizeReminderSlots(null), [8, 14, 19]);
      expect(normalizeReminderSlots(<dynamic>[]), [8, 14, 19]);
      expect(normalizeReminderSlots('rác'), [8, 14, 19]);
    });

    test('chuẩn hóa: sắp xếp, bỏ trùng, bỏ giờ ngoài 0..23, tối đa 3', () {
      expect(normalizeReminderSlots([19, 7, 7, 13]), [7, 13, 19]);
      expect(normalizeReminderSlots([-1, 25, 9]), [9]);
      expect(normalizeReminderSlots([1, 2, 3, 4, 5]), [1, 2, 3]);
      // Toàn giá trị rác → về mặc định, KHÔNG trả rỗng (bật nhắc mà im lặng).
      expect(normalizeReminderSlots([99, 'x']), [8, 14, 19]);
      // Ngược lại: API toàn cục cũ giữ hành vi "rỗng = không đặt buổi nào".
      expect(normalizeReminderSlots([], fallbackToDefault: false), isEmpty);
      expect(normalizeReminderSlots(null, fallbackToDefault: false), isEmpty);
    });

    test('khóa Hive theo danh mục', () {
      expect(reminderSlotsKey('insects'), 'reminder_slots_insects');
      expect(reminderSlotsKey('insects'),
          isNot(reminderSlotsKey('mammals')));
    });

    test('ID notification ổn định theo (categoryId, slotIndex)', () {
      final a = reminderNotificationId('insects', 0);
      expect(reminderNotificationId('insects', 0), a); // cùng input → cùng ID
      expect(reminderNotificationId('insects', 1), isNot(a));
      expect(reminderNotificationId('mammals', 0), isNot(a));
      // Miền riêng 1_000_000..1_999_999 — không đụng ID toàn cục cũ.
      for (final id in ['insects', 'mammals', 'instruments']) {
        for (var i = 0; i < 3; i++) {
          final v = reminderNotificationId(id, i);
          expect(v, greaterThanOrEqualTo(1000000));
          expect(v, lessThan(2000000));
        }
      }
    });

    test('nội dung thông báo nêu đúng buổi + danh mục', () {
      expect(reminderTitle('Côn trùng'), contains('Côn trùng'));
      expect(
          reminderBody(
              categoryLabel: 'Côn trùng', slotIndex: 1, totalSlots: 3),
          allOf(contains('Buổi 2/3'), contains('Côn trùng')));
      expect(reminderPartOfDay(8), 'sáng');
      expect(reminderPartOfDay(14), 'chiều');
      expect(reminderPartOfDay(19), 'tối');
    });
  });

  group('ProfileRepository — slot giờ per-category (Hive tạm)', () {
    late Directory dir;

    setUpAll(() async {
      dir = await Directory.systemTemp.createTemp('microview_rmnd_test');
      Hive.init(dir.path);
      Hive.registerAdapter(ChildProfileAdapter());
      await Hive.openBox<ChildProfile>(HiveSetup.profilesBox);
      await Hive.openBox(HiveSetup.settingsBox);
    });

    setUp(() async {
      await Hive.box<ChildProfile>(HiveSetup.profilesBox).clear();
      await Hive.box(HiveSetup.settingsBox).clear();
    });

    tearDownAll(() async {
      try {
        await Hive.close();
        await Hive.deleteFromDisk();
      } catch (_) {
        // bỏ qua lỗi dọn dẹp môi trường test
      }
    });

    Future<ProfileRepository> repoWithProfile(
        List<String> activeCategoryIds) async {
      final repo = ProfileRepository();
      final profile = ChildProfile(
        id: 'child_1',
        name: 'Bé Test',
        birthDate: DateTime(2022, 1, 1),
        activeCategoryIds: activeCategoryIds,
        createdAt: DateTime.now(),
      );
      await repo.create(profile);
      await repo.setActive(profile.id);
      return repo;
    }

    test('danh mục chưa chỉnh → mặc định 8/14/19, độc lập từng danh mục',
        () async {
      final repo = await repoWithProfile(['insects', 'mammals']);
      expect(repo.getReminderSlotsForCategory('insects'), [8, 14, 19]);
      expect(repo.getReminderSlotsForCategory('mammals'), [8, 14, 19]);
    });

    test('đặt giờ danh mục này KHÔNG ảnh hưởng danh mục khác', () async {
      final repo = await repoWithProfile(['insects', 'mammals']);
      await repo.setReminderSlotsForCategory('insects', [6, 11, 20]);

      expect(repo.getReminderSlotsForCategory('insects'), [6, 11, 20]);
      expect(repo.getReminderSlotsForCategory('mammals'), [8, 14, 19]);
      // Slot toàn cục cũ không bị ghi đè (tương thích ngược).
      expect(repo.getReminderSlots(), [8, 14, 19]);
    });

    test('chuẩn hóa khi ghi: sắp xếp, bỏ trùng, tối đa 3 slot', () async {
      final repo = await repoWithProfile(['insects']);
      await repo.setReminderSlotsForCategory('insects', [19, 8, 8, 14, 21]);
      expect(repo.getReminderSlotsForCategory('insects'), [8, 14, 19]);
    });

    test('kế thừa slot toàn cục cũ nếu user đã tùy chỉnh bản trước', () async {
      final repo = await repoWithProfile(['insects']);
      await repo.setReminderSlots([7, 12, 18]);
      expect(repo.getReminderSlotsForCategory('insects'), [7, 12, 18]);
    });

    test('getReminderSlotsByCategory: đúng danh mục active + giờ riêng',
        () async {
      final repo = await repoWithProfile(['insects', 'instruments']);
      await repo.setReminderSlotsForCategory('instruments', [9, 15, 21]);

      final map = repo.getReminderSlotsByCategory();
      expect(map.keys.toList(), ['insects', 'instruments']);
      expect(map['insects'], [8, 14, 19]);
      expect(map['instruments'], [9, 15, 21]);
    });

    test('chưa có hồ sơ active → map rỗng (không nổ)', () async {
      final repo = ProfileRepository();
      expect(repo.getReminderSlotsByCategory(), isEmpty);
    });

    test('setReminderSlotsByCategory ghi nhiều danh mục một lượt', () async {
      final repo = await repoWithProfile(['insects', 'mammals']);
      await repo.setReminderSlotsByCategory({
        'insects': [6, 12, 18],
        'mammals': [7, 13, 20],
      });
      final map = repo.getReminderSlotsByCategory();
      expect(map['insects'], [6, 12, 18]);
      expect(map['mammals'], [7, 13, 20]);
    });
  });
}
