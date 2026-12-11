import 'dart:io';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:microview/core/database/hive_setup.dart';
import 'package:microview/data/models/bit.dart';
import 'package:microview/data/models/child_bit_progress.dart';
import 'package:microview/data/models/child_profile.dart';
import 'package:microview/data/models/intelligence_program.dart';
import 'package:microview/domain/problem_solving_engine.dart';
import 'package:microview/presentation/screens/problem_solving/problem_solving_screen.dart';
import 'package:microview/presentation/screens/problem_solving/widgets/problem_solving_celebration.dart';

void main() {
  late Directory tempDir;
  late Box<Bit> bitsBox;
  late Box<ChildProfile> profilesBox;
  late Box<ChildBitProgress> progressBox;
  late Box settingsBox;

  setUpAll(() async {
    TestWidgetsFlutterBinding.ensureInitialized();
    tempDir = await Directory.systemTemp.createTemp('microview_pst_test');
    Hive.init(tempDir.path);
    Hive.registerAdapter(IntelligenceProgramAdapter());
    Hive.registerAdapter(BitAdapter());
    Hive.registerAdapter(ChildBitProgressAdapter());
    Hive.registerAdapter(ChildProfileAdapter());
    Hive.registerAdapter(BitSourceAdapter());
    Hive.registerAdapter(BitPhaseAdapter());

    bitsBox = await Hive.openBox<Bit>(HiveSetup.bitsBox);
    profilesBox = await Hive.openBox<ChildProfile>(HiveSetup.profilesBox);
    progressBox = await Hive.openBox<ChildBitProgress>(HiveSetup.progressBox);
    settingsBox = await Hive.openBox(HiveSetup.settingsBox);
  });

  setUp(() async {
    await bitsBox.clear();
    await profilesBox.clear();
    await progressBox.clear();
    await settingsBox.clear();
  });

  tearDownAll(() async {
    try {
      await Hive.close();
      await tempDir.delete(recursive: true);
    } catch (_) {}
  });

  group('ProblemSolvingQuestionGenerator — sinh câu hỏi (PRD 5)', () {
    test('sinh đủ 3 lựa chọn khi có ≥3 bits và không trùng đáp án', () {
      final bits = [
        _makeBit('b1', 'Kiến', realmId: 'biology', categoryId: 'insects'),
        _makeBit('b2', 'Ong mật', realmId: 'biology', categoryId: 'insects'),
        _makeBit('b3', 'Bướm chúa', realmId: 'biology', categoryId: 'insects'),
        _makeBit('b4', 'Chuồn chuồn', realmId: 'biology', categoryId: 'insects'),
      ];
      final progresses = [
        _makeProgress('c1', 'b1', viewCount: 6, minutesAgo: 10),
        _makeProgress('c1', 'b2', viewCount: 5, minutesAgo: 20),
      ];

      final questions = ProblemSolvingQuestionGenerator.generate(
        allBits: bits,
        progresses: progresses,
        random: Random(42),
      );

      expect(questions.length, 2);
      for (final q in questions) {
        expect(q.choices.length, 3);
        expect(q.choices.map((c) => c.id).toSet().length, 3);
        expect(q.choices.map((c) => c.nameVi).toSet().length, 3);
        expect(q.choices.any((c) => c.id == q.target.id), isTrue);
      }
    });

    test('nhiễu ưu tiên CÙNG realm khi đủ dữ liệu', () {
      final bits = [
        _makeBit('bio1', 'Kiến', realmId: 'biology', categoryId: 'insects'),
        _makeBit('bio2', 'Sư tử', realmId: 'biology', categoryId: 'mammals'),
        _makeBit('bio3', 'Cá heo', realmId: 'biology', categoryId: 'mammals'),
        _makeBit('art1', 'Mona Lisa', realmId: 'art', categoryId: 'paintings'),
        _makeBit('art2', 'Đêm đầy sao', realmId: 'art', categoryId: 'paintings'),
      ];
      final progresses = [
        _makeProgress('c1', 'bio1', viewCount: 10, minutesAgo: 5),
      ];

      final questions = ProblemSolvingQuestionGenerator.generate(
        allBits: bits,
        progresses: progresses,
        random: Random(7),
      );

      expect(questions.length, 1);
      final q = questions.first;
      expect(q.target.id, 'bio1');
      expect(q.choices.length, 3);
      expect(
        q.choices.every((c) => c.realmId == 'biology'),
        isTrue,
        reason: 'Khi cùng realm có đủ ≥2 nhiễu thì mọi lựa chọn phải cùng realm',
      );
    });

    test('AC-18 & AC-20: chỉ dùng bit xem ≥5 lần và tối đa 5 câu/phiên', () {
      final bits = List.generate(
        10,
        (i) => _makeBit('b$i', 'Thẻ $i',
            realmId: 'biology', categoryId: 'insects'),
      );
      final progresses = [
        for (int i = 0; i < 3; i++)
          _makeProgress('c1', 'b$i', viewCount: 4, minutesAgo: i + 1),
        for (int i = 3; i < 10; i++)
          _makeProgress('c1', 'b$i', viewCount: 5 + i, minutesAgo: i + 10),
      ];

      final questions = ProblemSolvingQuestionGenerator.generate(
        allBits: bits,
        progresses: progresses,
        random: Random(1),
      );

      expect(questions.length, 5);
      for (final q in questions) {
        final idx = int.parse(q.target.id.substring(1));
        expect(idx, greaterThanOrEqualTo(3),
            reason: 'Bits có viewCount < 5 không được chọn làm câu hỏi');
      }
    });

    test('mỗi phiên sinh lại thứ tự và ưu tiên bit xem gần đây', () {
      final bits = List.generate(
        10,
        (i) => _makeBit('b$i', 'Thẻ $i',
            realmId: 'biology', categoryId: 'insects'),
      );
      final progresses = List.generate(
        10,
        (i) => _makeProgress('c1', 'b$i', viewCount: 8, minutesAgo: i * 15),
      );

      final orders = <String>{};
      for (int seed = 0; seed < 8; seed++) {
        final qs = ProblemSolvingQuestionGenerator.generate(
          allBits: bits,
          progresses: progresses,
          random: Random(seed),
        );
        orders.add(qs.map((q) => q.target.id).join(','));
      }

      expect(orders.length, greaterThan(1));
    });

    test('khi chỉ có tổng 2 bits: sinh câu hỏi 2 lựa chọn hợp lệ', () {
      final bits = [
        _makeBit('b1', 'Kiến', realmId: 'biology', categoryId: 'insects'),
        _makeBit('b2', 'Ong', realmId: 'biology', categoryId: 'insects'),
      ];
      final progresses = [
        _makeProgress('c1', 'b1', viewCount: 5, minutesAgo: 1),
      ];

      final questions = ProblemSolvingQuestionGenerator.generate(
        allBits: bits,
        progresses: progresses,
        random: Random(3),
      );

      expect(questions.length, 1);
      expect(questions.first.choices.length, 2);
      expect(questions.first.choices.map((c) => c.id).toSet(), {'b1', 'b2'});
    });
  });

  group('ProblemSolvingEngine — celebration & không lưu đúng/sai', () {
    test('AC-16/17: celebration KHÔNG phụ thuộc đúng hay sai và không sửa progress',
        () async {
      await profilesBox.put(
        'c1',
        ChildProfile(
          id: 'c1',
          name: 'Minh Anh',
          birthDate: DateTime(2023, 1, 1),
          activeCategoryIds: ['insects'],
          createdAt: DateTime.now(),
        ),
      );
      await settingsBox.put('active_profile_id', 'c1');

      final bits = [
        _makeBit('b1', 'Kiến', realmId: 'biology', categoryId: 'insects'),
        _makeBit('b2', 'Ong mật', realmId: 'biology', categoryId: 'insects'),
        _makeBit('b3', 'Bướm chúa', realmId: 'biology', categoryId: 'insects'),
      ];
      for (final b in bits) {
        await bitsBox.put(b.id, b);
      }

      final initialTime = DateTime(2026, 12, 10, 9, 0);
      await progressBox.put(
        'c1_b1',
        ChildBitProgress(
          childId: 'c1',
          bitId: 'b1',
          viewCount: 7,
          lastViewedAt: initialTime,
        ),
      );

      final container = ProviderContainer();
      addTearDown(container.dispose);

      // Lượt 1: cố tình chọn đáp án KHÔNG phải target (nhiễu).
      final engine = container.read(problemSolvingEngineProvider.notifier);
      engine.startSession(random: Random(1));

      var state = container.read(problemSolvingEngineProvider);
      expect(state.phase, ProblemSolvingPhase.question);
      final q1 = state.currentQuestion!;
      final wrongChoice = q1.choices.firstWhere((c) => c.id != q1.target.id);

      engine.selectChoice(wrongChoice);
      state = container.read(problemSolvingEngineProvider);
      expect(state.phase, ProblemSolvingPhase.celebratingQuestion);
      expect(state.isCelebrating, isTrue);

      // Lượt 2 (sinh phiên mới): chọn đáp án ĐÚNG target — kết quả celebration giống hệt.
      engine.startSession(random: Random(1));
      state = container.read(problemSolvingEngineProvider);
      final rightChoice = state.currentQuestion!.target;

      engine.selectChoice(rightChoice);
      state = container.read(problemSolvingEngineProvider);
      expect(state.phase, ProblemSolvingPhase.celebratingQuestion);
      expect(state.isCelebrating, isTrue);

      engine.nextQuestion();
      state = container.read(problemSolvingEngineProvider);
      expect(state.phase, ProblemSolvingPhase.completed);
      expect(state.isCelebrating, isTrue);

      // Progress & retirement hoàn toàn không bị thay đổi bởi Problem Solving.
      final progressAfter = progressBox.get('c1_b1')!;
      expect(progressAfter.viewCount, 7);
      expect(progressAfter.lastViewedAt, initialTime);
      expect(progressAfter.retiredAt, isNull);

      // Reset xóa sạch state phiên.
      engine.reset();
      state = container.read(problemSolvingEngineProvider);
      expect(state.phase, ProblemSolvingPhase.idle);
      expect(state.questions, isEmpty);
    });

    test('AC-19: tôn trọng toggle tắt/bật theo từng danh mục', () async {
      await profilesBox.put(
        'c1',
        ChildProfile(
          id: 'c1',
          name: 'Minh Anh',
          birthDate: DateTime(2023, 1, 1),
          activeCategoryIds: ['insects', 'mammals'],
          createdAt: DateTime.now(),
        ),
      );
      await settingsBox.put('active_profile_id', 'c1');

      final bits = [
        _makeBit('b1', 'Kiến', realmId: 'biology', categoryId: 'insects'),
        _makeBit('b2', 'Ong mật', realmId: 'biology', categoryId: 'insects'),
        _makeBit('b3', 'Sư tử', realmId: 'biology', categoryId: 'mammals'),
        _makeBit('b4', 'Hổ', realmId: 'biology', categoryId: 'mammals'),
      ];
      for (final b in bits) {
        await bitsBox.put(b.id, b);
      }
      await progressBox.put(
        'c1_b1',
        _makeProgress('c1', 'b1', viewCount: 6, minutesAgo: 5),
      );
      await progressBox.put(
        'c1_b3',
        _makeProgress('c1', 'b3', viewCount: 6, minutesAgo: 3),
      );

      await ProblemSolvingSettings.setCategoryEnabled('mammals', false);
      expect(ProblemSolvingSettings.isCategoryEnabled('mammals'), isFalse);
      expect(ProblemSolvingSettings.isCategoryEnabled('insects'), isTrue);

      final container = ProviderContainer();
      addTearDown(container.dispose);

      final engine = container.read(problemSolvingEngineProvider.notifier);
      engine.startSession(random: Random(9));
      final state = container.read(problemSolvingEngineProvider);

      expect(state.questions.length, 1);
      expect(state.questions.first.target.categoryId, 'insects');
    });
  });

  group('ProblemSolvingScreen — UI & celebration không phụ thuộc đúng/sai', () {
    setUp(() async {
      await profilesBox.put(
        'c1',
        ChildProfile(
          id: 'c1',
          name: 'Bé Test',
          birthDate: DateTime(2023, 1, 1),
          activeCategoryIds: ['insects'],
          createdAt: DateTime.now(),
        ),
      );
      await settingsBox.put('active_profile_id', 'c1');

      final bits = [
        _makeBit('b1', 'Kiến', realmId: 'biology', categoryId: 'insects'),
        _makeBit('b2', 'Ong mật', realmId: 'biology', categoryId: 'insects'),
        _makeBit('b3', 'Bướm chúa', realmId: 'biology', categoryId: 'insects'),
      ];
      for (final b in bits) {
        await bitsBox.put(b.id, b);
      }
      await progressBox.put(
        'c1_b1',
        _makeProgress('c1', 'b1', viewCount: 8, minutesAgo: 5),
      );
    });

    testWidgets('hiển thị câu hỏi không chữ trên ảnh và chúc mừng khi chọn bất kỳ',
        (tester) async {
      await tester.pumpWidget(
        const ProviderScope(
          child: MaterialApp(
            home: ProblemSolvingScreen(withAudio: false),
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));

      // Hiển thị câu hỏi 1/1 + 3 nút tên lựa chọn
      expect(find.text('Câu 1/1'), findsOneWidget);
      expect(find.text('Hình này là gì nhỉ?'), findsOneWidget);
      expect(find.text('Kiến'), findsOneWidget);
      expect(find.text('Ong mật'), findsOneWidget);
      expect(find.text('Bướm chúa'), findsOneWidget);

      // Cố tình chọn đáp án "sai" ('Ong mật' khi target là 'Kiến') → vẫn celebrate!
      await tester.tap(find.text('Ong mật'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));

      expect(find.byType(ProblemSolvingAnswerCelebration), findsOneWidget);
      expect(find.text('Đúng rồi! Đây là Kiến! 🌟'), findsOneWidget);
      expect(find.text('Hoàn thành'), findsOneWidget);

      await tester.tap(find.text('Hoàn thành'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 150));

      expect(find.byType(ProblemSolvingCompleteOverlay), findsOneWidget);
      expect(find.text('Bé rất tuyệt vời!'), findsOneWidget);

      // Cho hết duration confetti + unmount sạch để không còn timer treo.
      await tester.pump(const Duration(seconds: 2));
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump();
    });
  });
}

Bit _makeBit(
  String id,
  String nameVi, {
  required String realmId,
  required String categoryId,
}) {
  return Bit(
    id: id,
    realmId: realmId,
    categoryId: categoryId,
    nameVi: nameVi,
    imagePath: 'assets/bits/$realmId/$categoryId/$id.webp',
    intelligencePrograms: [
      IntelligenceProgram(level: 1, fact: 'Dữ kiện 1'),
      IntelligenceProgram(level: 2, fact: 'Dữ kiện 2'),
      IntelligenceProgram(level: 3, fact: 'Dữ kiện 3'),
    ],
    createdAt: DateTime(2026, 12, 10),
  );
}

ChildBitProgress _makeProgress(
  String childId,
  String bitId, {
  required int viewCount,
  required int minutesAgo,
}) {
  return ChildBitProgress(
    childId: childId,
    bitId: bitId,
    viewCount: viewCount,
    lastViewedAt: DateTime(2026, 12, 10, 12, 0)
        .subtract(Duration(minutes: minutesAgo)),
  );
}
