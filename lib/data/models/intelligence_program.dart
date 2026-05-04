import 'package:hive/hive.dart';

part 'intelligence_program.g.dart';

@HiveType(typeId: 0)
class IntelligenceProgram extends HiveObject {
  @HiveField(0)
  final int level; // 1-10

  @HiveField(1)
  final String fact;

  @HiveField(2)
  final bool isUnlocked;

  IntelligenceProgram({
    required this.level,
    required this.fact,
    this.isUnlocked = false,
  });

  IntelligenceProgram copyWith({bool? isUnlocked}) {
    return IntelligenceProgram(
      level: level,
      fact: fact,
      isUnlocked: isUnlocked ?? this.isUnlocked,
    );
  }
}
