import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:microview/data/models/bit.dart';
import 'package:microview/domain/session_engine.dart';
import 'package:microview/domain/tier2_prefetch_service.dart';
import 'widgets/bit_card_widget.dart';
import 'widgets/celebration_overlay.dart';
import 'widgets/session_resume_overlay.dart';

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
  late final SessionEngine _engine;
  int _preloadDone = 0;
  bool _preloadStarted = false;
  bool _preloadFinished = false;
  bool _isForeground = true;
  bool _showResumePrompt = false;

  @override
  void initState() {
    super.initState();
    _engine = ref.read(sessionEngineProvider.notifier);
    final lifecycle = WidgetsBinding.instance.lifecycleState;
    if (lifecycle != null && lifecycle != AppLifecycleState.resumed) {
      _isForeground = false;
    }
    WidgetsBinding.instance.addObserver(this);
    // Post-frame: cần context đã mount cho precacheImage.
    WidgetsBinding.instance.addPostFrameCallback((_) => _preloadImages());
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    // P1-10 / AC-46: dừng timer + audio ngay khi unmount (không gọi ref.read
    // hay mutate provider state đồng bộ trong dispose).
    _engine.stopMediaAndTimer();
    super.dispose();
  }

  /// AC-46: bị ngắt (cuộc gọi, app khác giành foreground) → TỰ ĐỘNG tạm dừng
  /// (dừng timer + audio + animation, không tính lượt xem dở dang);
  /// quay lại app → hiện overlay 'Tiếp tục học?' [Tiếp tục / Kết thúc phiên]
  /// và tiếp tục từ Bit tiếp theo.
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (!mounted) return;
    final session = ref.read(sessionEngineProvider);
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.hidden ||
        state == AppLifecycleState.inactive ||
        state == AppLifecycleState.detached) {
      _isForeground = false;
      if (session.state == SessionState.running) {
        _engine.pause(interrupted: true);
        if (_showResumePrompt) {
          setState(() => _showResumePrompt = false);
        }
      }
    } else if (state == AppLifecycleState.resumed) {
      _isForeground = true;
      if (session.state == SessionState.preparing && _preloadFinished) {
        _engine.startPlayback();
      } else if (session.state == SessionState.paused && session.interrupted) {
        if (!_showResumePrompt) {
          setState(() => _showResumePrompt = true);
        }
      }
    }
  }

  Future<void> _preloadImages() async {
    if (_preloadStarted) return;
    _preloadStarted = true;

    final bits = _engine.sessionBits;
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
    _preloadFinished = true;

    if (mounted && _isForeground) {
      _engine.startPlayback();
    }
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(sessionEngineProvider);

    // PACK-25 — CẦN GATEWAY: prefetch TIER 2 ngầm sau session (nuốt lỗi im
    // lặng, không đụng UI — service tự lọc path TIER 2 + cache hit bỏ qua).
    ref.listen<SessionProgress>(sessionEngineProvider, (prev, next) {
      if (prev?.state != SessionState.completed &&
          next.state == SessionState.completed) {
        unawaited(Tier2PrefetchService().prefetch(
          _engine.sessionBits.map((b) => b.imagePath).toList(),
        ));
      }
    });

    final showCard = (session.state == SessionState.preparing ||
            session.state == SessionState.running ||
            session.state == SessionState.paused) &&
        session.currentBit != null;
    final showResumeOverlay = _showResumePrompt &&
        session.state == SessionState.paused &&
        session.interrupted;
    final showPauseFab = !showResumeOverlay &&
        (session.state == SessionState.running ||
            session.state == SessionState.paused);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            if (showCard)
              TickerMode(
                enabled: session.state != SessionState.paused,
                child: BitCardWidget(bit: session.currentBit!),
              ),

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
                onPressed: () {
                  _engine.cancel();
                  Navigator.pop(context);
                },
              ),
            ),

            // Điều khiển DUY NHẤT theo PRD 4.3: ⏸ / ▶
            if (showPauseFab)
              Positioned(
                bottom: 24,
                right: 24,
                child: FloatingActionButton(
                  backgroundColor: const Color(0xFF4CAF50),
                  foregroundColor: Colors.white,
                  onPressed: () {
                    if (session.state == SessionState.running) {
                      _engine.pause();
                    } else {
                      _engine.resume();
                    }
                  },
                  child: Icon(
                    session.state == SessionState.running
                        ? Icons.pause
                        : Icons.play_arrow,
                  ),
                ),
              ),

            if (showResumeOverlay)
              SessionResumeOverlay(
                onResume: () {
                  setState(() => _showResumePrompt = false);
                  unawaited(_engine.resumeFromNextBit());
                },
                onEndSession: () {
                  setState(() => _showResumePrompt = false);
                  _engine.cancel();
                  if (Navigator.canPop(context)) {
                    Navigator.pop(context);
                  }
                },
              ),
          ],
        ),
      ),
    );
  }
}
