import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:microview/core/database/hive_setup.dart';
import 'package:microview/data/models/bit.dart';
import 'package:microview/data/models/child_bit_progress.dart';
import 'package:microview/data/models/child_profile.dart';
import 'package:microview/data/models/intelligence_program.dart';
import 'package:microview/domain/intelligence_edit_service.dart';
import 'package:microview/presentation/screens/intelligence/intelligence_edit_sheet.dart';

/// Widget test cho `IntelligenceEditSheet` (AC-25 / INTE-051).
void main() {
  late Directory tempDir;

  setUpAll(() async {
    tempDir = await Directory.systemTemp.createTemp('microview_intel_edit_sheet');
    Hive.init(tempDir.path);
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(IntelligenceProgramAdapter());
    }
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(BitAdapter());
    }
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(ChildBitProgressAdapter());
    }
    if (!Hive.isAdapterRegistered(3)) {
      Hive.registerAdapter(ChildProfileAdapter());
    }
    if (!Hive.isAdapterRegistered(4)) {
      Hive.registerAdapter(BitSourceAdapter());
    }
    if (!Hive.isAdapterRegistered(5)) {
      Hive.registerAdapter(BitPhaseAdapter());
    }
    await Hive.openBox<Bit>(HiveSetup.bitsBox, bytes: Uint8List(0));
    await Hive.openBox<ChildBitProgress>(HiveSetup.progressBox,
        bytes: Uint8List(0));
    await Hive.openBox<ChildProfile>(HiveSetup.profilesBox,
        bytes: Uint8List(0));
    await Hive.openBox(HiveSetup.settingsBox, bytes: Uint8List(0));
  });

  setUp(() async {
    await Hive.box<Bit>(HiveSetup.bitsBox).clear();
    await Hive.box<Bit>(HiveSetup.bitsBox).put('ant', makeBit());
  });

  tearDownAll(() async {
    try {
      await Hive.close();
      await tempDir.delete(recursive: true);
    } catch (_) {
      // Bỏ qua lỗi dọn dẹp trong môi trường test.
    }
  });

  /// Màn host: nút mở sheet, kết quả đẩy vào `results`.
  Future<void> pumpHost(WidgetTester tester, List<bool?> results) async {
    final bit = Hive.box<Bit>(HiveSetup.bitsBox).get('ant')!;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => Center(
              child: ElevatedButton(
                key: const Key('open'),
                onPressed: () async {
                  final saved = await showIntelligenceEditSheet(
                    context,
                    bit: bit,
                    service: IntelligenceEditService(),
                  );
                  results.add(saved);
                },
                child: const Text('Mở'),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.byKey(const Key('open')));
    await tester.pumpAndSettle();
  }

  String fieldText(WidgetTester tester, int level) {
    final field = tester.widget<TextField>(
      find.byKey(Key('intel-edit-field-$level')),
    );
    return field.controller!.text;
  }

  testWidgets('mở sheet: hiển thị tên Bit và một ô cho mỗi level', (tester) async {
    await pumpHost(tester, []);

    expect(find.text('Sửa dữ kiện: Con kiến'), findsOneWidget);
    for (var level = 1; level <= 5; level++) {
      expect(find.byKey(Key('intel-edit-field-$level')), findsOneWidget);
    }
    expect(fieldText(tester, 1), 'Sự thật 1 của Con kiến.');
    expect(fieldText(tester, 5), 'Sự thật 5 của Con kiến.');
  });

  testWidgets('sửa fact rồi Lưu: đóng sheet với true và Hive đọc lại đúng',
      (tester) async {
    final results = <bool?>[];
    await pumpHost(tester, results);

    await tester.enterText(
        find.byKey(const Key('intel-edit-field-3')), 'Kiến có sáu chân.');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('intel-edit-save')));
    await tester.pumpAndSettle();

    expect(results, [true]);
    expect(find.byKey(const Key('intel-edit-field-3')), findsNothing);

    final bit = Hive.box<Bit>(HiveSetup.bitsBox).get('ant')!;
    expect(bit.intelligencePrograms[2].fact, 'Kiến có sáu chân.');
    expect(bit.intelligencePrograms[0].fact, 'Sự thật 1 của Con kiến.');
    expect(bit.intelligencePrograms[4].fact, 'Sự thật 5 của Con kiến.');
  });

  testWidgets('fact rỗng: báo lỗi, nút Lưu bị khóa, không ghi Hive',
      (tester) async {
    final results = <bool?>[];
    await pumpHost(tester, results);

    await tester.enterText(find.byKey(const Key('intel-edit-field-2')), '   ');
    await tester.pumpAndSettle();

    expect(find.text('Dữ kiện không được để trống'), findsOneWidget);
    final save = tester.widget<FilledButton>(
        find.byKey(const Key('intel-edit-save')));
    expect(save.onPressed, isNull);

    await tester.tap(find.byKey(const Key('intel-edit-save')));
    await tester.pumpAndSettle();

    expect(results, isEmpty);
    final bit = Hive.box<Bit>(HiveSetup.bitsBox).get('ant')!;
    expect(bit.intelligencePrograms[1].fact, 'Sự thật 2 của Con kiến.');
  });

  testWidgets('Hủy: đóng sheet với false, không ghi Hive', (tester) async {
    final results = <bool?>[];
    await pumpHost(tester, results);

    await tester.enterText(
        find.byKey(const Key('intel-edit-field-1')), 'Sẽ không lưu');
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('intel-edit-cancel')));
    await tester.pumpAndSettle();

    expect(results, [false]);
    final bit = Hive.box<Bit>(HiveSetup.bitsBox).get('ant')!;
    expect(bit.intelligencePrograms[0].fact, 'Sự thật 1 của Con kiến.');
  });
}

Bit makeBit({String id = 'ant', int factCount = 5}) {
  return Bit(
    id: id,
    realmId: 'biology',
    categoryId: 'insects',
    nameVi: 'Con kiến',
    nameEn: 'Ant',
    imagePath: 'assets/bits/biology/insects/bio_insect_ant_001.webp',
    audioPathVi: 'assets/audio/ant.mp3',
    intelligencePrograms: List<IntelligenceProgram>.generate(
      factCount,
      (i) => IntelligenceProgram(
        level: i + 1,
        fact: 'Sự thật ${i + 1} của Con kiến.',
        isUnlocked: i == 0,
      ),
    ),
    source: BitSource.custom,
    createdAt: DateTime(2026, 1, 1),
  );
}
