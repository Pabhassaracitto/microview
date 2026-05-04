import 'package:hive/hive.dart';

part 'child_profile.g.dart';

@HiveType(typeId: 3)
class ChildProfile extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  String name;

  @HiveField(2)
  DateTime birthDate;

  @HiveField(3)
  String avatarEmoji;

  @HiveField(4)
  List<String> activeCategoryIds; // Max 10

  @HiveField(5)
  DateTime createdAt;

  @HiveField(6)
  int totalBitsLearned;

  @HiveField(7)
  int currentStreakDays;

  @HiveField(8)
  DateTime? lastSessionAt;

  @HiveField(9)
  int sessionSpeedMs;

  @HiveField(10)
  int cardsPerSession;

  ChildProfile({
    required this.id,
    required this.name,
    required this.birthDate,
    this.avatarEmoji = '👧',
    List<String>? activeCategoryIds,
    required this.createdAt,
    this.totalBitsLearned = 0,
    this.currentStreakDays = 0,
    this.lastSessionAt,
    this.sessionSpeedMs = 800,
    this.cardsPerSession = 10,
  }) : activeCategoryIds = activeCategoryIds ?? [];
}
