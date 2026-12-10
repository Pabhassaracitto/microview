import 'dart:async';

import 'package:microview/domain/tier2_service.dart';

/// Tải ngầm (prefetch) ảnh TIER 2 sau session để lần xem sau có sẵn trong cache.
///
/// Quyết thiết kế (kanban, quyết định kiến trúc asset 2026-12-09):
/// "tải ngầm sau session + cache" — chỉ áp cho ảnh TIER 2 (path bắt đầu
/// `assets/tier2/`, không bundle). TIER 1 nằm sẵn trong app, không cần prefetch.
///
/// Không sửa/không thay thế [Tier2Service] — chỉ gọi lại `resolve()` để tái
/// dùng cơ chế tải + cache hiện có (bao gồm gộp in-flight, cache hit).
class Tier2PrefetchService {
  /// Số ảnh TIER 2 tối đa mỗi lượt prefetch (tránh ngốn băng thông / pin).
  static const int maxPerBatch = 6;

  /// Thời gian chờ tối đa cho mỗi ảnh (~10 giây) trước khi bỏ qua.
  static const Duration perImageTimeout = Duration(seconds: 10);

  final Tier2Service _service;

  Tier2PrefetchService({Tier2Service? service})
      : _service = service ?? defaultTier2Service;

  /// Prefetch tối đa [maxPerBatch] ảnh TIER 2 trong [imagePaths].
  ///
  /// - Chỉ xử lý path TIER 2 (`Tier2Service.isTier2Path`); path khác bị bỏ qua.
  /// - Mỗi ảnh chờ tối đa [perImageTimeout] (~10s).
  /// - Offline/lỗi/timeout ⇒ nuốt im lặng, KHÔNG ném, KHÔNG crash.
  /// - Đã có trong cache ⇒ `Tier2Service.resolve()` trả về ngay, không tải lại.
  ///
  /// Trả về số ảnh đã resolve xong (kể cả cache-hit / null kết quả); dùng cho
  /// quan sát/test, không ảnh hưởng hành vi.
  Future<int> prefetch(
    List<String> imagePaths, {
    Duration? perImageTimeout,
  }) async {
    final timeout = perImageTimeout ?? Tier2PrefetchService.perImageTimeout;
    // Lọc chỉ TIER 2, giữ thứ tự, bỏ trùng, giới hạn 6 ảnh/lượt.
    final targets = <String>[];
    final seen = <String>{};
    for (final path in imagePaths) {
      if (!Tier2Service.isTier2Path(path)) continue;
      if (!seen.add(path)) continue;
      targets.add(path);
      if (targets.length >= maxPerBatch) break;
    }

    if (targets.isEmpty) return 0;

    // Tải từng ảnh (song song) nhưng cô lập lỗi: 1 ảnh lỗi không chặn ảnh khác.
    var completed = 0;
    await Future.wait<void>(
      targets.map((path) async {
        try {
          await _service.resolve(path).timeout(
                timeout,
                onTimeout: () => null,
              );
          completed++;
        } catch (_) {
          // Offline / lỗi bất ngờ ⇒ nuốt im lặng, không crash.
        }
      }),
      eagerError: false,
    );

    return completed;
  }
}
