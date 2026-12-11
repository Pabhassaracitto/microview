import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:microview/core/database/hive_setup.dart';
import 'package:microview/data/models/bit.dart';
import 'package:microview/data/models/child_bit_progress.dart';
import 'package:microview/data/models/child_profile.dart';
import 'package:microview/data/models/intelligence_program.dart';
import 'package:microview/data/repositories/profile_repository.dart';
import 'package:microview/data/repositories/progress_repository.dart';
import 'package:microview/domain/backup_file_platform_io.dart';
import 'package:microview/domain/backup_service.dart';

/// Kiểu Hive ghi/đọc được (có adapter) nhưng KHÔNG phải kiểu JSON chuẩn —
/// để kiểm chứng `BackupService` tự lọc giá trị lạ mà không ném
/// `JsonUnsupportedObjectError` (Hive vốn từ chối ghi `Object()` trần).
class _OpaqueSetting {
  final String payload;
  const _OpaqueSetting(this.payload);
}

class _OpaqueSettingAdapter extends TypeAdapter<_OpaqueSetting> {
  @override
  final int typeId = 90;

  @override
  _OpaqueSetting read(BinaryReader reader) =>
      _OpaqueSetting(reader.readString());

  @override
  void write(BinaryWriter writer, _OpaqueSetting obj) {
    writer.writeString(obj.payload);
  }
}

/// Unit + integration test cho `BackupService` (PACK-40 / EXPO-040-BACKUP).
///
/// Dùng Hive thật trên thư mục tạm (giống `widget_test.dart` /
/// `progress_repository_lifecycle_test.dart`) — không cần plugin nền tảng.
void main() {
  final fixedNow = DateTime.utc(2026, 12, 11, 7, 15, 30);
  late Directory hiveDir;
  late Box<Bit> bitsBox;
  late Box<ChildProfile> profilesBox;
  late Box<ChildBitProgress> progressBox;
  late Box<dynamic> settingsBox;
  late BackupService service;

  Map<String, dynamic> decode(String source) =>
      (jsonDecode(source) as Map).cast<String, dynamic>();

  List<Map<String, dynamic>> decodeList(Object? raw) => (raw as List)
      .map((item) => (item as Map).cast<String, dynamic>())
      .toList();

  ChildProfile makeProfile(
    String id, {
    required DateTime createdAt,
    String name = 'Bé Minh Anh',
  }) {
    return ChildProfile(
      id: id,
      name: name,
      birthDate: DateTime(2023, 5, 20),
      avatarEmoji: '👧',
      activeCategoryIds: const ['insects', 'mammals'],
      createdAt: createdAt,
      totalBitsLearned: 2,
      currentStreakDays: 4,
      lastSessionAt: DateTime(2026, 12, 10, 19, 5),
      sessionSpeedMs: 950,
      cardsPerSession: 12,
    );
  }

  Bit makeBit(String id, {BitSource source = BitSource.official}) {
    return Bit(
      id: id,
      realmId: 'biology',
      categoryId: 'insects',
      nameVi: source == BitSource.custom ? 'Con vật của bé' : 'Kiến đen',
      nameEn: source == BitSource.custom ? null : 'Black ant',
      imagePath: source == BitSource.custom
          ? '/local/custom/$id.webp'
          : 'assets/bits/biology/insects/$id.webp',
      audioPathVi: 'assets/audio/bits/$id.mp3',
      intelligencePrograms: [
        IntelligenceProgram(level: 1, fact: 'Kiến có 6 chân.', isUnlocked: true),
        IntelligenceProgram(level: 2, fact: 'Kiến sống thành đàn.'),
        IntelligenceProgram(level: 3, fact: 'Kiến thở qua khí khổng.'),
      ],
      source: source,
      createdAt: DateTime.utc(2026, 12, 1),
    );
  }

  setUpAll(() async {
    hiveDir = await Directory.systemTemp.createTemp('microview_backup_test');
    Hive.init(hiveDir.path);
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(IntelligenceProgramAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) Hive.registerAdapter(BitAdapter());
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(ChildBitProgressAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(ChildProfileAdapter());
    }
    if (!Hive.isAdapterRegistered(4)) Hive.registerAdapter(BitSourceAdapter());
    if (!Hive.isAdapterRegistered(5)) Hive.registerAdapter(BitPhaseAdapter());
    if (!Hive.isAdapterRegistered(90)) {
      Hive.registerAdapter(_OpaqueSettingAdapter());
    }

    bitsBox = await Hive.openBox<Bit>(HiveSetup.bitsBox);
    profilesBox = await Hive.openBox<ChildProfile>(HiveSetup.profilesBox);
    progressBox = await Hive.openBox<ChildBitProgress>(HiveSetup.progressBox);
    settingsBox = await Hive.openBox<dynamic>(HiveSetup.settingsBox);
  });

  setUp(() async {
    await HiveSetup.clearAll();
    service = BackupService(now: () => fixedNow);
  });

  tearDownAll(() async {
    try {
      await Hive.close();
      await hiveDir.delete(recursive: true);
    } catch (_) {
      // Bỏ qua lỗi dọn dẹp thư mục tạm trong môi trường test.
    }
  });

  group('Box có dữ liệu → JSON đủ field', () {
    test('gom đủ child + profiles + per-bit progress + settings + customBits',
        () async {
      final profileRepo = ProfileRepository();
      final progressRepo = ProgressRepository();
      final older = makeProfile(
        'child_older',
        createdAt: DateTime(2026, 1, 1),
        name: 'Bé Lớn',
      );
      final active = makeProfile(
        'child_active',
        createdAt: DateTime(2026, 6, 1),
        name: 'Bé Đang Học',
      );

      // Tạo qua repository thật: hồ sơ đầu tự active, rồi chuyển active sang Bé Đang Học.
      await profileRepo.create(active);
      await profileRepo.create(older);
      await profileRepo.setActive('child_active');

      await bitsBox.put('bio_insect_ant_001', makeBit('bio_insect_ant_001'));
      await bitsBox.put(
        'cus_pet_cat_001',
        makeBit('cus_pet_cat_001', source: BitSource.custom),
      );

      // Ghi qua ProgressRepository thật + các mốc phase Doman.
      await progressRepo.recordView('child_active', 'bio_insect_ant_001');
      await progressRepo.setIntelligenceLevel(
        'child_active',
        'bio_insect_ant_001',
        3,
      );
      final lastViewedLearning = DateTime(2026, 12, 9, 8, 0);
      await progressBox.put(
        'child_active_cus_pet_cat_001',
        ChildBitProgress(
          childId: 'child_active',
          bitId: 'cus_pet_cat_001',
          viewCount: 15,
          lastViewedAt: lastViewedLearning,
          currentIntelligenceProgramLevel: 2,
        ),
      );
      final retiredAt = DateTime(2026, 12, 8, 14, 0);
      await progressBox.put(
        'child_active_bit_retired',
        ChildBitProgress(
          childId: 'child_active',
          bitId: 'bit_retired',
          viewCount: 30,
          retiredAt: retiredAt,
          lastViewedAt: retiredAt,
        ),
      );
      // Tiến độ của hồ sơ khác cũng phải được backup, không bị lọc mất.
      await progressBox.put(
        'child_older_bit_other',
        ChildBitProgress(
          childId: 'child_older',
          bitId: 'bit_other',
          viewCount: 27,
          lastViewedAt: DateTime(2026, 12, 7, 19, 0),
        ),
      );

      // Settings thật của app (P1-9 / P1-10 / seed / SETT-037 tương lai).
      await settingsBox.put('starter_pack_version', 17);
      await settingsBox.put('reminders_enabled', false);
      await settingsBox.put('reminder_slots', <int>[19, 8, 14]);
      await settingsBox.put('reminder_slots_insects', <int>[7, 13, 18]);
      await settingsBox.put('sessions_child_active_2026-12-11', 2);
      final skipUntil = DateTime(2026, 12, 11, 9, 30);
      await settingsBox.put('skip_until_child_active', skipUntil);
      await settingsBox.put('card_display_ms', 900);
      await settingsBox.put('sound_enabled', false);

      final json = service.exportToJson();
      final data = decode(json);

      // Metadata & version.
      expect(data['schemaVersion'], BackupService.currentSchemaVersion);
      expect(data['schemaVersion'], isA<int>());
      expect(data['app'], 'microview');
      expect(data['exportedAt'], '2026-12-11T07:15:30.000Z');
      expect(DateTime.parse(data['exportedAt'] as String), fixedNow);
      expect(data['activeProfileId'], 'child_active');

      // child = hồ sơ active, đủ 11 field model + DateTime round-trip.
      final child = (data['child'] as Map).cast<String, dynamic>();
      expect(child.keys, hasLength(11));
      expect(child['id'], 'child_active');
      expect(child['name'], 'Bé Đang Học');
      expect(child['avatarEmoji'], '👧');
      expect(child['activeCategoryIds'], ['insects', 'mammals']);
      expect(child['totalBitsLearned'], 2);
      expect(child['currentStreakDays'], 4);
      expect(child['sessionSpeedMs'], 950);
      expect(child['cardsPerSession'], 12);
      expect(DateTime.parse(child['birthDate'] as String), active.birthDate);
      expect(DateTime.parse(child['createdAt'] as String), active.createdAt);
      expect(
        DateTime.parse(child['lastSessionAt'] as String),
        active.lastSessionAt,
      );

      // profiles: cả 2 hồ sơ, sắp theo createdAt (older trước dù put sau cùng).
      final profiles = decodeList(data['profiles']);
      expect(profiles.map((p) => p['id']), ['child_older', 'child_active']);

      // progress: đủ cả 4 bản ghi, sắp theo (childId, bitId), đủ 6 field + phase.
      final progress = decodeList(data['progress']);
      expect(progress, hasLength(4));
      expect(
        progress.map((p) => '${p['childId']}/${p['bitId']}'),
        [
          'child_active/bio_insect_ant_001',
          'child_active/bit_retired',
          'child_active/cus_pet_cat_001',
          'child_older/bit_other',
        ],
      );
      final ant = progress[0];
      expect(ant['key'], 'child_active_bio_insect_ant_001');
      expect(ant['viewCount'], 1);
      expect(ant['currentIntelligenceProgramLevel'], 3);
      expect(ant['retiredAt'], isNull);
      expect(ant['lastViewedAt'], isA<String>());
      expect(ant['phase'], BitPhase.newBit.name);
      expect(ant['bitNameVi'], 'Kiến đen');
      expect(ant['realmId'], 'biology');
      expect(ant['categoryId'], 'insects');

      expect(progress[1]['phase'], BitPhase.archived.name);
      expect(
        DateTime.parse(progress[1]['retiredAt'] as String),
        retiredAt,
      );
      // Bit đã gỡ khỏi bitsBox vẫn giữ nguyên tiến độ, không có bitNameVi.
      expect(progress[1].containsKey('bitNameVi'), isFalse);
      expect(progress[2]['phase'], BitPhase.learning.name);
      expect(
        DateTime.parse(progress[2]['lastViewedAt'] as String),
        lastViewedLearning,
      );
      expect(progress[2]['bitNameVi'], 'Con vật của bé');
      expect(progress[3]['phase'], BitPhase.retiring.name);

      // settings: mọi key JSON-safe, DateTime → ISO-8601, key sắp A→Z.
      final settings = (data['settings'] as Map).cast<String, dynamic>();
      expect(settings['active_profile_id'], 'child_active');
      expect(settings['starter_pack_version'], 17);
      expect(settings['reminders_enabled'], false);
      expect(settings['reminder_slots'], [19, 8, 14]);
      expect(settings['reminder_slots_insects'], [7, 13, 18]);
      expect(settings['sessions_child_active_2026-12-11'], 2);
      expect(
        DateTime.parse(settings['skip_until_child_active'] as String),
        skipUntil,
      );
      expect(settings['card_display_ms'], 900);
      expect(settings['sound_enabled'], false);
      final sortedKeys = settings.keys.toList()..sort();
      expect(settings.keys.toList(), sortedKeys);

      // customBits: CHỈ bit custom, giữ nguyên 3 tầng facts.
      final customBits = decodeList(data['customBits']);
      expect(customBits, hasLength(1));
      expect(customBits.single['id'], 'cus_pet_cat_001');
      expect(customBits.single['source'], 'custom');
      final programs = decodeList(customBits.single['intelligencePrograms']);
      expect(programs, hasLength(3));
      expect(programs.first['level'], 1);
      expect(programs.first['isUnlocked'], isTrue);
      expect(programs[1]['isUnlocked'], isFalse);

      // summary khớp dữ liệu thật.
      final summary = (data['summary'] as Map).cast<String, dynamic>();
      expect(summary['isEmpty'], isFalse);
      expect(summary['profileCount'], 2);
      expect(summary['progressCount'], 4);
      expect(summary['customBitCount'], 1);
      expect(summary['totalViewCount'], 1 + 30 + 15 + 27);
      expect(summary['settingsCount'], settings.length);
      expect(summary['skippedRecords'], 0);
    });

    test('ngưỡng phase khớp BitLifecycleService (10🌱/11📖/25📖/26🎓/31+✅)',
        () async {
      const viewCounts = <int>[10, 11, 25, 26, 31];
      for (var i = 0; i < viewCounts.length; i++) {
        await progressBox.put(
          'c_bit_$i',
          ChildBitProgress(
            childId: 'c',
            bitId: 'bit_$i',
            viewCount: viewCounts[i],
            lastViewedAt: DateTime(2026, 12, 10),
          ),
        );
      }
      final progress = decodeList(service.buildBackup()['progress']);
      expect(
        progress.map((p) => p['phase']),
        ['newBit', 'learning', 'learning', 'retiring', 'archived'],
      );
    });

    test('pretty:false tương đương pretty:true; hai lần xuất cùng clock giống hệt nhau',
        () async {
      await settingsBox.put('z_key', 1);
      await settingsBox.put('a_key', <String, Object?>{'b': 2, 'a': true});
      final pretty = service.exportToJson();
      final compact = service.exportToJson(pretty: false);
      expect(pretty, contains('\n'));
      expect(compact, isNot(contains('\n')));
      expect(decode(compact), decode(pretty));
      expect(service.exportToJson(), pretty);
      final mapKeys = ((decode(pretty)['settings'] as Map)['a_key'] as Map)
          .keys
          .toList();
      expect(mapKeys, ['a', 'b']);
    });
  });

  group('Box rỗng / thiếu dữ liệu → JSON hợp lệ, KHÔNG crash', () {
    test('tất cả box rỗng: schemaVersion có mặt, child null, mảng/map rỗng', () {
      final data = decode(service.exportToJson());
      expect(data['schemaVersion'], 1);
      expect(DateTime.tryParse(data['exportedAt'] as String), isNotNull);
      expect(data['activeProfileId'], isNull);
      expect(data['child'], isNull);
      expect(data['profiles'], isEmpty);
      expect(data['progress'], isEmpty);
      expect(data['settings'], isEmpty);
      expect(data['customBits'], isEmpty);
      final summary = (data['summary'] as Map).cast<String, dynamic>();
      expect(summary['isEmpty'], isTrue);
      expect(summary['profileCount'], 0);
      expect(summary['progressCount'], 0);
      expect(summary['totalViewCount'], 0);
    });

    test('clock mặc định (không tiêm now) vẫn sinh exportedAt hợp lệ', () {
      final before = DateTime.now().toUtc().subtract(const Duration(seconds: 5));
      final data = decode(BackupService().exportToJson());
      final exportedAt = DateTime.parse(data['exportedAt'] as String);
      expect(data['schemaVersion'], 1);
      expect(exportedAt.isAfter(before), isTrue);
    });

    test('box tiêm vào đã đóng / bitsBox đóng → bỏ qua êm, vẫn xuất phần còn lại',
        () async {
      await profilesBox.put(
        'p1',
        makeProfile('p1', createdAt: DateTime(2026, 1, 1)),
      );
      await progressBox.put(
        'p1_b1',
        ChildBitProgress(
          childId: 'p1',
          bitId: 'b1',
          viewCount: 3,
          lastViewedAt: DateTime(2026, 12, 10),
        ),
      );

      final closedProfiles = await Hive.openBox<ChildProfile>('tmp_closed_p');
      final closedSettings = await Hive.openBox<dynamic>('tmp_closed_s');
      final closedBits = await Hive.openBox<Bit>('tmp_closed_b');
      await closedProfiles.close();
      await closedSettings.close();
      await closedBits.close();
      addTearDown(() async {
        await Hive.deleteBoxFromDisk('tmp_closed_p');
        await Hive.deleteBoxFromDisk('tmp_closed_s');
        await Hive.deleteBoxFromDisk('tmp_closed_b');
      });

      final allClosed = BackupService(
        profilesBox: closedProfiles,
        settingsBox: closedSettings,
        now: () => fixedNow,
      );
      final emptyData = decode(allClosed.exportToJson());
      expect(emptyData['schemaVersion'], 1);
      expect(emptyData['child'], isNull);
      // progressBox mặc định vẫn mở → vẫn xuất được tiến độ.
      expect(decodeList(emptyData['progress']), hasLength(1));

      final withoutBits = BackupService(bitsBox: closedBits, now: () => fixedNow);
      final data = decode(withoutBits.exportToJson());
      expect(data['customBits'], isEmpty);
      final only = decodeList(data['progress']).single;
      expect(only['viewCount'], 3);
      expect(only.containsKey('bitNameVi'), isFalse);
    });

    test('active_profile_id thiếu hoặc trỏ id hỏng → fallback hồ sơ đầu tiên (AC-48)',
        () async {
      final first = makeProfile('first', createdAt: DateTime(2026, 1, 1));
      final second = makeProfile(
        'second',
        createdAt: DateTime(2026, 2, 1),
        name: 'Bé Hai',
      );
      await profilesBox.put('second', second);
      await profilesBox.put('first', first);

      var data = decode(service.exportToJson());
      expect(data['activeProfileId'], isNull);
      expect((data['child'] as Map)['id'], 'first');

      await settingsBox.put('active_profile_id', 'id_khong_con_ton_tai');
      data = decode(service.exportToJson());
      expect(data['activeProfileId'], 'id_khong_con_ton_tai');
      expect((data['child'] as Map)['id'], 'first');
      expect(decodeList(data['profiles']), hasLength(2));
    });

    test('settings có NaN/Infinity/Enum/nested + object lạ không làm hỏng JSON',
        () async {
      await settingsBox.put('nan', double.nan);
      await settingsBox.put('inf', double.infinity);
      await settingsBox.put('neg_inf', double.negativeInfinity);
      await settingsBox.put('pi', 3.14);
      await settingsBox.put('phase_enum', BitPhase.learning);
      await settingsBox.put('null_value', null);
      await settingsBox.put('unsupported', const _OpaqueSetting('blob'));
      await settingsBox.put('nested', <Object?>[
        DateTime(2026, 12, 11, 8),
        <Object?, Object?>{2: 'hai', 'mot': <int>[1, 2]},
        const _OpaqueSetting('trong-list'),
      ]);

      final data = decode(service.exportToJson());
      final settings = (data['settings'] as Map).cast<String, dynamic>();
      expect(settings['nan'], 'NaN');
      expect(settings['inf'], 'Infinity');
      expect(settings['neg_inf'], '-Infinity');
      expect(settings['pi'], 3.14);
      expect(settings['phase_enum'], 'learning');
      expect(settings.containsKey('null_value'), isTrue);
      expect(settings['null_value'], isNull);
      expect(settings.containsKey('unsupported'), isFalse);
      expect(settings['nested'], [
        DateTime(2026, 12, 11, 8).toIso8601String(),
        {'2': 'hai', 'mot': [1, 2]},
      ]);
      final summary = (data['summary'] as Map).cast<String, dynamic>();
      expect(summary['skippedRecords'], 1);
    });
  });

  group('Tên file & ghi file tạm', () {
    test('buildFileName & sanitizeFileName an toàn, chống ../ và ký tự lạ', () {
      expect(
        BackupService.buildFileName(DateTime(2026, 12, 11, 7, 5, 9)),
        'microview_backup_20261211_070509.json',
      );
      expect(
        BackupService.sanitizeFileName('../../ban sao bé.json'),
        'ban_sao_b_.json',
      );
      expect(
        BackupService.sanitizeFileName(r'..\..\\backup.JSON'),
        'backup.JSON',
      );
      expect(BackupService.sanitizeFileName('...'), isEmpty);
      expect(BackupService.sanitizeFileName(''), isEmpty);
    });

    test('exportToTempFile mặc định ghi file thật trên VM, đọc lại parse đúng',
        () async {
      await profilesBox.put(
        'bé_1',
        makeProfile('bé_1', createdAt: DateTime(2026, 1, 1), name: 'Bé Ánh 🌟'),
      );
      await settingsBox.put('active_profile_id', 'bé_1');

      final result = await service.exportToTempFile();
      expect(result.fileName, 'microview_backup_20261211_071530.json');
      expect(result.isSavedToFile, isTrue);
      final path = result.filePath!;
      addTearDown(() async {
        final file = File(path);
        if (await file.exists()) await file.delete();
      });

      expect(File(path).parent.path.endsWith(kBackupTempSubdirectory), isTrue);
      final onDisk = await File(path).readAsString(encoding: utf8);
      expect(onDisk, result.json);
      expect(decode(onDisk)['child'], decode(result.json)['child']);
      expect((decode(onDisk)['child'] as Map)['name'], 'Bé Ánh 🌟');
      // UTF-8 nhiều byte (tiếng Việt + emoji) ⇒ sizeInBytes > số ký tự.
      expect(result.sizeInBytes, utf8.encode(result.json).length);
      expect(result.sizeInBytes, greaterThan(result.json.length));
      expect(result.data['schemaVersion'], 1);
    });

    test('box rỗng vẫn ghi file tạm hợp lệ qua writer tiêm vào', () async {
      String? writtenName;
      String? writtenJson;
      final inMemory = BackupService(
        now: () => fixedNow,
        fileWriter: (name, contents) async {
          writtenName = name;
          writtenJson = contents;
          return '/fake/$name';
        },
      );
      final result = await inMemory.exportToTempFile(
        fileName: 'trống',
        pretty: false,
      );
      expect(result.fileName, 'tr_ng.json');
      expect(writtenName, 'tr_ng.json');
      expect(result.filePath, '/fake/tr_ng.json');
      expect(writtenJson, result.json);
      expect(decode(result.json)['schemaVersion'], 1);
      expect((decode(result.json)['summary'] as Map)['isEmpty'], isTrue);
    });

    test('writer trả null hoặc ném lỗi I/O → vẫn trả JSON đầy đủ, không crash',
        () async {
      await settingsBox.put('starter_pack_version', 17);

      final unsupported = BackupService(
        now: () => fixedNow,
        fileWriter: (_, __) async => null,
      );
      final r1 = await unsupported.exportToTempFile();
      expect(r1.isSavedToFile, isFalse);
      expect(r1.filePath, isNull);
      expect((decode(r1.json)['settings'] as Map)['starter_pack_version'], 17);

      final failing = BackupService(
        now: () => fixedNow,
        fileWriter: (_, __) async =>
            throw const FileSystemException('Hết dung lượng'),
      );
      final r2 = await failing.exportToTempFile(fileName: '...');
      expect(r2.isSavedToFile, isFalse);
      expect(r2.fileName, 'microview_backup_20261211_071530.json');
      expect(decode(r2.json)['schemaVersion'], 1);
    });

    test('writeBackupToDirectory: ghi thật vào thư mục chỉ định + chặn path traversal',
        () async {
      final target = await hiveDir.createTemp('backup_out_');
      addTearDown(() async {
        if (await target.exists()) await target.delete(recursive: true);
      });
      final nested = Directory('${target.path}${Platform.pathSeparator}sub');

      final path = await writeBackupToDirectory(
        nested,
        '../../escape.json',
        '{"schemaVersion":1}',
      );
      expect(path, isNotNull);
      expect(File(path!).parent.path, nested.path);
      expect(await File('${target.path}/escape.json').exists(), isFalse);
      expect(decode(await File(path).readAsString())['schemaVersion'], 1);

      expect(await writeBackupToDirectory(nested, '..', '{}'), isNull);
      expect(await writeBackupToDirectory(nested, '   ', '{}'), isNull);
    });
  });
}
