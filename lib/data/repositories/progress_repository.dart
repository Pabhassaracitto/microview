import 'package:hive_flutter/hive_flutter.dart';
import 'package:microview/core/database/hive_setup.dart';
import 'package:microview/data/models/bit.dart';
import 'package:microview/data/models/child_bit_progress.dart';
import 'package:microview/domain/bit_lifecycle_service.dart';

class ProgressRepository {
  late Box<ChildBitProgress> _box;
  final BitLifecycleService _lifecycleService = BitLifecycleService();

  /// AC-14: các bit vừa TỰ ĐỘNG nghỉ hưu, chờ UI hiển thị prompt.
  /// In-memory (mỗi Provider instance một bản) — reset khi restart app, an toàn.
  final Map<String, List<String>> _pendingRetirement = {};

  ProgressRepository() {
    _box = Hive.box<ChildBitProgress>(HiveSetup.progressBox);
  }

  List<ChildBitProgress> getAllByChild(String childId) {
    return _box.values.where((p) => p.childId == childId).toList();
  }

  ChildBitProgress? getForBit(String childId, String bitId) {
    return _box.get('${childId}_$bitId');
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

      if (_lifecycleService.shouldRetire(progress.viewCount) &&
          progress.retiredAt == null) {
        progress.retiredAt = DateTime.now();
        // AC-14: đánh dấu để hiển thị prompt sau session.
        _pendingRetirement.putIfAbsent(childId, () => []).add(bitId);
      }
    }

    await _box.put(key, progress);
  }

  /// AC-14: lấy các bit vừa nghỉ hưu (cho prompt "Nghỉ hưu?") và xóa hàng đợi.
  List<ChildBitProgress> takePendingRetirements(String childId) {
    final ids = _pendingRetirement.remove(childId) ?? const <String>[];
    return ids
        .map((id) => _box.get('${childId}_$id'))
        .whereType<ChildBitProgress>()
        .toList();
  }

  /// PRD 4.2: bits đã nghỉ hưu và quá cooldown 30 ngày → re-introducible.
  List<ChildBitProgress> getReintroducible(String childId,
      {int cooldownDays = 30}) {
    final now = DateTime.now();
    return _box.values.where((p) =>
        p.childId == childId &&
        p.retiredAt != null &&
        now.difference(p.retiredAt!).inDays >= cooldownDays).toList();
  }

  /// Rollout Intelligence (PRD 3.3, AC-06): khi re-introduce → unlock
  /// Level kế tiếp. Trả về level hiện tại sau khi unlock.
  Future<int> unlockNextIntelligenceLevel(String childId, String bitId,
      {int maxLevel = 10}) async {
    final key = '${childId}_$bitId';
    final progress = _box.get(key);
    if (progress == null) return 0;
    if (progress.currentIntelligenceProgramLevel >= maxLevel) {
      return progress.currentIntelligenceProgramLevel;
    }
    progress.currentIntelligenceProgramLevel += 1;
    await _box.put(key, progress);
    return progress.currentIntelligenceProgramLevel;
  }

  /// Đặt level do phụ huynh chọn, không thay đổi lịch sử học hiện có.
  Future<void> setIntelligenceLevel(String childId, String bitId, int level) async {
    RangeError.checkValueInInterval(level, 1, 10, 'level');
    final key = '${childId}_$bitId';
    final progress = _box.get(key) ?? ChildBitProgress(
      childId: childId,
      bitId: bitId,
      lastViewedAt: DateTime.now(),
    );
    progress.currentIntelligenceProgramLevel = level;
    await _box.put(key, progress);
  }

  /// AC-14 nhánh "Thêm 10 lần nữa": hủy nghỉ hưu, đưa về learning
  /// (viewCount giảm về 20 → học thêm ~10 lượt rồi tự nghỉ hưu lại).
  Future<void> extendRetirement(String childId, String bitId) async {
    final key = '${childId}_$bitId';
    final progress = _box.get(key);
    if (progress == null) return;
    progress.retiredAt = null;
    if (progress.viewCount > 20) progress.viewCount = 20;
    // TEST-004 BUG #2: dọn hàng đợi pending — bit vừa được gỡ nghỉ hưu không
    // được còn nằm trong prompt "Nghỉ hưu?" (tránh đẩy trùng bitId khi học
    // thêm và nghỉ hưu lần nữa).
    _pendingRetirement[childId]?.remove(bitId);
    await _box.put(key, progress);
  }

  List<ChildBitProgress> getNeedingRetirement(String childId) {
    return _box.values
        .where((p) =>
            p.childId == childId &&
            p.retiredAt == null &&
            _lifecycleService.shouldRetire(p.viewCount))
        .toList();
  }

  LifecycleSummary getSummary(List<ChildBitProgress> list) {
    int newB = 0, learning = 0, retiring = 0, archived = 0;

    for (var p in list) {
      final phase = _lifecycleService.getPhase(p.viewCount, p.retiredAt);
      switch (phase) {
        case BitPhase.newBit:
          newB++;
          break;
        case BitPhase.learning:
          learning++;
          break;
        case BitPhase.retiring:
          retiring++;
          break;
        case BitPhase.archived:
          archived++;
          break;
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
