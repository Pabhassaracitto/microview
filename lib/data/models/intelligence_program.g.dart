// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'intelligence_program.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class IntelligenceProgramAdapter extends TypeAdapter<IntelligenceProgram> {
  @override
  final int typeId = 0;

  @override
  IntelligenceProgram read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return IntelligenceProgram(
      level: fields[0] as int,
      fact: fields[1] as String,
      isUnlocked: fields[2] as bool,
    );
  }

  @override
  void write(BinaryWriter writer, IntelligenceProgram obj) {
    writer
      ..writeByte(3)
      ..writeByte(0)
      ..write(obj.level)
      ..writeByte(1)
      ..write(obj.fact)
      ..writeByte(2)
      ..write(obj.isUnlocked);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is IntelligenceProgramAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
