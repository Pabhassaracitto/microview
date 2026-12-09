import 'package:microview/core/constants/doman_constants.dart';
import 'package:microview/data/models/bit.dart';

class LifecycleSummary {
  final int newCount;
  final int learningCount;
  final int retiringCount;
  final int archivedCount;

  int get total => newCount + learningCount + retiringCount + archivedCount;

  bool get needsNewContent => total > 0 && (retiringCount / total > 0.70);

  const LifecycleSummary({
    required this.newCount,
    required this.learningCount,
    required this.retiringCount,
    required this.archivedCount,
  });
}

class BitLifecycleService {
  bool shouldRetire(int viewCount, {bool fastMode = false}) {
    final threshold = fastMode 
      ? DomanConstants.fastLearnerViewsToRetire 
      : DomanConstants.defaultViewsToRetire;
    return viewCount >= threshold;
  }

  BitPhase getPhase(int viewCount, DateTime? retiredAt) {
    // 31+ views ✅ archived — khớp enum doc (bit.dart: `archived, // 31+ ✅`).
    // Luồng thật recordView tự set retiredAt ở mốc 30 nên nhánh `viewCount > 30
    // && retiredAt == null` hi hữu xảy ra (Hive bị sửa tay) — vẫn tính archived.
    // Fix theo phát hiện BUG #1 của TEST-004-ENGINE (agent-logs/test004.md).
    if (retiredAt != null || viewCount > 30) return BitPhase.archived;
    if (viewCount <= 10) return BitPhase.newBit;
    if (viewCount <= 25) return BitPhase.learning;
    return BitPhase.retiring;
  }
}
