import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:microview/domain/session_engine.dart';
import 'widgets/bit_card_widget.dart';
import 'widgets/celebration_overlay.dart';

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
            if (session.state == SessionState.running && session.currentBit != null)
              BitCardWidget(bit: session.currentBit!),
            
            if (session.state == SessionState.completed)
              CelebrationOverlay(onDone: () => Navigator.pop(context)),
            
            Positioned(top: 10, right: 10,
              child: IconButton(icon: const Icon(Icons.close), onPressed: () => Navigator.pop(context)),
            ),
          ],
        ),
      ),
    );
  }
}
