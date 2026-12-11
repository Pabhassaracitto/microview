import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:microview/core/constants/app_colors.dart';
import 'package:microview/core/providers/repository_providers.dart';
import 'package:microview/data/models/bit.dart';
import 'package:microview/domain/audio_service.dart';
import 'package:microview/domain/problem_solving_engine.dart';
import 'package:microview/domain/tts_service.dart';
import 'package:microview/presentation/screens/home/category_labels.dart';
import 'package:microview/presentation/screens/problem_solving/widgets/problem_solving_celebration.dart';
import 'package:microview/presentation/screens/problem_solving/widgets/problem_solving_question_card.dart';

/// Màn hình Problem Solving Mode (PRD Section 5, AC-16…20):
/// - Hiển thị 1 ảnh Bit sạch (không chữ trên ảnh) + 2–3 lựa chọn tên.
/// - Celebration BẤT KỂ bé chọn đáp án nào, KHÔNG lưu đúng/sai.
/// - Tối đa 5 câu/phiên, chỉ dùng Bits đã xem ≥5 lần.
/// - Thành tiếng qua AudioService (ưu tiên MP3 ghi sẵn) + TtsService fallback.
class ProblemSolvingScreen extends ConsumerStatefulWidget {
  final String? childId;
  final Set<String>? enabledCategoryIds;
  final bool withAudio;

  const ProblemSolvingScreen({
    super.key,
    this.childId,
    this.enabledCategoryIds,
    this.withAudio = true,
  });

  @override
  ConsumerState<ProblemSolvingScreen> createState() =>
      _ProblemSolvingScreenState();
}

class _ProblemSolvingScreenState extends ConsumerState<ProblemSolvingScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _startNewSession();
    });
  }

  @override
  void dispose() {
    if (widget.withAudio) {
      TtsService.stop();
      AudioService.stop();
    }
    super.dispose();
  }

  void _startNewSession() {
    ref.read(problemSolvingEngineProvider.notifier).startSession(
          childId: widget.childId,
          enabledCategoryIds: widget.enabledCategoryIds,
        );
  }

  void _speakPrompt() {
    if (!widget.withAudio) return;
    TtsService.speak('Hình này là gì nhỉ?');
  }

  void _speakTargetBit(Bit target) {
    if (!widget.withAudio) return;
    final spokenText = 'Đúng rồi! Đây là ${target.nameVi}';
    final audioPath = target.audioPathVi;
    if (audioPath != null && audioPath.isNotEmpty) {
      AudioService.play(audioPath, fallbackText: spokenText);
    } else {
      TtsService.speak(spokenText);
    }
  }

  void _speakCompleted() {
    if (!widget.withAudio) return;
    TtsService.speak('Bé rất tuyệt vời!');
  }

  Future<void> _showCategorySettingsSheet() async {
    final profileRepo = ref.read(profileRepositoryProvider);
    final bitRepo = ref.read(bitRepositoryProvider);
    final profile = widget.childId != null
        ? profileRepo.getById(widget.childId!)
        : profileRepo.getActive();
    final categories = profile != null && profile.activeCategoryIds.isNotEmpty
        ? profile.activeCategoryIds
        : bitRepo.getAll().map((b) => b.categoryId).toSet().toList();

    await showModalBottomSheet<void>(
      context: context,
      backgroundColor: AppColors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (sheetContext) {
        return StatefulBuilder(
          builder: (context, setSheetState) {
            return SafeArea(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text(
                      'Danh mục Problem Solving (AC-19)',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    const Text(
                      'Bật hoặc tắt chế độ hỏi đáp theo từng danh mục.',
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 12),
                    if (categories.isEmpty)
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        child: Text(
                          'Chưa có danh mục nào khả dụng.',
                          style: TextStyle(color: AppColors.textSecondary),
                        ),
                      )
                    else
                      Flexible(
                        child: ListView(
                          shrinkWrap: true,
                          children: categories.map((catId) {
                            final enabled =
                                ProblemSolvingSettings.isCategoryEnabled(catId);
                            final label = kCategoryLabels[catId] ?? catId;
                            return SwitchListTile(
                              title: Text(label),
                              value: enabled,
                              onChanged: (value) async {
                                await ProblemSolvingSettings.setCategoryEnabled(
                                  catId,
                                  value,
                                );
                                setSheetState(() {});
                              },
                            );
                          }).toList(),
                        ),
                      ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (mounted) {
      _startNewSession();
    }
  }

  @override
  Widget build(BuildContext context) {
    ref.listen<ProblemSolvingSessionState>(
      problemSolvingEngineProvider,
      (previous, next) {
        if (next.phase == ProblemSolvingPhase.question &&
            (previous?.phase != ProblemSolvingPhase.question ||
                previous?.currentIndex != next.currentIndex)) {
          _speakPrompt();
        } else if (next.phase == ProblemSolvingPhase.celebratingQuestion &&
            previous?.phase != ProblemSolvingPhase.celebratingQuestion &&
            next.currentQuestion != null) {
          _speakTargetBit(next.currentQuestion!.target);
        } else if (next.phase == ProblemSolvingPhase.completed &&
            previous?.phase != ProblemSolvingPhase.completed) {
          _speakCompleted();
        }
      },
    );

    final session = ref.watch(problemSolvingEngineProvider);
    final engine = ref.read(problemSolvingEngineProvider.notifier);

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.white,
        elevation: 0,
        title: const Text(
          'Khám phá cùng bé',
          style: TextStyle(
            color: AppColors.textPrimary,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            tooltip: 'Chọn danh mục',
            onPressed: _showCategorySettingsSheet,
            icon: const Icon(Icons.tune, color: AppColors.primary),
          ),
        ],
      ),
      body: SafeArea(
        child: _buildBody(context, session, engine),
      ),
    );
  }

  Widget _buildBody(
    BuildContext context,
    ProblemSolvingSessionState session,
    ProblemSolvingEngine engine,
  ) {
    switch (session.phase) {
      case ProblemSolvingPhase.idle:
        return const Center(
          child: CircularProgressIndicator(color: AppColors.primary),
        );

      case ProblemSolvingPhase.empty:
        return Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Card(
              elevation: 0,
              color: AppColors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(20),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('🌱', style: TextStyle(fontSize: 56)),
                    const SizedBox(height: 14),
                    const Text(
                      'Chưa đủ thẻ để bắt đầu',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Bé cần có ít nhất 2 thẻ và tối thiểu 1 thẻ đã xem '
                      'từ 5 lần trở lên trong danh mục đang bật (AC-18).',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13,
                        color: AppColors.textSecondary,
                      ),
                    ),
                    const SizedBox(height: 20),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        OutlinedButton(
                          onPressed: _showCategorySettingsSheet,
                          child: const Text('Danh mục'),
                        ),
                        const SizedBox(width: 12),
                        ElevatedButton(
                          onPressed: () => Navigator.of(context).maybePop(),
                          style: ElevatedButton.styleFrom(
                            backgroundColor: AppColors.primary,
                            foregroundColor: AppColors.white,
                          ),
                          child: const Text('Quay lại'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );

      case ProblemSolvingPhase.question:
        final question = session.currentQuestion;
        if (question == null) return const SizedBox.shrink();
        return ProblemSolvingQuestionCard(
          question: question,
          questionIndex: session.currentIndex,
          totalQuestions: session.totalQuestions,
          onChoiceSelected: engine.selectChoice,
          onReplayPrompt: _speakPrompt,
        );

      case ProblemSolvingPhase.celebratingQuestion:
        final question = session.currentQuestion;
        if (question == null) return const SizedBox.shrink();
        return ProblemSolvingAnswerCelebration(
          target: question.target,
          isLastQuestion: session.isLastQuestion,
          onNext: engine.nextQuestion,
          onReplayName: () => _speakTargetBit(question.target),
        );

      case ProblemSolvingPhase.completed:
        return ProblemSolvingCompleteOverlay(
          totalQuestions: session.totalQuestions,
          onPlayAgain: _startNewSession,
          onDone: () {
            engine.reset();
            Navigator.of(context).maybePop();
          },
        );
    }
  }
}
