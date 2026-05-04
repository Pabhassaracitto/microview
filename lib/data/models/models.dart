import 'package:flutter/material.dart';

enum BitSource { official, custom }
enum BitPhase { newBit, learning, retiring, archived }

class Bit {
  final String id;
  final String realmId;
  final String categoryId;
  final String nameVi;
  final String? nameEn;
  final String imagePath;
  final BitSource source;
  final DateTime createdAt;

  Bit({
    required this.id,
    required this.realmId,
    required this.categoryId,
    required this.nameVi,
    this.nameEn,
    required this.imagePath,
    this.source = BitSource.official,
    required this.createdAt,
  });
}

class ChildProfile {
  final String id;
  String name;
  DateTime birthDate;
  String avatarEmoji;
  int totalBitsLearned;
  int currentStreakDays;

  ChildProfile({
    required this.id,
    required this.name,
    required this.birthDate,
    this.avatarEmoji = '👧',
    this.totalBitsLearned = 0,
    this.currentStreakDays = 0,
  });
}
