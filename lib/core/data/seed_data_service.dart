import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:microview/data/models/bit.dart';
import 'package:microview/data/models/child_profile.dart';
import 'package:microview/data/models/intelligence_program.dart';
import 'package:microview/data/repositories/bit_repository.dart';
import 'package:microview/data/repositories/profile_repository.dart';

class SeedDataService {
  final BitRepository _bitRepo;

<<<<<<< Updated upstream
=======
  /// Lỗi seed gần nhất — Home hiển thị khi bits trống để KHÔNG nuốt lỗi âm thầm.
  static String? lastError;

>>>>>>> Stashed changes
  SeedDataService(this._bitRepo);

  Future<void> loadStarterPack() async {
    try {
      print('SeedDataService: Đang bắt đầu load starter_pack.json...');
      final jsonString =
          await rootBundle.loadString('assets/data/starter_pack.json');
      final List<dynamic> data = json.decode(jsonString);

      final bits = data
          .map((json) => Bit(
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
              ))
          .toList();

      await _bitRepo.addAll(bits);
      SeedDataService.lastError = null;
      print(
          "SeedDataService: Hoàn tất seed Bits. Tổng cộng: ${_bitRepo.totalCount}");
    } catch (e) {
      print('SeedDataService Error (loadStarterPack): $e');
      SeedDataService.lastError = '$e';
    }
  }

  Future<void> seedProfileIfEmpty(ProfileRepository profileRepo) async {
    if (profileRepo.getAll().isEmpty) {
      print('SeedDataService: Đang tạo hồ sơ mặc định...');
      final profile = ChildProfile(
        id: 'default_child', // Sử dụng ID cố định để tránh tạo trùng
        name: 'Bé Minh Anh',
        birthDate: DateTime(2022, 1, 1),
        avatarEmoji: '👧',
        // Kích hoạt đủ các danh mục có sẵn trong starter pack.
        activeCategoryIds: ['insects', 'mammals', 'countries_asia', 'instruments'],
        createdAt: DateTime.now(),
      );
      await profileRepo.create(profile);
      print('SeedDataService: Đã tạo hồ sơ default_child.');
    }
  }

  bool get isSeeded => _bitRepo.totalCount > 0;
}
