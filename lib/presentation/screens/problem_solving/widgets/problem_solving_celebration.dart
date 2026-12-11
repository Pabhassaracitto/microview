import 'package:confetti/confetti.dart';
import 'package:flutter/material.dart';
import 'package:microview/core/constants/app_colors.dart';
import 'package:microview/data/models/bit.dart';
import 'package:microview/presentation/screens/problem_solving/widgets/problem_solving_question_card.dart';

/// Celebration sau mỗi câu trả lời — PRD 5 & AC-16/17:
/// Chúc mừng BẤT KỂ bé chọn đáp án nào, phóng to nhẹ hình thẻ đúng
/// (KHÔNG chữ trên ảnh) và đọc tên thẻ.
class ProblemSolvingAnswerCelebration extends StatefulWidget {
  final Bit target;
  final bool isLastQuestion;
  final VoidCallback onNext;
  final VoidCallback? onReplayName;

  const ProblemSolvingAnswerCelebration({
    super.key,
    required this.target,
    required this.isLastQuestion,
    required this.onNext,
    this.onReplayName,
  });

  @override
  State<ProblemSolvingAnswerCelebration> createState() =>
      _ProblemSolvingAnswerCelebrationState();
}

class _ProblemSolvingAnswerCelebrationState
    extends State<ProblemSolvingAnswerCelebration> {
  late final ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(milliseconds: 900));
    _confettiController.play();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const SizedBox(height: 8),
              const Text(
                '🌟',
                textAlign: TextAlign.center,
                style: TextStyle(fontSize: 44),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: Container(
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(
                      color: AppColors.primary,
                      width: 2.5,
                    ),
                  ),
                  padding: const EdgeInsets.all(20),
                  child: Center(
                    child: ProblemSolvingBitImage(bit: widget.target),
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Flexible(
                    child: Text(
                      'Đúng rồi! Đây là ${widget.target.nameVi}! 🌟',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                  ),
                  if (widget.onReplayName != null) ...[
                    const SizedBox(width: 6),
                    IconButton(
                      tooltip: 'Nghe lại',
                      onPressed: widget.onReplayName,
                      icon: const Icon(
                        Icons.volume_up_rounded,
                        color: AppColors.primary,
                      ),
                    ),
                  ],
                ],
              ),
              const SizedBox(height: 20),
              SizedBox(
                height: 54,
                child: ElevatedButton(
                  onPressed: widget.onNext,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    foregroundColor: AppColors.white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    widget.isLastQuestion ? 'Hoàn thành' : 'Câu tiếp theo',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        ConfettiWidget(
          confettiController: _confettiController,
          blastDirectionality: BlastDirectionality.explosive,
          shouldLoop: false,
          numberOfParticles: 16,
          colors: const [
            AppColors.primary,
            AppColors.secondary,
            Colors.amber,
            Colors.lightBlue,
          ],
        ),
      ],
    );
  }
}

/// Celebration kết thúc phiên Problem Solving — khớp phong cách CelebrationOverlay,
/// tuyệt đối KHÔNG hiển thị điểm số hay số câu đúng/sai (AC-P1, AC-16, AC-17).
class ProblemSolvingCompleteOverlay extends StatefulWidget {
  final int totalQuestions;
  final VoidCallback onPlayAgain;
  final VoidCallback onDone;

  const ProblemSolvingCompleteOverlay({
    super.key,
    required this.totalQuestions,
    required this.onPlayAgain,
    required this.onDone,
  });

  @override
  State<ProblemSolvingCompleteOverlay> createState() =>
      _ProblemSolvingCompleteOverlayState();
}

class _ProblemSolvingCompleteOverlayState
    extends State<ProblemSolvingCompleteOverlay> {
  late final ConfettiController _confettiController;

  @override
  void initState() {
    super.initState();
    _confettiController =
        ConfettiController(duration: const Duration(milliseconds: 1200));
    _confettiController.play();
  }

  @override
  void dispose() {
    _confettiController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      alignment: Alignment.topCenter,
      children: [
        Container(
          color: AppColors.white,
          width: double.infinity,
          height: double.infinity,
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Text('🎉', style: TextStyle(fontSize: 80)),
              const SizedBox(height: 20),
              const Text(
                'Bé rất tuyệt vời!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                'Bé đã cùng khám phá ${widget.totalQuestions} thẻ hôm nay!',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 36),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  OutlinedButton(
                    onPressed: widget.onPlayAgain,
                    style: OutlinedButton.styleFrom(
                      foregroundColor: AppColors.primary,
                      side: const BorderSide(color: AppColors.primary),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 20,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text('Chơi lại'),
                  ),
                  const SizedBox(width: 14),
                  ElevatedButton(
                    onPressed: widget.onDone,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: AppColors.primary,
                      foregroundColor: AppColors.white,
                      elevation: 0,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 28,
                        vertical: 12,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(14),
                      ),
                    ),
                    child: const Text('Xong'),
                  ),
                ],
              ),
            ],
          ),
        ),
        ConfettiWidget(
          confettiController: _confettiController,
          blastDirectionality: BlastDirectionality.explosive,
          shouldLoop: false,
          numberOfParticles: 24,
          colors: const [
            AppColors.primary,
            AppColors.secondary,
            Colors.amber,
            Colors.pinkAccent,
            Colors.lightBlue,
          ],
        ),
      ],
    );
  }
}
