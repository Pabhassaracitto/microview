import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:microview/data/models/child_profile.dart';
import 'package:microview/data/models/bit.dart';
import 'package:microview/data/repositories/profile_repository.dart';
import 'package:microview/data/repositories/progress_repository.dart';
import 'package:microview/data/repositories/bit_repository.dart';
import 'package:microview/core/providers/repository_providers.dart';

/// Dữ liệu hiển thị của một hồ sơ trên Dashboard (PRD 6.1).
class ChildProfileView {
  final String id;
  final String name;
  final String avatarEmoji;
  final String? ageLabel;
  final int totalBitsLearned;
  final int currentStreakDays;
  final List<String> activeCategoryIds;
  final int sessionSpeedMs;
  final int cardsPerSession;

  const ChildProfileView({
    required this.id,
    required this.name,
    required this.avatarEmoji,
    required this.ageLabel,
    required this.totalBitsLearned,
    required this.currentStreakDays,
    required this.activeCategoryIds,
    required this.sessionSpeedMs,
    required this.cardsPerSession,
  });

  factory ChildProfileView.fromProfile(ChildProfile profile) {
    return ChildProfileView(
      id: profile.id,
      name: profile.name,
      avatarEmoji: profile.avatarEmoji,
      ageLabel: _ageLabel(profile.birthDate),
      totalBitsLearned: profile.totalBitsLearned,
      currentStreakDays: profile.currentStreakDays,
      activeCategoryIds: profile.activeCategoryIds,
      sessionSpeedMs: profile.sessionSpeedMs,
      cardsPerSession: profile.cardsPerSession,
    );
  }

  /// "2 tuổi 6 tháng" / "4 tuổi" / "8 tháng" / null (dưới 1 tháng).
  static String? _ageLabel(DateTime birthDate) {
    final now = DateTime.now();
    var months =
        (now.year - birthDate.year) * 12 + (now.month - birthDate.month);
    if (now.day < birthDate.day && months > 0) months -= 1;
    if (months <= 0) return null;
    final years = months ~/ 12;
    final rest = months % 12;
    if (years > 0 && rest > 0) return '$years tuổi $rest tháng';
    if (years > 0) return '$years tuổi';
    return '$rest tháng';
  }
}

/// Dữ liệu hiển thị của một danh mục đang học trên Dashboard (PRD 6.1).
class CategoryView {
  final String categoryId;
  final String realmId;
  final int bitCount;

  const CategoryView({
    required this.categoryId,
    required this.realmId,
    required this.bitCount,
  });
}

/// Trạng thái toàn màn hình Home.
class HomeViewState {
  final ChildProfileView? activeProfile;
  final List<CategoryView> activeCategories; // theo categoryId, không gộp realm
  final Map<String, int> phaseStats; // BitPhase.name → số lượng
  final List<String> retiringBitIds;
  final int sessionsCompletedToday;
  final DateTime? nextSessionTime;
  final bool isLoading;

  const HomeViewState({
    this.activeProfile,
    this.activeCategories = const [],
    this.phaseStats = const {},
    this.retiringBitIds = const [],
    this.sessionsCompletedToday = 0,
    this.nextSessionTime,
    this.isLoading = true,
  });

  HomeViewState copyWith({
    ChildProfileView? activeProfile,
    List<CategoryView>? activeCategories,
    Map<String, int>? phaseStats,
    List<String>? retiringBitIds,
    int? sessionsCompletedToday,
    DateTime? nextSessionTime,
    bool? isLoading,
  }) {
    return HomeViewState(
      activeProfile: activeProfile ?? this.activeProfile,
      activeCategories: activeCategories ?? this.activeCategories,
      phaseStats: phaseStats ?? this.phaseStats,
      retiringBitIds: retiringBitIds ?? this.retiringBitIds,
      sessionsCompletedToday:
          sessionsCompletedToday ?? this.sessionsCompletedToday,
      nextSessionTime: nextSessionTime ?? this.nextSessionTime,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class HomeNotifier extends StateNotifier<HomeViewState> {
  final ProfileRepository _profileRepo;
  final ProgressRepository _progressRepo;
  final BitRepository _bitRepo;

  HomeNotifier({
    required ProfileRepository profileRepo,
    required ProgressRepository progressRepo,
    required BitRepository bitRepo,
  })  : _profileRepo = profileRepo,
        _progressRepo = progressRepo,
        _bitRepo = bitRepo,
        super(const HomeViewState()) {
    _init();
  }

  Future<void> _init() async {
    final profile = _profileRepo.getActive();
    if (profile == null) {
      state = state.copyWith(isLoading: false);
      return;
    }
    await _loadData(profile);
  }

  /// Tạo hồ sơ mới từ màn hình Home và đặt làm hồ sơ active.
  Future<void> createProfile(String name, int ageMonths) async {
    final trimmed = name.trim();
    final profile = ChildProfile(
      id: 'child_${DateTime.now().millisecondsSinceEpoch}',
      name: trimmed.isEmpty ? 'Bé' : trimmed,
      birthDate: ageMonths > 0
          ? DateTime.now().subtract(Duration(days: ageMonths * 30))
          : DateTime.now(),
      createdAt: DateTime.now(),
    );
    await _profileRepo.create(profile);
    await _loadData(profile);
  }

  Future<void> _loadData(ChildProfile profile) async {
    final allProgress = _progressRepo.getAllByChild(profile.id);
    final summary = _progressRepo.getSummary(allProgress);
    final retiring = _progressRepo.getNeedingRetirement(profile.id);

    // Nhóm theo categoryId (KHÔNG gộp theo realm — các danh mục cùng realm
    // sẽ ghi đè nhau nếu dùng realmId làm key).
    final categories = <CategoryView>[];
    for (final categoryId in profile.activeCategoryIds) {
      final bits = _bitRepo.getByCategory(categoryId);
      if (bits.isNotEmpty) {
        categories.add(CategoryView(
          categoryId: categoryId,
          realmId: bits.first.realmId,
          bitCount: bits.length,
        ));
      }
    }

    state = state.copyWith(
      activeProfile: ChildProfileView.fromProfile(profile),
      activeCategories: categories,
      phaseStats: {
        BitPhase.newBit.name: summary.newCount,
        BitPhase.learning.name: summary.learningCount,
        BitPhase.retiring.name: summary.retiringCount,
        BitPhase.archived.name: summary.archivedCount,
      },
      retiringBitIds: retiring.map((p) => p.bitId).toList(),
      isLoading: false,
    );
  }

  /// AC-23: gọi sau mỗi session (hoặc thay đổi dữ liệu) để dashboard cập nhật.
  Future<void> refresh() async {
    final profile = _profileRepo.getActive();
    if (profile != null) {
      await _loadData(profile);
    }
  }
}

final homeProvider = StateNotifierProvider<HomeNotifier, HomeViewState>((ref) {
  return HomeNotifier(
    profileRepo: ref.watch(profileRepositoryProvider),
    progressRepo: ref.watch(progressRepositoryProvider),
    bitRepo: ref.watch(bitRepositoryProvider),
  );
});
