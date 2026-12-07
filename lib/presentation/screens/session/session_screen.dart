import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:microview/domain/session_engine.dart';
import 'widgets/bit_card_widget.dart';
import 'widgets/celebration_overlay.dart';

/// Màn hình session Hands-Free (PRD 4.3): auto-play toàn bộ, điều khiển
/// DUY NHẤT là ⏸ Tạm dừng. Không Skip, không Replay, không điểm số (AC-15).
class SessionScreen extends ConsumerWidget {
  const SessionScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(sessionEngineProvider);

    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Stack(
          children: [
            if (session.state == SessionState.running ||
                session.state == SessionState.paused)
              BitCardWidget(bit: session.currentBit!),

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
