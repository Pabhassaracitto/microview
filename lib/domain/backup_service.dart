import 'dart:convert';

import 'package:hive/hive.dart';
import 'package:microview/core/database/hive_setup.dart';
import 'package:microview/data/models/bit.dart';
import 'package:microview/data/models/child_bit_progress.dart';
import 'package:microview/data/models/child_profile.dart';
import 'package:microview/domain/backup_file_platform.dart';
import 'package:microview/domain/bit_lifecycle_service.dart';

/// Đồng hồ thời gian — tiêm được để test deterministic (clock giả).
typedef BackupClock = DateTime Function();

/// Hàm ghi chuỗi JSON ra file tạm theo nền tảng.
/// Trả đường dẫn file đã ghi, hoặc `null` nếu nền tảng không có ổ đĩa / ghi lỗi.
typedef BackupFileWriter = Future<String?> Function(
  String fileName,
  String contents,
);

/// Kết quả của [BackupService.exportToTempFile].
///
/// [json] (và [data]) LUÔN có, kể cả khi không ghi được file (web, hết dung
/// lượng, thiếu quyền) để UI vẫn copy / tải xuống / báo lỗi nhẹ nhàng.
class BackupExportResult {
  /// Tên file an toàn (đã bỏ thư mục, đuôi `.json`).
  final String fileName;

  /// Chuỗi JSON UTF-8 hợp lệ của bản backup.
  final String json;

  /// Đường dẫn file tạm đã ghi; `null` trên web hoặc khi ghi file thất bại.
  final String? filePath;

  /// Map dữ liệu backup (dùng để đọc nhanh `summary` trên UI).
  final Map<String, Object?> data;

  const BackupExportResult({
    required this.fileName,
    required this.json,
    required this.filePath,
    required this.data,
  });

  bool get isSavedToFile => filePath != null;

  int get sizeInBytes => utf8.encode(json).length;
}

/// Xuất dữ liệu local của MicroView (hồ sơ trẻ + tiến độ từng bit + cài đặt)
/// thành JSON có phiên bản schema — phục vụ sao lưu & AC-48 (PRD mục 8).
///
/// Phạm vi PACK-40: CHỈ XUẤT (export), không ghi đè dữ liệu app, không thêm
/// dependency mạng/chia sẻ. Đọc trực tiếp các Hive box ĐÃ MỞ bởi `HiveSetup`:
/// - `profilesBox` → `profiles` (đủ 11 field `ChildProfile`) + `child`
///   (hồ sơ đang active; nếu `active_profile_id` thiếu/hỏng thì lấy hồ sơ đầu
///   tiên; chưa có hồ sơ nào ⇒ `child == null`).
/// - `progressBox` → `progress` (mỗi phần tử là tiến độ 1 bit: đủ 6 field
///   `ChildBitProgress` + `key` Hive + `phase` Doman + tên bit nếu `bitsBox` mở).
/// - `settingsBox` → `settings` (mọi key: `active_profile_id`,
///   `reminder_slots*`, `reminders_enabled`, `sessions_*`, `skip_until_*`,
///   `starter_pack_version`, `card_display_ms`, `sound_enabled`… chuyển sang
///   giá trị JSON-safe; `DateTime` → chuỗi ISO-8601).
/// - `bitsBox` (nếu đang mở) → `customBits` (chỉ bit `BitSource.custom`;
///   bit chính thức được `SeedDataService` nạp lại từ `starter_pack.json`).
///
/// Box rỗng hoặc chưa mở ⇒ vẫn trả JSON hợp lệ (`profiles: []`, `progress: []`,
/// `settings: {}`, `customBits: []`, `child: null`, `schemaVersion` luôn có),
/// KHÔNG crash. Thứ tự phần tử và key được sắp xếp cố định để dễ so sánh/diff.
class BackupService {
  /// Phiên bản schema JSON backup (tăng khi đổi cấu trúc không tương thích).
  static const int currentSchemaVersion = 1;

  static const String appId = 'microview';

  static final Object _unsupported = Object();

  final Box<ChildProfile>? _profilesBox;
  final Box<ChildBitProgress>? _progressBox;
  final Box<dynamic>? _settingsBox;
  final Box<Bit>? _bitsBox;
  final BackupClock _now;
  final BackupFileWriter _fileWriter;
  final BitLifecycleService _lifecycleService;

  /// Mặc định tự lấy các box đang mở theo tên trong [HiveSetup].
  /// Truyền box/clock/writer khi muốn test cô lập hoặc đổi nơi lưu file.
  BackupService({
    Box<ChildProfile>? profilesBox,
    Box<ChildBitProgress>? progressBox,
    Box<dynamic>? settingsBox,
    Box<Bit>? bitsBox,
    BackupClock? now,
    BackupFileWriter? fileWriter,
    BitLifecycleService? lifecycleService,
  })  : _profilesBox = profilesBox,
        _progressBox = progressBox,
        _settingsBox = settingsBox,
        _bitsBox = bitsBox,
        _now = now ?? DateTime.now,
        _fileWriter = fileWriter ?? writeBackupPlatformFile,
        _lifecycleService = lifecycleService ?? BitLifecycleService();

  /// Tên file gợi ý: `microview_backup_yyyyMMdd_HHmmss.json`
  /// (chỉ ký tự ASCII an toàn để chia sẻ qua Android/iOS/Windows).
  static String buildFileName(DateTime at) {
    String two(int v) => v.toString().padLeft(2, '0');
    final date = '${at.year.toString().padLeft(4, '0')}${two(at.month)}${two(at.day)}';
    final time = '${two(at.hour)}${two(at.minute)}${two(at.second)}';
    return 'microview_backup_${date}_$time.json';
  }

  /// Chuẩn hóa tên file do caller truyền: bỏ mọi thư mục (`/`, `\`), ký tự lạ
  /// thành `_`, bỏ dấu `.` đầu (chống `..`/file ẩn), đảm bảo đuôi `.json`.
  /// Trả `''` nếu không còn tên hợp lệ (caller dùng [buildFileName] thay thế).
  static String sanitizeFileName(String raw) {
    final base = raw.replaceAll('\\', '/').split('/').last.trim();
    final cleaned = base.replaceAll(RegExp(r'[^A-Za-z0-9._-]'), '_');
    final withoutLeadingDots = cleaned.replaceFirst(RegExp(r'^\.+'), '');
    if (withoutLeadingDots.isEmpty) return '';
    if (withoutLeadingDots.toLowerCase().endsWith('.json')) {
      return withoutLeadingDots.length > 5 ? withoutLeadingDots : '';
    }
    return '$withoutLeadingDots.json';
  }

  /// Gom dữ liệu hiện tại thành `Map` JSON-safe (đồng bộ — Hive box mở sẵn
  /// đọc trong RAM). Không có dữ liệu ⇒ map rỗng hợp lệ, luôn có `schemaVersion`.
  Map<String, Object?> buildBackup() => _buildBackupAt(_now());

  /// Xuất chuỗi JSON. [pretty] = true (mặc định) thụt lề 2 khoảng trắng cho
  /// phụ huynh/kỹ thuật dễ đọc; `pretty: false` trả JSON gọn 1 dòng.
  String exportToJson({bool pretty = true}) {
    return encodeBackup(buildBackup(), pretty: pretty);
  }

  /// Xuất JSON rồi ghi ra file tạm của nền tảng (native: thư mục tạm của app;
  /// web: không ghi file, `filePath == null`). Không bao giờ ném lỗi ghi file.
  Future<BackupExportResult> exportToTempFile({
    bool pretty = true,
    String? fileName,
  }) async {
    final now = _now();
    final data = _buildBackupAt(now);
    final json = encodeBackup(data, pretty: pretty);
    final requested = fileName == null ? '' : sanitizeFileName(fileName);
    final name = requested.isNotEmpty ? requested : buildFileName(now);

    String? path;
    try {
      path = await _fileWriter(name, json);
    } catch (_) {
      // Lỗi I/O/plugin ⇒ vẫn trả JSON + data để UI xử lý êm (copy / thử lại).
      path = null;
    }

    return BackupExportResult(
      fileName: name,
      json: json,
      filePath: path,
      data: data,
    );
  }

  /// Mã hóa map backup thành chuỗi JSON.
  static String encodeBackup(
    Map<String, Object?> data, {
    bool pretty = true,
  }) {
    if (!pretty) return jsonEncode(data);
    return const JsonEncoder.withIndent('  ').convert(data);
  }

  /// Đủ 11 `@HiveField` của [ChildProfile]; `DateTime` giữ nguyên wall-clock /
  /// offset qua `toIso8601String()` để `DateTime.parse` khôi phục không lệch ngày.
  static Map<String, Object?> profileToJson(ChildProfile p) {
    return <String, Object?>{
      'id': p.id,
      'name': p.name,
      'birthDate': p.birthDate.toIso8601String(),
      'avatarEmoji': p.avatarEmoji,
      'activeCategoryIds': List<String>.of(p.activeCategoryIds),
      'createdAt': p.createdAt.toIso8601String(),
      'totalBitsLearned': p.totalBitsLearned,
      'currentStreakDays': p.currentStreakDays,
      'lastSessionAt': p.lastSessionAt?.toIso8601String(),
      'sessionSpeedMs': p.sessionSpeedMs,
      'cardsPerSession': p.cardsPerSession,
    };
  }

  /// Metadata bit do phụ huynh tự tạo (`BitSource.custom` — PRD 6.3 / Phase 2).
  static Map<String, Object?> bitToJson(Bit b) {
    return <String, Object?>{
      'id': b.id,
      'realmId': b.realmId,
      'categoryId': b.categoryId,
      'nameVi': b.nameVi,
      'nameEn': b.nameEn,
      'imagePath': b.imagePath,
      'audioPathVi': b.audioPathVi,
      'source': b.source.name,
      'createdAt': b.createdAt.toIso8601String(),
      'intelligencePrograms': <Map<String, Object?>>[
        for (final program in b.intelligencePrograms)
          <String, Object?>{
            'level': program.level,
            'fact': program.fact,
            'isUnlocked': program.isUnlocked,
          },
      ],
    };
  }

  Map<String, Object?> _buildBackupAt(DateTime now) {
    var skippedRecords = 0;
    final profilesBox = _resolveBox(_profilesBox, HiveSetup.profilesBox);
    final progressBox = _resolveBox(_progressBox, HiveSetup.progressBox);
    final settingsBox = _resolveBox(_settingsBox, HiveSetup.settingsBox);
    final bitsBox = _resolveBox(_bitsBox, HiveSetup.bitsBox);

    // 1. Hồ sơ trẻ — sắp theo createdAt rồi id (ổn định giữa các lần xuất).
    final profiles = <ChildProfile>[];
    if (profilesBox != null) {
      for (final key in profilesBox.keys.toList()) {
        try {
          final profile = profilesBox.get(key);
          if (profile != null) profiles.add(profile);
        } catch (_) {
          skippedRecords++;
        }
      }
    }
    profiles.sort((a, b) {
      final byCreated = a.createdAt.compareTo(b.createdAt);
      return byCreated != 0 ? byCreated : a.id.compareTo(b.id);
    });

    // 2. active_profile_id + hồ sơ active (fallback hồ sơ đầu tiên — AC-48).
    String? activeProfileId;
    if (settingsBox != null) {
      try {
        final raw = settingsBox.get('active_profile_id');
        if (raw is String) activeProfileId = raw;
      } catch (_) {
        skippedRecords++;
      }
    }
    ChildProfile? child;
    if (activeProfileId != null) {
      for (final profile in profiles) {
        if (profile.id == activeProfileId) {
          child = profile;
          break;
        }
      }
    }
    child ??= profiles.isEmpty ? null : profiles.first;

    // 3. Bits đang có trong máy: tra tên cho progress + gom custom bits.
    final bitsById = <String, Bit>{};
    final customBits = <Bit>[];
    if (bitsBox != null) {
      for (final key in bitsBox.keys.toList()) {
        try {
          final bit = bitsBox.get(key);
          if (bit == null) continue;
          bitsById[bit.id] = bit;
          if (bit.source == BitSource.custom) customBits.add(bit);
        } catch (_) {
          skippedRecords++;
        }
      }
      customBits.sort((a, b) => a.id.compareTo(b.id));
    }

    // 4. Tiến độ từng bit — đủ 6 field model + key Hive + phase Doman.
    final progressJson = <Map<String, Object?>>[];
    var totalViewCount = 0;
    if (progressBox != null) {
      for (final key in progressBox.keys.toList()) {
        try {
          final p = progressBox.get(key);
          if (p == null) continue;
          final bit = bitsById[p.bitId];
          totalViewCount += p.viewCount;
          progressJson.add(<String, Object?>{
            'key': key.toString(),
            'childId': p.childId,
            'bitId': p.bitId,
            'viewCount': p.viewCount,
            'retiredAt': p.retiredAt?.toIso8601String(),
            'lastViewedAt': p.lastViewedAt.toIso8601String(),
            'currentIntelligenceProgramLevel':
                p.currentIntelligenceProgramLevel,
            'phase':
                _lifecycleService.getPhase(p.viewCount, p.retiredAt).name,
            if (bit != null) 'bitNameVi': bit.nameVi,
            if (bit != null) 'realmId': bit.realmId,
            if (bit != null) 'categoryId': bit.categoryId,
          });
        } catch (_) {
          skippedRecords++;
        }
      }
    }
    progressJson.sort((a, b) {
      final byChild = (a['childId'] as String).compareTo(b['childId'] as String);
      return byChild != 0
          ? byChild
          : (a['bitId'] as String).compareTo(b['bitId'] as String);
    });

    // 5. Toàn bộ settings (key sắp A→Z, giá trị JSON-safe).
    final settingsJson = <String, Object?>{};
    if (settingsBox != null) {
      final rawKeys = settingsBox.keys.where((k) => k != null).toList()
        ..sort((a, b) => a.toString().compareTo(b.toString()));
      for (final rawKey in rawKeys) {
        try {
          final safe = _toJsonSafe(settingsBox.get(rawKey));
          if (identical(safe, _unsupported)) {
            skippedRecords++;
          } else {
            settingsJson[rawKey.toString()] = safe;
          }
        } catch (_) {
          skippedRecords++;
        }
      }
    }

    final profilesJson = profiles.map(profileToJson).toList();
    final customBitsJson = customBits.map(bitToJson).toList();
    final hasAnyData = profilesJson.isNotEmpty ||
        progressJson.isNotEmpty ||
        settingsJson.isNotEmpty ||
        customBitsJson.isNotEmpty;

    return <String, Object?>{
      'schemaVersion': currentSchemaVersion,
      'app': appId,
      'exportedAt': now.toUtc().toIso8601String(),
      'activeProfileId': activeProfileId,
      'child': child == null ? null : profileToJson(child),
      'profiles': profilesJson,
      'progress': progressJson,
      'settings': settingsJson,
      'customBits': customBitsJson,
      'summary': <String, Object?>{
        'isEmpty': !hasAnyData,
        'profileCount': profilesJson.length,
        'progressCount': progressJson.length,
        'settingsCount': settingsJson.length,
        'customBitCount': customBitsJson.length,
        'totalViewCount': totalViewCount,
        'skippedRecords': skippedRecords,
      },
    };
  }

  /// Box được tiêm nhưng đã đóng, hoặc box mặc định chưa mở / lỗi kiểu ⇒ `null`
  /// (bỏ qua phần đó thay vì ném `HiveError` / `TypeError`).
  static Box<T>? _resolveBox<T>(Box<T>? injected, String defaultName) {
    if (injected != null) return injected.isOpen ? injected : null;
    try {
      if (!Hive.isBoxOpen(defaultName)) return null;
      return Hive.box<T>(defaultName);
    } catch (_) {
      return null;
    }
  }

  /// Chuyển mọi giá trị Hive thường gặp sang kiểu `jsonEncode` chấp nhận.
  /// Kiểu không hỗ trợ trả sentinel [_unsupported] để caller bỏ qua êm.
  static Object? _toJsonSafe(Object? value) {
    if (value == null || value is bool || value is String || value is int) {
      return value;
    }
    if (value is double) {
      // NaN / ±Infinity không hợp lệ trong RFC 8259 ⇒ lưu chuỗi, không ném.
      return value.isFinite ? value : value.toString();
    }
    if (value is DateTime) {
      return value.toIso8601String();
    }
    if (value is Enum) {
      return value.name;
    }
    if (value is Map) {
      final result = <String, Object?>{};
      final keys = value.keys.toList()
        ..sort((a, b) => a.toString().compareTo(b.toString()));
      for (final key in keys) {
        if (key == null) continue;
        final safe = _toJsonSafe(value[key]);
        if (!identical(safe, _unsupported)) {
          result[key.toString()] = safe;
        }
      }
      return result;
    }
    if (value is Iterable) {
      final result = <Object?>[];
      for (final item in value) {
        final safe = _toJsonSafe(item);
        if (!identical(safe, _unsupported)) result.add(safe);
      }
      return result;
    }
    return _unsupported;
  }
}
