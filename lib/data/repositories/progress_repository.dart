import 'package:hive_flutter/hive_flutter.dart';
import 'package:microview/core/database/hive_setup.dart';
import 'package:microview/data/models/bit.dart';
import 'package:microview/data/models/child_bit_progress.dart';
import 'package:microview/domain/bit_lifecycle_service.dart';

class ProgressRepository {
  late Box<ChildBitProgress> _box;
  final BitLifecycleService _lifecycleService = BitLifecycleService();

  ProgressRepository() {
    _box = Hive.box<ChildBitProgress>(HiveSetup.progressBox);
  }

  List<ChildBitProgress> getAllByChild(String childId) {
    return _box.values.where((p) => p.childId == childId).toList();
  }

  Future<void> recordView(String childId, String bitId) async {
    final key = '${childId}_$bitId';
    var progress = _box.get(key);

    if (progress == null) {
      progress = ChildBitProgress(
        childId: childId,
        bitId: bitId,
        viewCount: 1,
        lastViewedAt: DateTime.now(),
      );
    } else {
      progress.viewCount++;
      progress.lastViewedAt = DateTime.now();
      
      if (_lifecycleService.shouldRetire(progress.viewCount) && progress.retiredAt == null) {
        progress.retiredAt = DateTime.now();
      }
    }
    
    await _box.put(key, progress);
  }

  List<ChildBitProgress> getNeedingRetirement(String childId) {
    return _box.values.where((p) => 
      p.childId == childId && 
      p.retiredAt == null && 
      _lifecycleService.shouldRetire(p.viewCount)
    ).toList();
  }

  LifecycleSummary getSummary(List<ChildBitProgress> list) {
    int newB = 0, learning = 0, retiring = 0, archived = 0;
    
    for (var p in list) {
      final phase = _lifecycleService.getPhase(p.viewCount, p.retiredAt);
      switch (phase) {
        case BitPhase.newBit: newB++; break;
        case BitPhase.learning: learning++; break;
        case BitPhase.retiring: retiring++; break;
        case BitPhase.archived: archived++; break;
      }
    }
    
    return LifecycleSummary(
      newCount: newB,
      learningCount: learning,
      retiringCount: retiring,
      archivedCount: archived,
    );
  }
}
