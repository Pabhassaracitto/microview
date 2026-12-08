import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:microview/core/constants/realm_data.dart';
import 'package:microview/core/providers/repository_providers.dart';
import 'package:microview/data/models/bit.dart';
import 'package:microview/data/models/session_config.dart';
import 'package:microview/domain/session_engine.dart';
import 'package:microview/presentation/screens/home/home_provider.dart';

/// Nhãn hiển thị tiếng Việt cho categoryId trong starter pack.
const Map<String, String> _kCategoryLabels = {
  'insects': 'Côn trùng',
  'mammals': 'Động vật có vú',
  'countries_asia': 'Quốc gia châu Á',
<<<<<<< Updated upstream
=======
  'instruments': 'Nhạc cụ',
  'paintings': 'Tác phẩm hội họa',
>>>>>>> Stashed changes
};

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final home = ref.watch(homeProvider);
    final profile = home.activeProfile;

    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        title: const Text('MicroView',
            style: TextStyle(
                color: Color(0xFF333333), fontWeight: FontWeight.bold)),
        actions: [
          IconButton(
              onPressed: () {
                ref.read(homeProvider.notifier).refresh();
              },
              icon: const Icon(Icons.refresh, color: Color(0xFF4CAF50))),
        ],
      ),
      body: home.isLoading
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  profile == null
                      ? _buildNoProfileCard(context, ref)
                      : _buildChildHeader(profile),
                  const SizedBox(height: 20),
                  if (profile != null) ...[
                    _buildPhaseStats(home.phaseStats),
                    const SizedBox(height: 20),
                  ],
                  _buildQuickStartButton(context, ref, home),
                  const SizedBox(height: 20),
                  _buildCategoryList(context, ref, home),
                ],
              ),
            ),
    );
  }

  // ===================== HỒ SƠ =====================

  Widget _buildNoProfileCard(BuildContext context, WidgetRef ref) {
    return Card(
      elevation: 0,
      color: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          children: [
            const Text('👶', style: TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            const Text('Chưa có hồ sơ nào cho bé',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 4),
            const Text('Tạo hồ sơ để bắt đầu hành trình học Bits',
                style: TextStyle(fontSize: 13, color: Colors.grey)),
            const SizedBox(height: 16),
            ElevatedButton.icon(
              onPressed: () => _showCreateProfileDialog(context, ref),
              icon: const Icon(Icons.add),
              label: const Text('Tạo hồ sơ cho bé'),
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4CAF50),
                  foregroundColor: Colors.white),
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _showCreateProfileDialog(
      BuildContext context, WidgetRef ref) async {
    final nameController = TextEditingController();
    final ageController = TextEditingController();
    final created = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Tạo hồ sơ cho bé'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: nameController,
              autofocus: true,
              decoration: const InputDecoration(
                  labelText: 'Tên bé', hintText: 'Ví dụ: Minh Anh'),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: ageController,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(
                  labelText: 'Tuổi (số tháng)',
                  hintText: 'Ví dụ: 30 (= 2 tuổi 6 tháng)'),
            ),
          ],
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text('Hủy')),
          ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Tạo')),
        ],
      ),
    );

    if (created == true && context.mounted) {
      final months = int.tryParse(ageController.text.trim()) ?? 0;
      await ref
          .read(homeProvider.notifier)
          .createProfile(nameController.text, months);
    }
  }

  Widget _buildChildHeader(ChildProfileView profile) {
    final subtitleParts = <String>[
      if (profile.ageLabel != null) profile.ageLabel!,
      '${profile.totalBitsLearned} Bits đã học',
    ];
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
          color: const Color(0xFF4CAF50).withOpacity(0.1),
          borderRadius: BorderRadius.circular(16)),
      child: Row(
        children: [
          CircleAvatar(
              radius: 25,
              child: Text(profile.avatarEmoji,
                  style: const TextStyle(fontSize: 24))),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(profile.name,
                  style: const TextStyle(
                      fontSize: 18, fontWeight: FontWeight.bold)),
              Text(subtitleParts.join(' • '),
                  style: const TextStyle(fontSize: 12, color: Colors.grey)),
            ],
          ),
          const Spacer(),
          if (profile.currentStreakDays > 0)
            Text('🔥 ${profile.currentStreakDays} ngày',
                style: const TextStyle(
                    fontWeight: FontWeight.bold, color: Colors.orange)),
        ],
      ),
    );
  }

  // ===================== THỐNG KÊ PHASE =====================

  Widget _buildPhaseStats(Map<String, int> phaseStats) {
    Widget chip(String emoji, String label, int count) {
      return Expanded(
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
              color: Colors.white, borderRadius: BorderRadius.circular(12)),
          child: Column(
            children: [
              Text('$emoji $count',
                  style: const TextStyle(
                      fontSize: 16, fontWeight: FontWeight.bold)),
              Text(label,
                  style: const TextStyle(fontSize: 11, color: Colors.grey)),
            ],
          ),
        ),
      );
    }

    return Row(
      children: [
        chip('🌱', 'Mới', phaseStats['newBit'] ?? 0),
        chip('📖', 'Đang học', phaseStats['learning'] ?? 0),
        chip('🎓', 'Sắp xong', phaseStats['retiring'] ?? 0),
        chip('✅', 'Đã biết', phaseStats['archived'] ?? 0),
      ],
    );
  }

  // ===================== SESSION =====================

  Widget _buildQuickStartButton(
      BuildContext context, WidgetRef ref, HomeViewState home) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton.icon(
        onPressed: () => _startSession(context, ref, home),
        icon: const Icon(Icons.play_arrow, size: 30),
        label: const Text('BẮT ĐẦU NGAY',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        style: ElevatedButton.styleFrom(
            backgroundColor: const Color(0xFF4CAF50),
            foregroundColor: Colors.white,
            shape:
                RoundedRectangleBorder(borderRadius: BorderRadius.circular(12))),
      ),
    );
  }

  Future<void> _startSession(
    BuildContext context,
    WidgetRef ref,
    HomeViewState home, {
    String? onlyCategoryId,
  }) async {
    final profile = home.activeProfile;
    final bitRepo = ref.read(bitRepositoryProvider);

    final List<Bit> bits;
    if (onlyCategoryId != null) {
      // Chạm 1 danh mục → học riêng danh mục đó.
      bits = bitRepo.getByCategory(onlyCategoryId);
    } else if (profile != null && profile.activeCategoryIds.isNotEmpty) {
      bits = profile.activeCategoryIds
          .expand((categoryId) => bitRepo.getByCategory(categoryId))
          .toList();
    } else {
      bits = bitRepo.getAll();
    }

    if (profile == null || bits.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                'Chưa có hồ sơ hoặc chưa có Bit nào trong danh mục đang học')),
      );
      return;
    }

    final config = SessionConfig(
      childProfileId: profile.id,
      categoryId: bits.first.categoryId,
      bitIds: bits.map((b) => b.id).toList(),
      speedMs: profile.sessionSpeedMs,
      maxCards: profile.cardsPerSession,
    );

    ref.read(sessionEngineProvider.notifier).startSession(bits, config);
    await Navigator.pushNamed(context, '/session');

    // AC-23: Dashboard cập nhật ngay sau khi kết thúc session.
    if (context.mounted) {
      ref.read(homeProvider.notifier).refresh();
    }
  }

  // ===================== DANH MỤC ĐANG HỌC =====================

  Widget _buildCategoryList(
      BuildContext context, WidgetRef ref, HomeViewState home) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          home.activeCategories.isEmpty
              ? 'Danh sách đang học (trống)'
              : 'Danh sách đang học',
          style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 10),
        if (home.activeCategories.isEmpty)
          const Card(
            elevation: 0,
            child: ListTile(
              leading: Text('📭'),
              title: Text('Chưa có danh mục nào có Bit'),
              subtitle: Text('Nội dung Bits sẽ xuất hiện ở đây'),
            ),
          )
        else
          ...home.activeCategories.map(
            (category) => _buildCategoryCard(
              context,
              ref,
              home,
              category: category,
            ),
          ),
      ],
    );
  }

  Widget _buildCategoryCard(
    BuildContext context,
    WidgetRef ref,
    HomeViewState home, {
    required CategoryView category,
  }) {
    final label = _kCategoryLabels[category.categoryId] ?? category.categoryId;
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
          onTap: () => _startSession(context, ref, home,
              onlyCategoryId: category.categoryId),
          leading: Text(_realmEmoji(category.realmId),
              style: const TextStyle(fontSize: 24)),
          title: Text(label),
          subtitle: Text(
              '${_realmName(category.realmId)} • ${category.bitCount} Bits — chạm để học'),
          trailing:
              const Icon(Icons.play_circle_outline, color: Color(0xFF4CAF50))),
    );
  }

  String _realmEmoji(String realmId) {
    for (final realm in kAllRealms) {
      if (realm.id.name == realmId) return realm.emoji;
    }
    return '📚';
  }

  String _realmName(String realmId) {
    for (final realm in kAllRealms) {
      if (realm.id.name == realmId) return realm.nameVi;
    }
    return realmId;
  }
}
