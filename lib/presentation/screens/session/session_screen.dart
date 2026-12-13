import 'dart:async';

import 'package:flutter/foundation.dart' show debugPrint;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:microview/data/models/bit.dart';
import 'package:microview/domain/session_engine.dart';
import 'package:microview/domain/tier2_prefetch_service.dart';
import 'package:microview/domain/tier2_service.dart';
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

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    // Post-frame: cần context đã mount cho precacheImage.
    WidgetsBinding.instance.addPostFrameCallback((_) => _preloadImages());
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
        final path = bit.imagePath;
        // AC-42 (PACK-99): nạp TRƯỚC đúng nguồn từng loại. Trước đây TIER 2
        // và ảnh base64 của Custom Bit bị đẩy vào AssetImage ⇒ luôn "lỗi"
        // (chờ đủ timeout 8s/thẻ, không log gì) dù thẻ vẫn hiển thị được.
        if (path.isEmpty) {
          debugPrint('AC-42: Bit ${bit.id} không có imagePath ⇒ placeholder, '
              'session tiếp tục.');
        } else if (path.startsWith('data:image/')) {
          // Custom Bit: ảnh base64 nằm ngay trong dữ liệu — giải mã cục bộ,
          // không I/O ⇒ không cần precache (thẻ tự giải mã khi hiển thị).
        } else if (Tier2Service.isTier2Path(path)) {
          // TIER 2 tải on-demand: native trả path file trong cache (đọc đĩa —
          // không cần precache, Tier2Image dựng Image.file từ cache); web trả
          // URL Pages ⇒ precache qua mạng. Không tải được ⇒ null.
          final resolved = await defaultTier2Service
              .resolve(path)
              .timeout(const Duration(seconds: 8));
          if (resolved == null || resolved.isEmpty) {
            debugPrint('AC-42: preload ảnh TIER 2 thất bại (Bit ${bit.id}, '
                'path "$path") ⇒ placeholder, session tiếp tục.');
          } else if (resolved.startsWith('http')) {
            await precacheImage(NetworkImage(resolved), context,
                    onError: (error, stack) => debugPrint(
                        'AC-42: preload ảnh TIER 2 lỗi (Bit ${bit.id}) '
                        '⇒ placeholder. $error'))
                .timeout(const Duration(seconds: 8));
          }
        } else if (path.startsWith('http')) {
          await precacheImage(NetworkImage(path), context,
                  onError: (error, stack) => debugPrint(
                      'AC-42: preload ảnh mạng lỗi (Bit ${bit.id}) '
                      '⇒ placeholder. $error'))
              .timeout(const Duration(seconds: 8));
        } else {
          await precacheImage(AssetImage(path), context,
                  onError: (error, stack) => debugPrint(
                      'AC-42: preload asset lỗi/thiếu (Bit ${bit.id}, '
                      'path "$path") ⇒ placeholder. $error'))
              .timeout(const Duration(seconds: 8));
        }
      } catch (e) {
        // AC-42: ảnh lỗi/treo ⇒ vẫn chạy session với placeholder + tên.
        debugPrint('AC-42: preload ảnh lỗi (Bit ${bit.id}, '
            'path "${bit.imagePath}") ⇒ placeholder, session tiếp tục. $e');
      }
      if (mounted) setState(() => _preloadDone++);
    }

    await Future.wait(bits.map(preloadOne));

    if (mounted) {
      ref.read(sessionEngineProvider.notifier).startPlayback();
    }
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
