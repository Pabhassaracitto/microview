// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'bit.dart';

// **************************************************************************
// TypeAdapterGenerator
// **************************************************************************

class BitSourceAdapterAdapter extends TypeAdapter<BitSourceAdapter> {
  @override
  final int typeId = 4;

  @override
  BitSourceAdapter read(BinaryReader reader) {
    return BitSourceAdapter();
  }

  @override
  void write(BinaryWriter writer, BitSourceAdapter obj) {
    writer.writeByte(0);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BitSourceAdapterAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class BitPhaseAdapterAdapter extends TypeAdapter<BitPhaseAdapter> {
  @override
  final int typeId = 5;

  @override
  BitPhaseAdapter read(BinaryReader reader) {
    return BitPhaseAdapter();
  }

  @override
  void write(BinaryWriter writer, BitPhaseAdapter obj) {
    writer.writeByte(0);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BitPhaseAdapterAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}

class BitAdapter extends TypeAdapter<Bit> {
  @override
  final int typeId = 1;

  @override
  Bit read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return Bit(
      id: fields[0] as String,
      realmId: fields[1] as String,
      categoryId: fields[2] as String,
      nameVi: fields[3] as String,
      nameEn: fields[4] as String?,
      imagePath: fields[5] as String,
      audioPathVi: fields[6] as String?,
      intelligencePrograms: (fields[7] as List).cast<IntelligenceProgram>(),
      source: fields[8] as BitSource,
      createdAt: fields[9] as DateTime,
    );
  }

  @override
  void write(BinaryWriter writer, Bit obj) {
    writer
      ..writeByte(10)
      ..writeByte(0)
      ..write(obj.id)
      ..writeByte(1)
      ..write(obj.realmId)
      ..writeByte(2)
      ..write(obj.categoryId)
      ..writeByte(3)
      ..write(obj.nameVi)
      ..writeByte(4)
      ..write(obj.nameEn)
      ..writeByte(5)
      ..write(obj.imagePath)
      ..writeByte(6)
      ..write(obj.audioPathVi)
      ..writeByte(7)
      ..write(obj.intelligencePrograms)
      ..writeByte(8)
      ..write(obj.source)
      ..writeByte(9)
      ..write(obj.createdAt);
  }

  @override
  int get hashCode => typeId.hashCode;

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is BitAdapter &&
          runtimeType == other.runtimeType &&
          typeId == other.typeId;
}
