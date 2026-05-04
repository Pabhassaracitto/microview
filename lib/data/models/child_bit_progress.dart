import 'package:hive/hive.dart';

@HiveType(typeId: 2)
class ChildBitProgress extends HiveObject {
  @HiveField(0)
  final String childId;

  @HiveField(1)
  final String bitId;

  @HiveField(2)
  int viewCount;

  @HiveField(3)
  DateTime? retiredAt;

  @HiveField(4)
  DateTime lastViewedAt;

  @HiveField(5)
  int currentIntelligenceProgramLevel;

  ChildBitProgress({
    required this.childId,
    required this.bitId,
    this.viewCount = 0,
    this.retiredAt,
    required this.lastViewedAt,
    this.currentIntelligenceProgramLevel = 1,
  });
}

class ChildBitProgressAdapter extends TypeAdapter<ChildBitProgress> {
  @override
  final int typeId = 2;

  @override
  ChildBitProgress read(BinaryReader reader) {
    final numOfFields = reader.readByte();
    final fields = <int, dynamic>{
      for (int i = 0; i < numOfFields; i++) reader.readByte(): reader.read(),
    };
    return ChildBitProgress(
      childId: fields[0] as String,
      bitId: fields[1] as String,
      viewCount: fields[2] as int,
      retiredAt: fields[3] as DateTime?,
      lastViewedAt: fields[4] as DateTime,
      currentIntelligenceProgramLevel: fields[5] as int,
    );
  }

  @override
  void write(BinaryWriter writer, ChildBitProgress obj) {
    writer
      ..writeByte(6)
      ..writeByte(0)
      ..write(obj.childId)
      ..writeByte(1)
      ..write(obj.bitId)
      ..writeByte(2)
      ..write(obj.viewCount)
      ..writeByte(3)
      ..write(obj.retiredAt)
      ..writeByte(4)
      ..write(obj.lastViewedAt)
      ..writeByte(5)
      ..write(obj.currentIntelligenceProgramLevel);
  }
}
