import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:microview/core/constants/realm_data.dart';
import 'package:microview/core/data/seed_data_service.dart';
import 'package:microview/data/models/session_config.dart';
import 'package:microview/domain/tts_service.dart';
import 'package:microview/presentation/screens/home/category_labels.dart';
import 'package:microview/domain/session_engine.dart';
import 'package:microview/presentation/screens/home/home_provider.dart';
import 'package:microview/presentation/screens/dashboard/stats_panel.dart';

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
              tooltip: 'Tạo Bit riêng',
              onPressed: () async {
                await Navigator.pushNamed(context, '/custom-bit');
                if (context.mounted) ref.read(homeProvider.notifier).refresh();
              },
              icon: const Icon(Icons.add, color: Color(0xFF4CAF50))),
          IconButton(
              onPressed: () => Navigator.pushNamed(context, '/schedule'),
              icon: const Icon(Icons.schedule, color: Color(0xFF4CAF50))),
          IconButton(
              onPressed: () => Navigator.pushNamed(context, '/intelligence'),
              icon: const Icon(Icons.school, color: Color(0xFF4CAF50))),
          // PACK-24 — CẦN GATEWAY: nút vào Problem Solving Mode.
          IconButton(
              onPressed: () => Navigator.pushNamed(context, '/problem-solving'),
              icon: const Icon(Icons.extension, color: Color(0xFF4CAF50))),
          // PACK-37 — CẦN GATEWAY: nút Cài đặt phụ huynh.
          IconButton(
              onPressed: () => Navigator.pushNamed(context, '/settings'),
              icon: const Icon(Icons.settings, color: Color(0xFF4CAF50))),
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
                    _buildSessionProgress(context, ref, home),
                    const SizedBox(height: 20),
                    const StatsPanel(), // PACK-38 — thống kê thật từ Hive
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

  // ===================== TIẾN ĐỘ NGÀY (AC-11) =====================

  Widget _buildSessionProgress(
      BuildContext context, WidgetRef ref, HomeViewState home) {
    final done = home.sessionsToday;
    final target = home.targetSessionsPerDay;
    final line = done >= target
        ? const Row(
            children: [
              Icon(Icons.celebration, color: Color(0xFF4CAF50), size: 18),
              SizedBox(width: 6),
              Text('Hoàn thành đủ 3/3 buổi hôm nay! 🎉',
                  style: TextStyle(fontSize: 13, fontWeight: FontWeight.w500)),
            ],
          )
        : Row(
            children: [
              Text('✅ Đã học: $done/$target buổi',
                  style: const TextStyle(fontSize: 13)),
              const Spacer(),
              if (home.nextSessionLabel != null)
                Text('⏰ Buổi tiếp theo: ${home.nextSessionLabel}',
                    style: const TextStyle(fontSize: 13, color: Colors.grey)),
            ],
          );

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
      decoration: BoxDecoration(
          color: Colors.white, borderRadius: BorderRadius.circular(12)),
      child: Column(
        children: [
          line,
          if (home.skippedToday)
            const Padding(
              padding: EdgeInsets.only(top: 6),
              child: Row(
                children: [
                  Text('😴', style: TextStyle(fontSize: 14)),
                  SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      'Đã bỏ qua hôm nay — hẹn gặp ngày mai (không mất streak)',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ),
                ],
              ),
            )
          else ...[
            const SizedBox(height: 4),
            Align(
              alignment: Alignment.centerRight,
              child: GestureDetector(
                onTap: () async {
                  // AC-35: bỏ qua hôm nay — không penalty (PRD 6.5).
                  await ref.read(homeProvider.notifier).skipToday();
                },
                child: const Text('Bỏ qua hôm nay',
                    style: TextStyle(
                        fontSize: 11,
                        color: Colors.grey,
                        decoration: TextDecoration.underline)),
              ),
            ),
          ],
        ],
      ),
    );
  }

  // ===================== SESSION =====================

  Widget _buildQuickStartButton(
      BuildContext context, WidgetRef ref, HomeViewState home) {
    return SizedBox(
      width: double.infinity,
      height: 60,
      child: ElevatedButton.icon(
        onPressed: () => _startSession(context, ref),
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

  Future<void> _startSession(BuildContext context, WidgetRef ref,
      {String? onlyCategoryId}) async {
    // Web Speech API cần user activation: mở khóa TTS trong chính gesture tap.
    await TtsService.unlock();
    final notifier = ref.read(homeProvider.notifier);
    final plan = await notifier.prepareSession(onlyCategoryId: onlyCategoryId);
    final profile = plan == null ? null : ref.read(homeProvider).activeProfile;

    if (plan == null || profile == null || plan.bits.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                'Chưa có hồ sơ hoặc chưa có Bit nào trong danh mục đang học')),
      );
      return;
    }

    // PRD 3.3 Rollout toast: "Bé đã biết [tên]! 🌟 Hôm nay khám phá thêm nhé"
    if (plan.reintroducedNames.isNotEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            duration: const Duration(seconds: 3),
            content: Text(
                '🌟 Bé đã biết ${plan.reintroducedNames.join(", ")}! Hôm nay khám phá thêm về nó nhé')),
      );
    }

    final config = SessionConfig(
      childProfileId: profile.id,
      categoryId: plan.bits.first.categoryId,
      bitIds: plan.bits.map((b) => b.id).toList(),
      speedMs: profile.sessionSpeedMs,
      maxCards: profile.cardsPerSession,
    );

    ref.read(sessionEngineProvider.notifier).startSession(plan.bits, config);
    await Navigator.pushNamed(context, '/session');

    // AC-23 + AC-14: cập nhật dashboard, rồi prompt nghỉ hưu nếu có.
    if (context.mounted) {
      final retired = await notifier.onSessionCompleted();
      if (retired.isNotEmpty) {
        await _showRetirementPrompts(context, ref, retired);
      }
      await notifier.refresh();
    }
  }

  /// AC-14: "Thẻ [tên] đã học 30 lần. Nghỉ hưu và thêm thẻ mới?"
  Future<void> _showRetirementPrompts(BuildContext context, WidgetRef ref,
      List<RetirementCandidate> candidates) async {
    for (final candidate in candidates) {
      if (!context.mounted) return;
      final extend = await showDialog<bool>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) => AlertDialog(
          title: const Text('🎓 Thẻ đã hoàn thành!'),
          content: Text(
              'Thẻ "${candidate.name}" đã học đủ 30 lần.\nNghỉ hưu và thêm thẻ mới?'),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Thêm 10 lần nữa'),
            ),
            ElevatedButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF4CAF50),
                  foregroundColor: Colors.white),
              child: const Text('Nghỉ hưu'),
            ),
          ],
        ),
      );
      if (extend == true) {
        await ref.read(homeProvider.notifier).extendRetirement(candidate.bitId);
      }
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
          Card(
            elevation: 0,
            child: ListTile(
              leading: const Text('📭'),
              title: const Text('Chưa có danh mục nào có Bit'),
              subtitle: Text(
                SeedDataService.lastError == null
                    ? 'Nội dung Bits sẽ xuất hiện ở đây'
                    : '⚠️ Lỗi tải nội dung: ${SeedDataService.lastError}',
                style: TextStyle(
                    fontSize: 13,
                    color: SeedDataService.lastError == null
                        ? Colors.grey
                        : const Color(0xFFD32F2F)),
              ),
            ),
          )
        else
          ...home.activeCategories.map(
            (category) => _buildCategoryCard(
              context,
              ref,
              category: category,
            ),
          ),
        const SizedBox(height: 8),
        // AC-22: tối đa 10 danh mục active.
        OutlinedButton.icon(
          onPressed: () => _showAddCategorySheet(context, ref),
          icon: const Icon(Icons.add, size: 18),
          label: Text(
              'Thêm danh mục (${home.activeCategories.length}/10)',
              style: const TextStyle(fontSize: 13)),
        ),
      ],
    );
  }

  Widget _buildCategoryCard(
    BuildContext context,
    WidgetRef ref, {
    required CategoryView category,
  }) {
    final label = kCategoryLabels[category.categoryId] ?? category.categoryId;
    final intel = category.avgIntelLevel;
    final intelText = intel > 1.05
        ? ' • 🌿 Level TB ${intel.toStringAsFixed(1)}/10 🔓'
        : '';
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 8),
      child: ListTile(
          onTap: () =>
              _startSession(context, ref, onlyCategoryId: category.categoryId),
          leading: Text(_realmEmoji(category.realmId),
              style: const TextStyle(fontSize: 24)),
          title: Text(label),
          subtitle: Text(
              '${_realmName(category.realmId)} • ${category.bitCount} Bits$intelText\nChạm để học riêng danh mục này',
              style: const TextStyle(fontSize: 12)),
          isThreeLine: true,
          trailing: const Icon(Icons.play_circle_outline,
              color: Color(0xFF4CAF50))),
    );
  }

  Future<void> _showAddCategorySheet(BuildContext context, WidgetRef ref) async {
    final notifier = ref.read(homeProvider.notifier);
    final available = notifier.availableCategoriesToAdd();

    if (!context.mounted) return;
    if (available.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text(
                'Tất cả danh mục có nội dung đã được kích hoạt. Nội dung mới sẽ xuất hiện ở đây.')),
      );
      return;
    }

    await showModalBottomSheet<void>(
      context: context,
      builder: (sheetContext) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Padding(
              padding: EdgeInsets.all(16),
              child: Text('Chọn danh mục để thêm',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            ),
            ...available.map(
              (category) => ListTile(
                leading: Text(_realmEmoji(category.realmId),
                    style: const TextStyle(fontSize: 24)),
                title: Text(kCategoryLabels[category.categoryId] ??
                    category.categoryId),
                subtitle: Text('${category.bitCount} Bits'),
                trailing: const Icon(Icons.add),
                onTap: () async {
                  Navigator.pop(sheetContext);
                  await notifier.addCategory(category.categoryId);
                },
              ),
            ),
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

  String _realmName(String realmId) {
    for (final realm in kAllRealms) {
      if (realm.id.name == realmId) return realm.nameVi;
    }
    return realmId;
  }
}
