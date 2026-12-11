import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:microview/core/constants/app_colors.dart';
import 'package:microview/data/models/bit.dart';
import 'package:microview/presentation/screens/dashboard/stats_provider.dart';

/// Panel thống kê ĐỌC TỪ DỮ LIỆU THẬT (PACK-38 / P1-1).
///
/// Chỉ là một widget mới — cổng sẽ chèn vào `HomeScreen` (file nam châm).
/// Mọi con số đến từ [statsProvider] (Hive `progressBox` + `bitsBox`),
/// không có số cứng trong widget này.
class StatsPanel extends ConsumerWidget {
  const StatsPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final statsAsync = ref.watch(statsProvider);

    return Card(
      elevation: 0,
      margin: EdgeInsets.zero,
      color: AppColors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: statsAsync.when(
          loading: () => const SizedBox(
            height: 96,
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (error, stackTrace) => Text(
            'Chưa tải được thống kê: $error',
            style: const TextStyle(fontSize: 13, color: AppColors.textSecondary),
          ),
          data: (stats) => _StatsContent(stats: stats),
        ),
      ),
    );
  }
}

class _StatsContent extends StatelessWidget {
  const _StatsContent({required this.stats});

  final StatsSnapshot stats;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          '📊 Thống kê học tập',
          style: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.bold,
            color: AppColors.textPrimary,
          ),
        ),
        const SizedBox(height: 4),
        const Text(
          'Số liệu thật từ lịch sử học của bé',
          style: TextStyle(fontSize: 12, color: AppColors.textSecondary),
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            Expanded(
              child: _NumberTile(
                emoji: '👀',
                value: '${stats.totalViews}',
                label: 'Lượt xem',
              ),
            ),
            Expanded(
              child: _NumberTile(
                emoji: '🌟',
                value: '${stats.trackedBits}',
                label: 'Bit đang học',
              ),
            ),
            Expanded(
              child: _NumberTile(
                emoji: '📚',
                value: '${stats.catalogBits}',
                label: 'Bit trong thư viện',
              ),
            ),
          ],
        ),
        const SizedBox(height: 14),
        Row(
          children: [
            for (final phase in BitPhase.values)
              Expanded(
                child: _PhaseChip(
                  emoji: _phaseEmoji(phase),
                  label: _phaseLabel(phase),
                  count: stats.countFor(phase),
                ),
              ),
          ],
        ),
        if (stats.byRealm.isNotEmpty) ...[
          const SizedBox(height: 14),
          const Text(
            'Theo lĩnh vực',
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.bold,
              color: AppColors.textPrimary,
            ),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 4,
            children: [
              for (final realm in stats.byRealm.take(6))
                Chip(
                  avatar: Text(realm.emoji),
                  label: Text(
                    '${realm.label} • ${realm.totalViews} lượt',
                    style: const TextStyle(fontSize: 11),
                  ),
                  materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  visualDensity: VisualDensity.compact,
                ),
              if (stats.byRealm.length > 6)
                Text(
                  '+${stats.byRealm.length - 6} lĩnh vực khác',
                  style: const TextStyle(
                    fontSize: 11,
                    color: AppColors.textSecondary,
                  ),
                ),
            ],
          ),
        ],
      ],
    );
  }
}

class _NumberTile extends StatelessWidget {
  const _NumberTile({
    required this.emoji,
    required this.value,
    required this.label,
  });

  final String emoji;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Text(emoji, style: const TextStyle(fontSize: 18)),
        const SizedBox(height: 2),
        Text(
          value,
          style: const TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: AppColors.primary,
          ),
        ),
        Text(
          label,
          textAlign: TextAlign.center,
          style: const TextStyle(fontSize: 11, color: AppColors.textSecondary),
        ),
      ],
    );
  }
}

class _PhaseChip extends StatelessWidget {
  const _PhaseChip({
    required this.emoji,
    required this.label,
    required this.count,
  });

  final String emoji;
  final String label;
  final int count;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      margin: const EdgeInsets.symmetric(horizontal: 2),
      decoration: BoxDecoration(
        color: const Color(0xFFF1F8E9),
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Text(
            '$emoji $count',
            style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
          ),
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(fontSize: 10, color: AppColors.textSecondary),
          ),
        ],
      ),
    );
  }
}

String _phaseEmoji(BitPhase phase) {
  switch (phase) {
    case BitPhase.newBit:
      return '🌱';
    case BitPhase.learning:
      return '📖';
    case BitPhase.retiring:
      return '🎓';
    case BitPhase.archived:
      return '✅';
  }
}

String _phaseLabel(BitPhase phase) {
  switch (phase) {
    case BitPhase.newBit:
      return 'Mới';
    case BitPhase.learning:
      return 'Đang học';
    case BitPhase.retiring:
      return 'Sắp xong';
    case BitPhase.archived:
      return 'Đã biết';
  }
}
