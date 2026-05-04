import 'package:hive_flutter/hive_flutter.dart';
import 'package:microview/core/database/hive_setup.dart';
import 'package:microview/data/models/bit.dart';

class ProgressRepository {
  late Box _box;

  ProgressRepository() {
    _box = Hive.box(HiveSetup.progressBox);
  }

  Future<void> recordView(String childId, String bitId) async {
    final key = '${childId}_$bitId';
    final current = _box.get(key, defaultValue: 0) as int;
    await _box.put(key, current + 1);
  }

  int getViewCount(String childId, String bitId) {
    return _box.get('${childId}_$bitId', defaultValue: 0) as int;
  }

  Map<BitPhase, int> getPhaseStats(String childId) {
    // Basic implementation for stats
    return {};
  }
}
