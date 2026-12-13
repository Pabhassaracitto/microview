import 'dart:convert';
import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:microview/data/models/bit.dart';
import 'package:microview/data/models/intelligence_program.dart';
import 'package:microview/data/repositories/bit_repository.dart';
import 'package:microview/domain/validation_service.dart';

/// Persists the image in Hive with its Bit, not in the picker's temporary cache.
class CustomBitService {
  final BitRepository repository;
  CustomBitService(this.repository);

  Future<Bit> create({
    required String nameVi,
    required String nameEn,
    required List<String> facts,
    required Uint8List imageBytes,
    required bool approved,
  }) async {
    nameVi = nameVi.trim();
    nameEn = nameEn.trim();
    if (!ValidationService.validateBitName(nameVi) ||
        nameVi.toLowerCase() == 'cái gì đó') {
      throw const FormatException('Tên tiếng Việt cần cụ thể.');
    }
    if (nameEn.isEmpty || facts.length != 3 || facts.any((f) => f.trim().isEmpty)) {
      throw const FormatException('Cần tên tiếng Anh và đủ 3 tầng dữ kiện.');
    }
    if (!approved) throw const FormatException('Phụ huynh cần duyệt thẻ.');
    if (imageBytes.isEmpty) throw const FormatException('Hãy chọn ảnh.');

    ui.Image image;
    try {
      final codec = await ui.instantiateImageCodec(imageBytes);
      final frame = await codec.getNextFrame();
      image = frame.image;
      codec.dispose();
    } catch (_) {
      throw const FormatException('Không đọc được ảnh.');
    }
    try {
      final pixels = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
      if (pixels == null) throw const FormatException('Không đọc được ảnh.');
      final rgba = pixels.buffer.asUint8List();
      var white = 0;
      var count = 0;
      final luminances = <double>[];
      // Sample uniformly to keep validation responsive on large photos.
      final stride = ((image.width * image.height) ~/ 50000).clamp(1, 1 << 30);
      for (var i = 0; i < image.width * image.height; i += stride) {
        final p = i * 4;
        final alpha = rgba[p + 3] / 255;
        final r = (rgba[p] * alpha + 255 * (1 - alpha)).round();
        final g = (rgba[p + 1] * alpha + 255 * (1 - alpha)).round();
        final b = (rgba[p + 2] * alpha + 255 * (1 - alpha)).round();
        count++;
        if (r >= 245 && g >= 245 && b >= 245) {
          white++;
        } else {
          double linear(int v) {
            final c = v / 255;
            return c <= .04045 ? c / 12.92 : math.pow((c + .055) / 1.055, 2.4).toDouble();
          }
          luminances.add(.2126 * linear(r) + .7152 * linear(g) + .0722 * linear(b));
        }
      }
      luminances.sort();
      final result = ValidationService.validateCustomBit(
        name: nameVi, imageWidth: image.width, imageHeight: image.height,
        whiteRatio: white / count,
        objectLuminance: luminances.isEmpty ? 1 : luminances[luminances.length ~/ 2],
      );
      if (!result.isValid) throw FormatException(result.failedCriteria.join('\n'));
      final png = await image.toByteData(format: ui.ImageByteFormat.png);
      if (png == null) throw const FormatException('Không lưu được ảnh.');
      final now = DateTime.now();
      final stamp = '${now.year.toString().padLeft(4, '0')}${now.month.toString().padLeft(2, '0')}${now.day.toString().padLeft(2, '0')}${now.hour.toString().padLeft(2, '0')}${now.minute.toString().padLeft(2, '0')}${now.second.toString().padLeft(2, '0')}';
      var slug = nameEn.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]+'), '_').replaceAll(RegExp(r'^_+|_+$'), '');
      if (slug.isEmpty) slug = 'bit';
      var id = 'cus_${slug}_$stamp';
      var suffix = 1;
      while (repository.getById(id) != null) {
        id = 'cus_${slug}_${stamp}_${suffix++}';
      }
      final bit = Bit(id: id, realmId: 'custom', categoryId: 'custom',
        nameVi: nameVi, nameEn: nameEn,
        imagePath: 'data:image/png;base64,${base64Encode(png.buffer.asUint8List())}',
        intelligencePrograms: [for (var i = 0; i < 3; i++) IntelligenceProgram(level: i + 1, fact: facts[i].trim())],
        source: BitSource.custom, createdAt: now);
      await repository.add(bit);
      return bit;
    } finally {
      image.dispose();
    }
  }
}
