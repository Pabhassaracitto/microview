// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'child_profile.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class ChildProfileAdapter extends TypeAdapter<ChildProfile> {
  @override
  final int typeId = 3;

  @override
  ChildProfile read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ChildProfile(
      id: fields[0] as String,
      name: fields[1] as String,
      birthDate: fields[2] as DateTime,
      avatarEmoji: fields[3] as String,
      activeCategoryIds: (fields[4] as List?)?.cast<String>(),
      createdAt: fields[5] as DateTime,
      totalBitsLearned: fields[6] as int,
      currentStreakDays: fields[7] as int,
      lastSessionAt: fields[8] as DateTime?,
      sessionSpeedMs: fields[9] as int,
      cardsPerSession: fields[10] as int,
    );
  }

  @override
  void write(BinaryWriter writer, ChildProfile obj) {
    writer
      ..writeByte(11)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.name)
      ..writeByte(2)
      ..write(obj.birthDate)
      ..writeByte(3)
      ..write(obj.avatarEmoji)
      ..writeByte(4)
      ..write(obj.activeCategoryIds)
      ..writeByte(5)
      ..write(obj.createdAt)
      ..writeByte(6)
      ..write(obj.totalBitsLearned)
      ..writeByte(7)
      ..write(obj.currentStreakDays)
      ..writeByte(8)
      ..write(obj.lastSessionAt)
      ..writeByte(9)
      ..write(obj.sessionSpeedMs)
      ..writeByte(10)
      ..write(obj.cardsPerSession);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is ChildProfileAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
