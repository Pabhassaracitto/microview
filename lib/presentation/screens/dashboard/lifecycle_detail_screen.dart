import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:microview/core/providers/repository_providers.dart';
import 'package:microview/data/models/bit.dart';

class LifecycleDetailScreen extends ConsumerWidget {
  const LifecycleDetailScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileId = ref.watch(activeProfileIdProvider);
    // Note: We don't have a real progress repository yet, so this is showing empty/mock stats
    
    if (profileId == null) {
      return const Scaffold(
        body: Center(child: Text('Chưa có profile')),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Vòng đời Bit'),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: BitPhase.values.map((phase) {
          return Card(
            child: ListTile(
              leading: Text(_emojiForPhase(phase),
                  style: const TextStyle(fontSize: 24)),
              title: Text(phase.name),
              trailing: const Text('0'), // Mock count
            ),
          );
        }).toList(),
      ),
    );
  }

  String _emojiForPhase(BitPhase phase) {
    switch (phase) {
      case BitPhase.newBit: return '🌱';
      case BitPhase.learning: return '📖';
      case BitPhase.retiring: return '🎓';
      case BitPhase.archived: return '✅';
    }
  }
}
