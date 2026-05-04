import 'package:flutter/material.dart';

class CelebrationOverlay extends StatelessWidget {
  final VoidCallback onDone;
  const CelebrationOverlay({super.key, required this.onDone});

  @override
  Widget build(BuildContext context) {
    return Container(color: Colors.white, width: double.infinity, height: double.infinity,
      child: Column(mainAxisAlignment: MainAxisAlignment.center,
        children: [
          const Text('🎉', style: TextStyle(fontSize: 80)),
          const SizedBox(height: 20),
          const Text('Bé rất tuyệt vời!', style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 40),
          ElevatedButton(onPressed: onDone, child: const Text('Xong')),
        ],
      ),
    );
  }
}
