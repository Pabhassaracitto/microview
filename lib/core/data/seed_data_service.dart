import 'dart:convert';
import 'package:flutter/services.dart' show rootBundle;
import 'package:microview/data/models/bit.dart';
import 'package:microview/data/models/intelligence_program.dart';
import 'package:microview/data/repositories/bit_repository.dart';

class SeedDataService {
  final BitRepository _bitRepo;

  SeedDataService(this._bitRepo);

  Future<void> loadStarterPack() async {
    try {
      final jsonString = await rootBundle.loadString('assets/data/starter_pack.json');
      final List<dynamic> data = json.decode(jsonString);

      final bits = data.map((json) => Bit(
        id: json['id'],
        realmId: json['realm'],
        categoryId: json['category'],
        nameVi: json['name_vi'],
        nameEn: json['name_en'],
        imagePath: json['image'],
        audioPathVi: json['audio_vi'],
        intelligencePrograms: (json['intelligence_programs'] as List)
            .map((p) => IntelligenceProgram(
                  level: p['level'],
                  fact: p['fact'],
                  isUnlocked: p['level'] == 1,
                ))
            .toList(),
        source: BitSource.official,
        createdAt: DateTime.parse(json['created_at']),
      )).toList();

      await _bitRepo.addAll(bits);
    } catch (e) {
      print('Error seeding data: $e');
    }
  }

  bool get isSeeded => _bitRepo.totalCount > 0;
}
