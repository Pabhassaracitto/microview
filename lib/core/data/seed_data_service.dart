import 'dart:convert';

import 'package:flutter/services.dart' show rootBundle;
import 'package:hive_flutter/hive_flutter.dart';
import 'package:microview/core/database/hive_setup.dart';
import 'package:microview/data/models/bit.dart';
import 'package:microview/data/models/child_profile.dart';
import 'package:microview/data/models/intelligence_program.dart';
import 'package:microview/data/repositories/bit_repository.dart';
import 'package:microview/data/repositories/profile_repository.dart';

class SeedDataService {
  final BitRepository _bitRepo;

  /// Lỗi seed gần nhất — Home hiển thị khi bits trống để KHÔNG nuốt lỗi âm thầm.
  static String? lastError;

  /// Phiên bản nội dung starter pack — TĂNG mỗi khi thêm/đổi bits
  /// (P1-7 phần 2, đổi ảnh, sửa facts...) để máy user tự cập nhật dữ liệu.
  /// v2: 11 bits; v3: +7 (art/history); v4: 26 bits + audio; v5: 36 bits;
  /// v6: 42 bits; v7: 52 bits (mốc 10 bits/danh mục: paintings + figures).
  static const int currentPackVersion = 24;

  SeedDataService(this._bitRepo);

  /// Đảm bảo bits trong box khớp starter pack MỚI NHẤT:
  /// - Box có bits LEGACY (ảnh URL mạng từ bản seed đầu tiên — trỏ link chết)
  ///   → dọn sạch rồi seed lại.
  /// - Box có bits bản cũ hơn (version thấp) → seed ĐÈ (id trùng giữ được
  ///   progress, bit mới được thêm vào) + tự kích hoạt danh mục mới.
  /// - Box trống → seed lần đầu.
  ///
  /// (Bug thật: `isSeeded = totalCount > 0` khiến máy user từng seed 3 bits
  /// legacy bị kẹt mãi — không bao giờ nhận 11 bits mới, ảnh URL chết 404.)
  Future<void> ensureSeeded([ProfileRepository? profileRepo]) async {
    final settings = Hive.box(HiveSetup.settingsBox);
    final storedVersion =
        settings.get('starter_pack_version', defaultValue: 0) as int;
    final hasLegacyBits = _bitRepo
        .getAll()
        .any((b) =>
            b.source == BitSource.official && b.imagePath.startsWith('http'));

    if (storedVersion >= currentPackVersion && !hasLegacyBits) return;

    if (hasLegacyBits) {
      print('SeedDataService: phát hiện bits legacy (ảnh URL mạng) → dọn & seed lại');
      for (final bit in _bitRepo.getAll()) {
        if (bit.source == BitSource.official) await _bitRepo.delete(bit.id);
      }
    }

    await loadStarterPack();
    // Chỉ ghi version khi seed thành công (có bits) — lỗi thì lần mở app
    // kế tiếp tự thử lại.
    if (_bitRepo.totalCount > 0) {
      await settings.put('starter_pack_version', currentPackVersion);
      if (profileRepo != null) {
        await _syncActiveCategories(profileRepo);
      }
    }
  }

  /// Sau migration nội dung: hồ sơ sẵn có tự nhận DANH MỤC MỚI có bits
  /// (vd. paintings/figures_vietnam ở version 3) — không cần user bấm thêm;
  /// đồng thời bỏ danh mục không còn nội dung. Max 10 (AC-22).
  Future<void> _syncActiveCategories(ProfileRepository profileRepo) async {
    final profile = profileRepo.getActive();
    if (profile == null) return;
    final withContent =
        _bitRepo.getAll().map((b) => b.categoryId).toSet();
    final merged = <String>[];
    for (final id in profile.activeCategoryIds) {
      if (withContent.contains(id) && !merged.contains(id)) merged.add(id);
    }
    for (final id in withContent) {
      if (merged.length >= 10) break;
      if (!merged.contains(id)) merged.add(id);
    }
    if (merged.join('|') != profile.activeCategoryIds.join('|')) {
      await profileRepo.update(ChildProfile(
        id: profile.id,
        name: profile.name,
        birthDate: profile.birthDate,
        avatarEmoji: profile.avatarEmoji,
        activeCategoryIds: merged,
        createdAt: profile.createdAt,
        totalBitsLearned: profile.totalBitsLearned,
        currentStreakDays: profile.currentStreakDays,
        lastSessionAt: profile.lastSessionAt,
        sessionSpeedMs: profile.sessionSpeedMs,
        cardsPerSession: profile.cardsPerSession,
      ));
    }
  }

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
