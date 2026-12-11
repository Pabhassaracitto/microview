import 'package:hive_flutter/hive_flutter.dart';
import 'package:microview/core/database/hive_setup.dart';
import 'package:microview/data/models/bit.dart';
import 'package:microview/data/models/intelligence_program.dart';

/// AC-25 (INTE-051): phụ huynh sửa nội dung fact của từng Level (1–10) của một Bit.
///
/// Ghi vào Hive `bitsBox` an toàn: Bit có field `final`, nên mỗi lần sửa dựng
/// lại Bit với MỌI field giữ nguyên, chỉ thay `fact` của các level được sửa.
/// `isUnlocked` và `level` của từng fact được giữ nguyên. Không đổi
/// typeId/adapter nên không cần migration.
class IntelligenceEditService {
  IntelligenceEditService([Box<Bit>? box])
      : _box = box ?? Hive.box<Bit>(HiveSetup.bitsBox);

  final Box<Bit> _box;

  /// Fact hợp lệ khi sau khi bỏ khoảng trắng đầu/cuối vẫn còn nội dung.
  static bool isValidFact(String fact) => fact.trim().isNotEmpty;

  /// Đọc Bit hiện tại (null nếu không tồn tại).
  Bit? getBit(String bitId) => _box.get(bitId);

  /// Lưu fact mới cho các level trong [factsByLevel] (key = level 1–10).
  ///
  /// Ném [RangeError] nếu level ngoài 1–10, [ArgumentError] nếu fact rỗng,
  /// [StateError] nếu Bit không tồn tại hoặc thiếu level. Kiểm tra hết trước
  /// khi ghi, nên lỗi không làm ghi dở dữ liệu.
  Future<void> updateFacts(String bitId, Map<int, String> factsByLevel) async {
    if (factsByLevel.isEmpty) {
      throw ArgumentError.value(factsByLevel, 'factsByLevel', 'Không có fact nào để lưu');
    }
    for (final entry in factsByLevel.entries) {
      RangeError.checkValueInInterval(entry.key, 1, 10, 'level');
      if (!isValidFact(entry.value)) {
        throw ArgumentError.value(
          entry.value,
          'fact',
          'Fact của level ${entry.key} không được rỗng',
        );
      }
    }

    final bit = _box.get(bitId);
    if (bit == null) {
      throw StateError('Không tìm thấy Bit $bitId');
    }
    final existingLevels = bit.intelligencePrograms.map((p) => p.level).toSet();
    final missing = factsByLevel.keys.where((l) => !existingLevels.contains(l));
    if (missing.isNotEmpty) {
      throw StateError(
          'Bit $bitId không có level ${missing.toList()..sort()}');
    }

    final programs = [
      for (final p in bit.intelligencePrograms)
        IntelligenceProgram(
          level: p.level,
          fact: factsByLevel.containsKey(p.level)
              ? factsByLevel[p.level]!.trim()
              : p.fact,
          isUnlocked: p.isUnlocked,
        ),
    ];

    await _box.put(
      bitId,
      Bit(
        id: bit.id,
        realmId: bit.realmId,
        categoryId: bit.categoryId,
        nameVi: bit.nameVi,
        nameEn: bit.nameEn,
        imagePath: bit.imagePath,
        audioPathVi: bit.audioPathVi,
        intelligencePrograms: programs,
        source: bit.source,
        createdAt: bit.createdAt,
      ),
    );
  }
}
