import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:microview/core/constants/realm_data.dart';
import 'package:microview/core/providers/repository_providers.dart';
import 'package:microview/presentation/screens/home/category_labels.dart';
import 'package:microview/presentation/screens/home/home_provider.dart';

/// Intelligence Program View (AC-24, PRD 6.2): parent xem tiến độ Level
/// Intelligence từng Bit — Level hiện tại (unlock) / 10 + số facts.
/// AC-25 (parent edit levels) → làm sau (P2).
class IntelligenceScreen extends ConsumerWidget {
  const IntelligenceScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final home = ref.watch(homeProvider);
    final bitRepo = ref.read(bitRepositoryProvider);
    final progressRepo = ref.read(progressRepositoryProvider);
    final profile = home.activeProfile;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text('Chương trình thông minh',
            style: TextStyle(
                color: Color(0xFF333333), fontWeight: FontWeight.bold)),
      ),
      body: profile == null
          ? const Center(child: Text('Chưa có hồ sơ'))
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Card(
                  elevation: 0,
                  child: Padding(
                    padding: EdgeInsets.all(14),
                    child: Text(
                      'Mỗi Bit có tối đa 10 Level dữ kiện (PRD 3.3, AC-07). '
                      'Bit học đủ 30 lần sẽ nghỉ hưu; khi quay lại sau thời gian '
                      'nghỉ, Level kế tiếp được mở khóa (Intelligence Rollout).',
                      style: TextStyle(fontSize: 12, color: Color(0xFF757575)),
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                ...home.activeCategories.map(
                  (category) => _categorySection(
                    profile.id,
                    category.categoryId,
                    category.realmId,
                    bitRepo,
                    progressRepo,
                  ),
                ),
              ],
            ),
    );
  }

  Widget _categorySection(
    String childId,
    String categoryId,
    String realmId,
    dynamic bitRepo,
    dynamic progressRepo,
  ) {
    final bits = bitRepo.getByCategory(categoryId);
    if (bits.isEmpty) return const SizedBox.shrink();
    final label = _kCategoryLabels[categoryId] ?? categoryId;

    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Text(_realmEmoji(realmId),
                    style: const TextStyle(fontSize: 20)),
                const SizedBox(width: 8),
                Text(label,
                    style: const TextStyle(
                        fontSize: 15, fontWeight: FontWeight.bold)),
                const Spacer(),
                Text('${bits.length} Bits',
                    style:
                        const TextStyle(fontSize: 12, color: Colors.grey)),
              ],
            ),
            const Divider(height: 16),
            ...bits.map((bit) {
              final progress = progressRepo.getForBit(childId, bit.id);
              final level = progress?.currentIntelligenceProgramLevel ?? 1;
              final totalFacts = bit.intelligencePrograms.length;
              final views = progress?.viewCount ?? 0;
              return Padding(
                padding: const EdgeInsets.symmetric(vertical: 5),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            bit.nameVi,
                            style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                                color: Color(0xFF333333)),
                          ),
                        ),
                        Text('🌿 Level $level/10 • $views lượt xem',
                            style: TextStyle(
                                fontSize: 11,
                                color: level > 1
                                    ? const Color(0xFF4CAF50)
                                    : Colors.grey)),
                      ],
                    ),
                    const SizedBox(height: 4),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: (level / 10).clamp(0.0, 1.0),
                        minHeight: 6,
                        backgroundColor: const Color(0xFFEEEEEE),
                        color: level > 1
                            ? const Color(0xFF4CAF50)
                            : const Color(0xFFBDBDBD),
                      ),
                    ),
                    Text(
                      '$totalFacts dữ kiện có sẵn trong thẻ này',
                      style: const TextStyle(
                          fontSize: 10, color: Color(0xFF9E9E9E)),
                    ),
                  ],
                ),
              );
            }),
          ],
        ),
      ),
    );
  }

  String _realmEmoji(String realmId) {
    for (final realm in kAllRealms) {
      if (realm.id.name == realmId) return realm.emoji;
    }
    return '📚';
  }
}
