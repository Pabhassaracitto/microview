import 'package:hive/hive.dart';
import 'package:microview/data/models/intelligence_program.dart';

part 'bit.g.dart';

enum BitSource { official, custom }

@HiveType(typeId: 4)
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
  newBit,     // 0-10 views  🌱
  learning,   // 11-25 views 📖
  retiring,   // 26-30 views 🎓
  archived,   // 31+ views   ✅
}

@HiveType(typeId: 5)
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

  bool get isValid => imagePath.isNotEmpty && nameVi.isNotEmpty && intelligencePrograms.isNotEmpty;
}
