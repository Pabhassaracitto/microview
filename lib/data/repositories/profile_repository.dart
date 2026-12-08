import 'package:hive_flutter/hive_flutter.dart';
import 'package:microview/data/models/child_profile.dart';
import 'package:microview/core/database/hive_setup.dart';

class ProfileRepository {
  late Box<ChildProfile> _box;

  ProfileRepository() {
    _box = Hive.box<ChildProfile>(HiveSetup.profilesBox);
  }

  List<ChildProfile> getAll() {
    return _box.values.toList();
  }

  ChildProfile? getById(String id) {
    return _box.get(id);
  }

  ChildProfile? getActive() {
    final settingsBox = Hive.box(HiveSetup.settingsBox);
    final activeId = settingsBox.get('active_profile_id') as String?;
    if (activeId == null) return null;
    return getById(activeId);
  }

  Future<void> setActive(String profileId) async {
    final settingsBox = Hive.box(HiveSetup.settingsBox);
    await settingsBox.put('active_profile_id', profileId);
  }

  Future<void> create(ChildProfile profile) async {
    await _box.put(profile.id, profile);
    if (_box.length == 1) {
      await setActive(profile.id);
    }
  }

  Future<void> update(ChildProfile profile) async {
    await _box.put(profile.id, profile);
  }

  Future<void> delete(String id) async {
    await _box.delete(id);
    final active = getActive();
    if (active?.id == id && _box.isNotEmpty) {
      await setActive(_box.values.first.id);
    }
  }

  Future<void> updateStreak(String profileId) async {
    final profile = getById(profileId);
    if (profile == null) return;

    final now = DateTime.now();
    final lastSession = profile.lastSessionAt;
    int newStreak = profile.currentStreakDays;

    if (lastSession == null) {
      newStreak = 1;
    } else {
      final daysSinceLastSession = now.difference(lastSession).inDays;
      if (daysSinceLastSession == 0) {
        newStreak = profile.currentStreakDays;
      } else if (daysSinceLastSession == 1) {
        newStreak = profile.currentStreakDays + 1;
      } else {
        newStreak = 1;
      }
    }

    await update(_copyWith(profile,
        currentStreakDays: newStreak, lastSessionAt: now));
  }

  /// AC-11: đếm buổi học trong ngày (settings box, key theo ngày).
  String _sessionCountKey(String childId, DateTime day) {
    final mm = day.month.toString().padLeft(2, '0');
    final dd = day.day.toString().padLeft(2, '0');
    return 'sessions_${childId}_${day.year}-$mm-$dd';
  }

  int getSessionCountToday(String childId) {
    final settingsBox = Hive.box(HiveSetup.settingsBox);
    return settingsBox.get(_sessionCountKey(childId, DateTime.now()),
        defaultValue: 0) as int;
  }

  Future<void> incrementSessionCountToday(String childId) async {
    final settingsBox = Hive.box(HiveSetup.settingsBox);
    final key = _sessionCountKey(childId, DateTime.now());
    final current = settingsBox.get(key, defaultValue: 0) as int;
    await settingsBox.put(key, current + 1);
  }

  /// AC-35: "Bỏ qua hôm nay" — không penalty, streak giữ nguyên.
  bool isSkippedToday(String childId) {
    final settingsBox = Hive.box(HiveSetup.settingsBox);
    final value = settingsBox.get('skip_until_$childId');
    if (value is! DateTime) return false;
    final now = DateTime.now();
    final endOfDay = DateTime(value.year, value.month, value.day)
        .add(const Duration(days: 1));
    return now.isBefore(endOfDay);
  }

  Future<void> skipToday(String childId) async {
    await Hive.box(HiveSetup.settingsBox)
        .put('skip_until_$childId', DateTime.now());
  }

  /// Tăng tổng số Bits đã học (khi bit nghỉ hưu lần đầu — P1-2).
  Future<void> incrementTotalBitsLearned(String childId, int count) async {
    if (count <= 0) return;
    final profile = getById(childId);
    if (profile == null) return;
    await update(_copyWith(profile, totalBitsLearned: profile.totalBitsLearned + count));
  }

  // ===================== P1-9 · NHẮC LỊCH (PRD 6.5) =====================

  /// Slot giờ nhắc (mặc định 8:00 / 14:00 / 19:00 — PRD 6.5).
  List<int> getReminderSlots() {
    final raw = Hive.box(HiveSetup.settingsBox).get('reminder_slots');
    if (raw is List && raw.isNotEmpty) {
      final slots = raw.cast<int>().take(3).toList()..sort();
      return slots;
    }
    return const [8, 14, 19];
  }

  Future<void> setReminderSlots(List<int> slots) async {
    final fixed = slots.take(3).toList()..sort();
    await Hive.box(HiveSetup.settingsBox).put('reminder_slots', fixed);
  }

  bool getRemindersEnabled() {
    return Hive.box(HiveSetup.settingsBox)
            .get('reminders_enabled', defaultValue: true) as bool;
  }

  Future<void> setRemindersEnabled(bool value) async {
    await Hive.box(HiveSetup.settingsBox).put('reminders_enabled', value);
  }

  ChildProfile _copyWith(
    ChildProfile p, {
    int? totalBitsLearned,
    int? currentStreakDays,
    DateTime? lastSessionAt,
    List<String>? activeCategoryIds,
  }) {
    return ChildProfile(
      id: p.id,
      name: p.name,
      birthDate: p.birthDate,
      avatarEmoji: p.avatarEmoji,
      activeCategoryIds: activeCategoryIds ?? p.activeCategoryIds,
      createdAt: p.createdAt,
      totalBitsLearned: totalBitsLearned ?? p.totalBitsLearned,
      currentStreakDays: currentStreakDays ?? p.currentStreakDays,
      lastSessionAt: lastSessionAt ?? p.lastSessionAt,
      sessionSpeedMs: p.sessionSpeedMs,
      cardsPerSession: p.cardsPerSession,
    );
  }

  Stream<BoxEvent> watch() {
    return _box.watch();
  }
}
