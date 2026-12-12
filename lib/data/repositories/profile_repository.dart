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

    final updated = ChildProfile(
      id: profile.id,
      name: profile.name,
      birthDate: profile.birthDate,
      avatarEmoji: profile.avatarEmoji,
      activeCategoryIds: profile.activeCategoryIds,
      createdAt: profile.createdAt,
      totalBitsLearned: profile.totalBitsLearned,
      currentStreakDays: newStreak,
      lastSessionAt: now,
      sessionSpeedMs: profile.sessionSpeedMs,
      cardsPerSession: profile.cardsPerSession,
    );

    await update(updated);
  }

  Stream<BoxEvent> watch() {
    return _box.watch();
  }
}
