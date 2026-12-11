import 'package:flutter/material.dart';
import 'package:microview/core/constants/app_colors.dart';
import 'package:microview/core/constants/realm_data.dart';
import 'package:microview/data/models/bit.dart';
import 'package:microview/domain/problem_solving_engine.dart';
import 'package:microview/domain/tier2_service.dart';
import 'package:microview/presentation/shared/tier2_image.dart';

/// Widget hiển thị 1 câu hỏi Problem Solving (PRD 5):
/// 1 ảnh Bit sạch (KHÔNG chữ trên ảnh) + 2–3 lựa chọn tên phía dưới.
class ProblemSolvingQuestionCard extends StatelessWidget {
  final ProblemSolvingQuestion question;
  final int questionIndex;
  final int totalQuestions;
  final ValueChanged<Bit> onChoiceSelected;
  final VoidCallback? onReplayPrompt;

  const ProblemSolvingQuestionCard({
    super.key,
    required this.question,
    required this.questionIndex,
    required this.totalQuestions,
    required this.onChoiceSelected,
    this.onReplayPrompt,
  });

  @override
  Widget build(BuildContext context) {
    final target = question.target;

    return Padding(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: AppColors.white,
                  borderRadius: BorderRadius.circular(20),
                  border: Border.all(color: const Color(0xFFE0E0E0)),
                ),
                child: Text(
                  'Câu ${questionIndex + 1}/$totalQuestions',
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: AppColors.textSecondary,
                  ),
                ),
              ),
              if (onReplayPrompt != null)
                IconButton(
                  tooltip: 'Nghe lại câu hỏi',
                  onPressed: onReplayPrompt,
                  icon: const Icon(
                    Icons.volume_up_rounded,
                    color: AppColors.primary,
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          const Text(
            'Hình này là gì nhỉ?',
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 16),
          Expanded(
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.white,
                borderRadius: BorderRadius.circular(20),
                border: Border.all(color: const Color(0xFFE8ECEF)),
              ),
              padding: const EdgeInsets.all(20),
              child: Center(
                // PRD 2.2 & PACK-24: chỉ hiển thị ảnh sạch, KHÔNG chữ trên ảnh.
                child: ProblemSolvingBitImage(bit: target),
              ),
            ),
          ),
          const SizedBox(height: 20),
          ...question.choices.map(
            (choice) => Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: SizedBox(
                height: 58,
                child: ElevatedButton(
                  onPressed: () => onChoiceSelected(choice),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.white,
                    foregroundColor: AppColors.textPrimary,
                    elevation: 0,
                    side: const BorderSide(
                      color: AppColors.primary,
                      width: 1.5,
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  child: Text(
                    choice.nameVi,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Hiển thị ảnh Bit cho Problem Solving (hỗ trợ TIER 1 asset, TIER 2 on-demand
/// và URL mạng; không hiển thị text đè lên ảnh).
class ProblemSolvingBitImage extends StatelessWidget {
  final Bit bit;

  const ProblemSolvingBitImage({super.key, required this.bit});

  String get _realmEmoji {
    for (final realm in kAllRealms) {
      if (realm.id.name == bit.realmId) return realm.emoji;
    }
    return '🖼️';
  }

  @override
  Widget build(BuildContext context) {
    if (Tier2Service.isTier2Path(bit.imagePath)) {
      return Tier2Image(
        imagePath: bit.imagePath,
        fallbackEmoji: _realmEmoji,
      );
    }
    if (bit.imagePath.startsWith('http://') ||
        bit.imagePath.startsWith('https://')) {
      return Image.network(
        bit.imagePath,
        fit: BoxFit.contain,
        errorBuilder: (_, __, ___) => _PlaceholderImage(emoji: _realmEmoji),
      );
    }
    return Image.asset(
      bit.imagePath,
      fit: BoxFit.contain,
      errorBuilder: (_, __, ___) => _PlaceholderImage(emoji: _realmEmoji),
    );
  }
}

class _PlaceholderImage extends StatelessWidget {
  final String emoji;

  const _PlaceholderImage({required this.emoji});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Text(
        emoji,
        style: const TextStyle(fontSize: 88),
      ),
    );
  }
}
