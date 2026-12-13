import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:microview/data/models/bit.dart';
import 'package:microview/domain/low_battery_service.dart';
import 'package:microview/domain/session_engine.dart';
import 'package:microview/domain/tier2_prefetch_service.dart';
import 'widgets/bit_card_widget.dart';
import 'widgets/celebration_overlay.dart';

/// Màn hình session Hands-Free (PRD 4.3): auto-play toàn bộ, điều khiển
/// DUY NHẤT là ⏸ Tạm dừng. Không Skip, không Replay, không điểm số (AC-15).
///
/// Trước khi bấm giờ: PRELOAD toàn bộ ảnh của session (quan trọng trên web —
/// ảnh tải qua mạng, nếu auto-play 800ms/thẻ ngay thì ảnh chưa kịp hiện).
class SessionScreen extends ConsumerStatefulWidget {
  const SessionScreen({super.key});

  @override
  ConsumerState<SessionScreen> createState() => _SessionScreenState();
}

class _SessionScreenState extends ConsumerState<SessionScreen>
    with WidgetsBindingObserver {
  int _preloadDone = 0;
  bool _preloadStarted = false;

  /// AC-47: chống spam toast pin yếu — 1 lần/phiên học. Vòng đời instance này
  /// bằng vòng đời màn session nên sang phiên mới là nhắc lại được.
  final LowBatteryNotice _lowBattery = LowBatteryNotice();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Post-frame: cần context đã mount cho precacheImage + SnackBar.
    WidgetsBinding.instance.addPostFrameCallback((_) => _preloadImages());
    // AC-47: vào session mà pin < 10% ⇒ toast nhắc sạc (không chặn session).
    WidgetsBinding.instance
        .addPostFrameCallback((_) => _maybeShowLowBatteryToast());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // P1-10: thoát session giữa chừng → dừng timer + audio (AC-43/46).
    ref.read(sessionEngineProvider.notifier).cancel();
    super.dispose();
  }

  /// AC-46: bị ngắt (cuộc gọi, app ẩn xuống) → TỰ ĐỘNG tạm dừng;
  /// quay lại → tự tiếp tục. Hands-free vẫn chỉ có nút pause (PRD 4.3).
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    final session = ref.read(sessionEngineProvider);
    final engine = ref.read(sessionEngineProvider.notifier);
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.inactive) {
      if (session.state == SessionState.running) {
        engine.pause();
      }
    } else if (state == AppLifecycleState.resumed) {
      if (session.state == SessionState.paused) {
        engine.resume();
      }
    }
  }

  Future<void> _preloadImages() async {
    if (_preloadStarted) return;
    _preloadStarted = true;

    final engine = ref.read(sessionEngineProvider.notifier);
    final bits = engine.sessionBits;
    final current = ref.read(sessionEngineProvider).state;
    if (bits.isEmpty || current != SessionState.preparing) {
      return;
    }

    Future<void> preloadOne(Bit bit) async {
      try {
        final ImageProvider provider;
        if (bit.imagePath.startsWith('http')) {
          provider = NetworkImage(bit.imagePath);
        } else {
          provider = AssetImage(bit.imagePath);
        }
        await precacheImage(provider, context)
            .timeout(const Duration(seconds: 8));
      } catch (_) {
        // AC-42: ảnh lỗi/treo → vẫn chạy session với placeholder.
      }
      if (mounted) setState(() => _preloadDone++);
    }

    await Future.wait(bits.map(preloadOne));

    if (mounted) {
      ref.read(sessionEngineProvider.notifier).startPlayback();
    }
  }

  /// AC-47 (PRD v4 — bảng lỗi "Low battery <10%"): khi BẮT ĐẦU session, đọc pin;
  /// nếu `< 10%` hiện toast 3s "Pin yếu - nên sạc trước khi học".
  ///
  /// Fire-and-forget, KHÔNG chặn session: lỗi/không đọc được pin (web, desktop,
  /// plugin thiếu) ⇒ im lặng. `LowBatteryNotice` bảo đảm 1 lần/phiên học.
  Future<void> _maybeShowLowBatteryToast() async {
    bool show;
    try {
      show = await _lowBattery
          .shouldNotify(ref.read(batteryLevelSourceProvider));
    } catch (_) {
      return; // đọc pin lỗi không bao giờ được làm hỏng phiên học
    }
    if (!mounted || !show) return;

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(kLowBatteryMessage),
        duration: kLowBatteryToastDuration,
        behavior: SnackBarBehavior.floating,
        backgroundColor: Color(0xFFEF6C00),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionEngineProvider);

    // PACK-25 — CẦN GATEWAY: prefetch TIER 2 ngầm sau session (nuốt lỗi im
    // lặng, không đụng UI — service tự lọc path TIER 2 + cache hit bỏ qua).
    ref.listen<SessionProgress>(sessionEngineProvider, (prev, next) {
      if (next.state == SessionState.completed) {
        unawaited(Tier2PrefetchService().prefetch(
          ref
              .read(sessionEngineProvider.notifier)
              .sessionBits
              .map((b) => b.imagePath)
              .toList(),
        ));
      }
    });

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            if (session.state == SessionState.preparing ||
                session.state == SessionState.running ||
                session.state == SessionState.paused)
              BitCardWidget(bit: session.currentBit!),

            if (session.state == SessionState.preparing)
              // Overlay tiến trình tải ảnh — session chỉ bắt đầu khi sẵn sàng.
              Container(
                color: Colors.white.withOpacity(0.9),
                alignment: Alignment.center,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(color: Color(0xFF4CAF50)),
                    const SizedBox(height: 16),
                    Text(
                      'Đang chuẩn bị thẻ ${_preloadDone}/${session.totalCards}…',
                      style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xFF757575),
                          fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ),

            if (session.state == SessionState.completed)
              CelebrationOverlay(onDone: () => Navigator.pop(context)),

            if (session.state == SessionState.idle)
              const Center(
                child: Text(
                  'Session chưa được bắt đầu\nHãy quay lại màn hình chính',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: Colors.grey),
                ),
              ),

            Positioned(
              top: 10,
              right: 10,
              child: IconButton(
                icon: const Icon(Icons.close),
                onPressed: () => Navigator.pop(context),
              ),
            ),

            // Điều khiển DUY NHẤT theo PRD 4.3: ⏸ / ▶
            if (session.state == SessionState.running ||
                session.state == SessionState.paused)
              Positioned(
                bottom: 24,
                right: 24,
                child: FloatingActionButton(
                  backgroundColor: const Color(0xFF4CAF50),
                  foregroundColor: Colors.white,
                  onPressed: () {
                    final engine = ref.read(sessionEngineProvider.notifier);
                    if (session.state == SessionState.running) {
                      engine.pause();
                    } else {
                      engine.resume();
                    }
                  },
                  child: Icon(
                    session.state == SessionState.running
                        ? Icons.pause
                        : Icons.play_arrow,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}
