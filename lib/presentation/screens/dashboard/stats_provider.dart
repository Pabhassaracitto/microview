import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:microview/core/constants/realm_data.dart';
import 'package:microview/core/database/hive_setup.dart';
import 'package:microview/data/models/bit.dart';
import 'package:microview/data/models/child_bit_progress.dart';
import 'package:microview/domain/bit_lifecycle_service.dart';

/// Thống kê của một lĩnh vực (realm), gom từ `bitsBox` + `progressBox`.
class RealmStats {
  final String realmId;
  final String label;
  final String emoji;
  final int bitCount;

  /// Tổng lượt xem của các Bit thuộc lĩnh vực này (có bản ghi tiến độ).
  final int totalViews;

  /// Số Bit trong lĩnh vực đã có bản ghi tiến độ.
  final int trackedBits;

  const RealmStats({
    required this.realmId,
    required this.label,
    required this.emoji,
    required this.bitCount,
    required this.totalViews,
    required this.trackedBits,
  });
}

/// Ảnh chụp thống kê học tập — KHÔNG chứa số hardcode, luôn được tính lại
/// từ dữ liệu Hive thật (`progressBox`, `bitsBox`, `settingsBox`).
class StatsSnapshot {
  /// Tổng lượt xem của hồ sơ đang active (cộng `viewCount` từng bản ghi).
  final int totalViews;

  /// Số Bit đã có bản ghi tiến độ (đang theo dõi vòng đời).
  final int trackedBits;

  /// Số Bit có trong thư viện (`bitsBox`) — kể cả Bit chưa từng học.
  final int catalogBits;

  /// Số Bit theo từng phase: 🌱 0-10 / 📖 11-25 / 🎓 26-30 / ✅ 31+ hoặc
  /// đã nghỉ hưu (`retiredAt != null`) — dùng chung [BitLifecycleService].
  final Map<BitPhase, int> phaseCounts;

  final List<RealmStats> byRealm;

  const StatsSnapshot({
    this.totalViews = 0,
    this.trackedBits = 0,
    this.catalogBits = 0,
    this.phaseCounts = const {},
    this.byRealm = const [],
  });

  static const empty = StatsSnapshot(
    phaseCounts: <BitPhase, int>{
      BitPhase.newBit: 0,
      BitPhase.learning: 0,
      BitPhase.retiring: 0,
      BitPhase.archived: 0,
    },
  );

  int countFor(BitPhase phase) => phaseCounts[phase] ?? 0;

  bool get hasAnyData => totalViews > 0 || trackedBits > 0 || catalogBits > 0;
}

/// Bộ gom số liệu THUẦN (không đụng Hive) — dễ test với dữ liệu giả.
///
/// Tách riêng khỏi Riverpod/Hive để `StatsPanel` chỉ việc hiển thị, còn
/// ngưỡng phase luôn lấy từ [BitLifecycleService] (một nguồn sự thật).
class StatsAggregator {
  final BitLifecycleService _lifecycle;

  StatsAggregator({BitLifecycleService? lifecycle})
      : _lifecycle = lifecycle ?? BitLifecycleService();

  /// [childId] = `null` ⇒ gom mọi bản ghi (không lọc theo trẻ). Truyền id
  /// hồ sơ active để thống kê đúng một bé (MVP single-child).
  StatsSnapshot aggregate({
    String? childId,
    Iterable<ChildBitProgress> progress = const <ChildBitProgress>[],
    Iterable<Bit> bits = const <Bit>[],
  }) {
    // bitsBox có thể chứa id trùng (seed chạy lại) → gom theo id trước.
    final bitsById = <String, Bit>{for (final bit in bits) bit.id: bit};
    final catalog = bitsById.values.toList();

    final phaseCounts = <BitPhase, int>{
      for (final phase in BitPhase.values) phase: 0,
    };
    final realms = <String, _RealmAccumulator>{};
    for (final bit in catalog) {
      realms.putIfAbsent(bit.realmId, _RealmAccumulator.new).bitCount++;
    }

    var totalViews = 0;
    var trackedBits = 0;
    for (final item in progress) {
      if (childId != null && item.childId != childId) continue;
      trackedBits++;
      totalViews += item.viewCount;

      final phase = _lifecycle.getPhase(item.viewCount, item.retiredAt);
      phaseCounts[phase] = (phaseCounts[phase] ?? 0) + 1;

      // Tiến độ của Bit đã bị xóa khỏi thư viện vẫn được tính, gom vào
      // nhóm "Chưa phân loại" thay vì bỏ rơi (không crash, không mất số).
      final realmId = bitsById[item.bitId]?.realmId ?? 'unknown';
      final accumulator = realms.putIfAbsent(realmId, _RealmAccumulator.new);
      accumulator.totalViews += item.viewCount;
      accumulator.trackedBits++;
    }

    final byRealm = <RealmStats>[];
    for (final entry in realms.entries) {
      final info = _realmInfo(entry.key);
      byRealm.add(RealmStats(
        realmId: entry.key,
        label: info?.nameVi ?? 'Chưa phân loại',
        emoji: info?.emoji ?? '📚',
        bitCount: entry.value.bitCount,
        totalViews: entry.value.totalViews,
        trackedBits: entry.value.trackedBits,
      ));
    }
    // Lĩnh vực học nhiều nhất lên đầu, cùng lượt xem thì theo tên.
    byRealm.sort((a, b) {
      final byViews = b.totalViews.compareTo(a.totalViews);
      return byViews != 0 ? byViews : a.label.compareTo(b.label);
    });

    return StatsSnapshot(
      totalViews: totalViews,
      trackedBits: trackedBits,
      catalogBits: catalog.length,
      phaseCounts: Map<BitPhase, int>.unmodifiable(phaseCounts),
      byRealm: List<RealmStats>.unmodifiable(byRealm),
    );
  }
}

class _RealmAccumulator {
  int bitCount = 0;
  int totalViews = 0;
  int trackedBits = 0;
}

RealmInfo? _realmInfo(String realmId) {
  for (final realm in kAllRealms) {
    if (realm.id.name == realmId) return realm;
  }
  return null;
}

/// Đọc box an toàn: Hive có thể chưa `init` (test, khởi động nguội) —
/// trả `null` thay vì ném `HiveError: Box not found`.
Box<ChildBitProgress>? get _progressBox => Hive.isBoxOpen(HiveSetup.progressBox)
    ? Hive.box<ChildBitProgress>(HiveSetup.progressBox)
    : null;

Box<Bit>? get _bitsBox => Hive.isBoxOpen(HiveSetup.bitsBox)
    ? Hive.box<Bit>(HiveSetup.bitsBox)
    : null;

Box<dynamic>? get _settingsBox => Hive.isBoxOpen(HiveSetup.settingsBox)
    ? Hive.box(HiveSetup.settingsBox)
    : null;

/// Cầu nối giữa dữ liệu Hive thật và Riverpod. [snapshot] đọc một lần;
/// [watch] phát lại mỗi khi progress / bits / settings đổi (dashboard
/// real-time, không cần bấm refresh sau mỗi session).
class StatsStore {
  StatsStore({StatsAggregator? aggregator})
      : aggregator = aggregator ?? StatsAggregator();

  final StatsAggregator aggregator;

  StatsSnapshot snapshot() {
    final activeId = _settingsBox?.get('active_profile_id');
    return aggregator.aggregate(
      childId: activeId is String ? activeId : null,
      progress: _progressBox?.values ?? const <ChildBitProgress>[],
      bits: _bitsBox?.values ?? const <Bit>[],
    );
  }

  Stream<StatsSnapshot> watch() async* {
    yield snapshot();
    // Gộp 3 nguồn sự kiện Hive bằng Stream.multi (không cần package:async,
    // không thêm dependency vào pubspec — pubspec là file nam châm cổng).
    await for (final _ in _boxChanges()) {
      yield snapshot();
    }
  }
}

Stream<BoxEvent> _boxChanges() {
  return Stream<BoxEvent>.multi((controller) {
    final subscriptions = <StreamSubscription<BoxEvent>>[];
    for (final box in <Box<dynamic>?>[_progressBox, _bitsBox, _settingsBox]) {
      final changes = box?.watch();
      if (changes != null) {
        subscriptions.add(changes.listen(controller.add));
      }
    }
    controller.onCancel = () async {
      for (final subscription in subscriptions) {
        await subscription.cancel();
      }
    };
  });
}

final statsAggregatorProvider = Provider<StatsAggregator>((ref) {
  return StatsAggregator();
});

/// Nguồn số liệu cho `StatsPanel`. Cổng chỉ cần chèn panel vào Home —
/// provider tự đọc Hive, KHÔNG sửa `home_provider.dart`.
final statsProvider = StreamProvider<StatsSnapshot>((ref) {
  final store = StatsStore(aggregator: ref.watch(statsAggregatorProvider));
  return store.watch();
});
