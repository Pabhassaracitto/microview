import 'package:hive_flutter/hive_flutter.dart';
import 'package:microview/data/models/intelligence_program.dart';
import 'package:microview/data/models/bit.dart';
import 'package:microview/data/models/child_profile.dart';

// Note: In a real project, we would also have ChildBitProgress
// For now, focusing on the ones requested in the prompt steps.

class HiveSetup {
  static const String bitsBox = 'bits';
  static const String profilesBox = 'profiles';
  static const String progressBox = 'progress';
  static const String settingsBox = 'settings';

  static Future<void> initialize() async {
    await Hive.initFlutter();

    // Register adapters
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(IntelligenceProgramAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(BitAdapter());
    }
    // Type IDs 2 for ChildBitProgress would go here
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(ChildProfileAdapter());
    }
    if (!Hive.isAdapterRegistered(4)) {
      Hive.registerAdapter(BitSourceAdapter());
    }
    if (!Hive.isAdapterRegistered(5)) {
      Hive.registerAdapter(BitPhaseAdapter());
    }

    // Open boxes
    await Future.wait([
      Hive.openBox<Bit>(bitsBox),
      Hive.openBox<ChildProfile>(profilesBox),
      Hive.openBox(progressBox), // Generic map for simplicity in this example
      Hive.openBox(settingsBox),
    ]);
  }

  static Future<void> clearAll() async {
    await Hive.box<Bit>(bitsBox).clear();
    await Hive.box<ChildProfile>(profilesBox).clear();
    await Hive.box(progressBox).clear();
    await Hive.box(settingsBox).clear();
  }
}
