import 'package:hive/hive.dart';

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
}
