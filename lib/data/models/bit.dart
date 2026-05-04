import 'package:hive/hive.dart';
import 'package:microview/data/models/intelligence_program.dart';

enum BitSource { official, custom }

class BitSourceAdapter extends TypeAdapter<BitSource> {
  @override
  final int typeId = 4;

  @override
  BitSource read(BinaryReader reader) {
    return BitSource.values[reader.readByte()];
  }

  @override
  void write(BinaryWriter writer, BitSource obj) {
    writer.writeByte(obj.index);
  }
}

enum BitPhase {
  newBit, // 0-10 views  🌱
  learning, // 11-25 views 📖
  retiring, // 26-30 views 🎓
  archived, // 31+ views   ✅
}

class BitPhaseAdapter extends TypeAdapter<BitPhase> {
  @override
  final int typeId = 5;

  @override
  BitPhase read(BinaryReader reader) {
    return BitPhase.values[reader.readByte()];
  }

  @override
  void write(BinaryWriter writer, BitPhase obj) {
    writer.writeByte(obj.index);
  }
}

@HiveType(typeId: 1)
class Bit extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String realmId;

  @HiveField(2)
  final String categoryId;

  @HiveField(3)
  final String nameVi;

  @HiveField(4)
  final String? nameEn;

  @HiveField(5)
  final String imagePath;

  @HiveField(6)
  final String? audioPathVi;

  @HiveField(7)
  final List<IntelligenceProgram> intelligencePrograms;

  @HiveField(8)
  final BitSource source;

  @HiveField(9)
  final DateTime createdAt;

  Bit({
    required this.id,
    required this.realmId,
    required this.categoryId,
    required this.nameVi,
    this.nameEn,
    required this.imagePath,
    this.audioPathVi,
    required this.intelligencePrograms,
    this.source = BitSource.official,
    required this.createdAt,
  });

  bool get isValid =>
      imagePath.isNotEmpty &&
      nameVi.isNotEmpty &&
      intelligencePrograms.isNotEmpty;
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
}
