import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:microview/core/database/hive_setup.dart';
import 'package:microview/core/providers/repository_providers.dart';
import 'package:microview/data/models/bit.dart';
import 'package:microview/data/models/child_bit_progress.dart';

/// Các hằng số cho Problem Solving Mode (PRD Section 5, AC-16…20).
class ProblemSolvingConstants {
  ProblemSolvingConstants._();

  /// AC-18: chỉ dùng Bits đã xem ≥5 lần (Mature/Retiring/Archived).
  static const int minViewsToQualify = 5;

  /// AC-20: tối đa 5 câu mỗi phiên (Doman: session ngắn).
  static const int maxQuestionsPerSession = 5;

  /// Số lựa chọn mục tiêu mỗi câu: 1 đáp án đúng + 2 nhiễu = 3 (range 2–3).
  static const int defaultChoiceCount = 3;
  static const int minChoiceCount = 2;
}

/// Một câu hỏi trong Problem Solving Mode: 1 ảnh đích + 2–3 lựa chọn tên.
class ProblemSolvingQuestion {
  final Bit target;
  final List<Bit> choices;

  const ProblemSolvingQuestion({
    required this.target,
    required this.choices,
  });

  bool isTarget(Bit choice) => choice.id == target.id;
}

/// Trạng thái phiên Problem Solving.
///
/// AC-16 & AC-17: hoàn toàn KHÔNG có trường điểm số, đúng/sai hay thống kê
/// đáp án; mọi trạng thái chỉ sống trong phiên hiện tại.
enum ProblemSolvingPhase {
  idle,
  empty,
  question,
  celebratingQuestion,
  completed,
}

class ProblemSolvingSessionState {
  final ProblemSolvingPhase phase;
  final List<ProblemSolvingQuestion> questions;
  final int currentIndex;
  final Bit? lastSelectedChoice;

  const ProblemSolvingSessionState({
    required this.phase,
    required this.questions,
    required this.currentIndex,
    this.lastSelectedChoice,
  });

  const ProblemSolvingSessionState.initial()
      : phase = ProblemSolvingPhase.idle,
        questions = const [],
        currentIndex = 0,
        lastSelectedChoice = null;

  int get totalQuestions => questions.length;

  ProblemSolvingQuestion? get currentQuestion =>
      (currentIndex >= 0 && currentIndex < questions.length)
          ? questions[currentIndex]
          : null;

  bool get isCelebrating =>
      phase == ProblemSolvingPhase.celebratingQuestion ||
      phase == ProblemSolvingPhase.completed;

  bool get isLastQuestion =>
      questions.isEmpty || currentIndex + 1 >= questions.length;
}

/// AC-19: Cài đặt bật/tắt Problem Solving Mode theo từng danh mục (mặc định bật).
class ProblemSolvingSettings {
  ProblemSolvingSettings._();

  static String categoryKey(String categoryId) =>
      'problem_solving_enabled_$categoryId';

  static bool isCategoryEnabled(String categoryId) {
    if (!Hive.isBoxOpen(HiveSetup.settingsBox)) return true;
    return Hive.box(HiveSetup.settingsBox)
            .get(categoryKey(categoryId), defaultValue: true) as bool? ??
        true;
  }

  static Future<void> setCategoryEnabled(
      String categoryId, bool enabled) async {
    if (!Hive.isBoxOpen(HiveSetup.settingsBox)) return;
    await Hive.box(HiveSetup.settingsBox).put(categoryKey(categoryId), enabled);
  }

  static Set<String> filterEnabledCategories(Iterable<String> categoryIds) {
    return categoryIds.where(isCategoryEnabled).toSet();
  }
}

/// Bộ sinh câu hỏi thuần (pure, dễ test đơn vị) cho Problem Solving Mode.
class ProblemSolvingQuestionGenerator {
  ProblemSolvingQuestionGenerator._();

  static List<ProblemSolvingQuestion> generate({
    required List<Bit> allBits,
    required List<ChildBitProgress> progresses,
    Set<String>? enabledCategoryIds,
    int maxQuestions = ProblemSolvingConstants.maxQuestionsPerSession,
    int choiceCount = ProblemSolvingConstants.defaultChoiceCount,
    int minViews = ProblemSolvingConstants.minViewsToQualify,
    int recentPoolMultiplier = 3,
    Random? random,
  }) {
    final rng = random ?? Random();
    final effectiveMaxQuestions = maxQuestions.clamp(
      1,
      ProblemSolvingConstants.maxQuestionsPerSession,
    );
    final effectiveChoiceCount = choiceCount.clamp(
      ProblemSolvingConstants.minChoiceCount,
      ProblemSolvingConstants.defaultChoiceCount,
    );

    // Khử trùng bit theo id.
    final uniqueBits = <Bit>[];
    final seenIds = <String>{};
    for (final bit in allBits) {
      if (seenIds.add(bit.id)) {
        uniqueBits.add(bit);
      }
    }
    if (uniqueBits.length < ProblemSolvingConstants.minChoiceCount) {
      return const [];
    }

    // Lập bản đồ progress mới nhất theo bitId.
    final progressByBitId = <String, ChildBitProgress>{};
    for (final progress in progresses) {
      final existing = progressByBitId[progress.bitId];
      if (existing == null ||
          progress.lastViewedAt.isAfter(existing.lastViewedAt)) {
        progressByBitId[progress.bitId] = progress;
      }
    }

    // AC-18 & AC-19: lọc bit đã xem ≥ minViews (mặc định 5) và danh mục bật.
    final eligible = <MapEntry<Bit, ChildBitProgress>>[];
    for (final bit in uniqueBits) {
      if (enabledCategoryIds != null &&
          !enabledCategoryIds.contains(bit.categoryId)) {
        continue;
      }
      final progress = progressByBitId[bit.id];
      if (progress != null && progress.viewCount >= minViews) {
        eligible.add(MapEntry(bit, progress));
      }
    }
    if (eligible.isEmpty) {
      return const [];
    }

    // Ưu tiên nhóm đã xem gần đây nhất (lastViewedAt giảm dần), rồi xáo trộn
    // trong nhóm gần đây để mỗi phiên sinh thứ tự/bộ câu hỏi khác nhau.
    eligible.sort(
      (a, b) => b.value.lastViewedAt.compareTo(a.value.lastViewedAt),
    );
    final recentWindowSize = min(
      eligible.length,
      max(effectiveMaxQuestions * recentPoolMultiplier, effectiveMaxQuestions),
    );
    final recentTargets =
        eligible.take(recentWindowSize).map((e) => e.key).toList()
          ..shuffle(rng);

    final selectedTargets = recentTargets.take(effectiveMaxQuestions).toList();
    final questions = <ProblemSolvingQuestion>[];

    for (final target in selectedTargets) {
      final distractors = _pickDistractors(
        target: target,
        allBits: uniqueBits,
        neededCount: min(effectiveChoiceCount, uniqueBits.length) - 1,
        random: rng,
      );
      if (distractors.isEmpty) continue;

      final choices = <Bit>[target, ...distractors]..shuffle(rng);
      questions.add(ProblemSolvingQuestion(
        target: target,
        choices: List<Bit>.unmodifiable(choices),
      ));
    }

    return List<ProblemSolvingQuestion>.unmodifiable(questions);
  }

  static List<Bit> _pickDistractors({
    required Bit target,
    required List<Bit> allBits,
    required int neededCount,
    required Random random,
  }) {
    if (neededCount <= 0) return const [];

    final sameCategory = <Bit>[];
    final sameRealmOtherCategory = <Bit>[];
    final otherRealms = <Bit>[];
    final usedNames = <String>{target.nameVi};

    for (final candidate in allBits) {
      if (candidate.id == target.id) continue;
      if (!usedNames.add(candidate.nameVi)) continue;

      if (candidate.realmId == target.realmId) {
        if (candidate.categoryId == target.categoryId) {
          sameCategory.add(candidate);
        } else {
          sameRealmOtherCategory.add(candidate);
        }
      } else {
        otherRealms.add(candidate);
      }
    }

    sameCategory.shuffle(random);
    sameRealmOtherCategory.shuffle(random);
    otherRealms.shuffle(random);

    final orderedPool = <Bit>[
      ...sameCategory,
      ...sameRealmOtherCategory,
      ...otherRealms,
    ];
    return orderedPool.take(neededCount).toList();
  }
}

/// Engine quản lý phiên Problem Solving (Riverpod StateNotifier).
///
/// Đọc dữ liệu từ các repository/provider hiện có (`bitRepositoryProvider`,
/// `progressRepositoryProvider`, `profileRepositoryProvider`), KHÔNG ghi hay sửa
/// bất kỳ tiến độ học/retirement/đúng-sai nào.
class ProblemSolvingEngine extends StateNotifier<ProblemSolvingSessionState> {
  final Ref _ref;

  ProblemSolvingEngine(this._ref)
      : super(const ProblemSolvingSessionState.initial());

  /// Khởi tạo phiên mới từ dữ liệu của trẻ hiện tại (hoặc `childId` chỉ định).
  void startSession({
    String? childId,
    Set<String>? enabledCategoryIds,
    int maxQuestions = ProblemSolvingConstants.maxQuestionsPerSession,
    Random? random,
  }) {
    final profileRepo = _ref.read(profileRepositoryProvider);
    final activeProfile =
        childId != null ? profileRepo.getById(childId) : profileRepo.getActive();
    final effectiveChildId = childId ?? activeProfile?.id;

    if (effectiveChildId == null) {
      state = const ProblemSolvingSessionState(
        phase: ProblemSolvingPhase.empty,
        questions: [],
        currentIndex: 0,
      );
      return;
    }

    final bitRepo = _ref.read(bitRepositoryProvider);
    final progressRepo = _ref.read(progressRepositoryProvider);
    final allBits = bitRepo.getAll();

    Set<String>? resolvedCategories = enabledCategoryIds;
    if (resolvedCategories == null) {
      final candidateCategories =
          activeProfile != null && activeProfile.activeCategoryIds.isNotEmpty
              ? activeProfile.activeCategoryIds
              : allBits.map((b) => b.categoryId).toSet();
      resolvedCategories =
          ProblemSolvingSettings.filterEnabledCategories(candidateCategories);
    }

    startWithData(
      bits: allBits,
      progresses: progressRepo.getAllByChild(effectiveChildId),
      enabledCategoryIds: resolvedCategories,
      maxQuestions: maxQuestions,
      random: random,
    );
  }

  /// Sinh phiên từ tập dữ liệu truyền trực tiếp (hữu ích cho test / preview).
  void startWithData({
    required List<Bit> bits,
    required List<ChildBitProgress> progresses,
    Set<String>? enabledCategoryIds,
    int maxQuestions = ProblemSolvingConstants.maxQuestionsPerSession,
    Random? random,
  }) {
    final questions = ProblemSolvingQuestionGenerator.generate(
      allBits: bits,
      progresses: progresses,
      enabledCategoryIds: enabledCategoryIds,
      maxQuestions: maxQuestions,
      random: random,
    );

    if (questions.isEmpty) {
      state = const ProblemSolvingSessionState(
        phase: ProblemSolvingPhase.empty,
        questions: [],
        currentIndex: 0,
      );
      return;
    }

    state = ProblemSolvingSessionState(
      phase: ProblemSolvingPhase.question,
      questions: questions,
      currentIndex: 0,
    );
  }

  /// Bé chạm một lựa chọn — celebration BẤT KỂ chọn gì (AC-16, AC-17).
  /// Không kiểm tra đúng/sai để phạt, không ghi DB, không đổi viewCount.
  void selectChoice(Bit choice) {
    if (state.phase != ProblemSolvingPhase.question ||
        state.currentQuestion == null) {
      return;
    }
    state = ProblemSolvingSessionState(
      phase: ProblemSolvingPhase.celebratingQuestion,
      questions: state.questions,
      currentIndex: state.currentIndex,
      lastSelectedChoice: choice,
    );
  }

  /// Chuyển sang câu kế tiếp hoặc kết thúc phiên (tối đa 5 câu).
  void nextQuestion() {
    if (state.phase != ProblemSolvingPhase.celebratingQuestion) return;

    final nextIndex = state.currentIndex + 1;
    if (nextIndex >= state.questions.length) {
      state = ProblemSolvingSessionState(
        phase: ProblemSolvingPhase.completed,
        questions: state.questions,
        currentIndex: state.questions.length,
      );
      return;
    }

    state = ProblemSolvingSessionState(
      phase: ProblemSolvingPhase.question,
      questions: state.questions,
      currentIndex: nextIndex,
    );
  }

  /// Xóa toàn bộ state phiên (không lưu bất kỳ dữ liệu đúng/sai nào ngoài phiên).
  void reset() {
    state = const ProblemSolvingSessionState.initial();
  }
}

final problemSolvingEngineProvider = StateNotifierProvider.autoDispose<
    ProblemSolvingEngine, ProblemSolvingSessionState>(
  (ref) => ProblemSolvingEngine(ref),
);
