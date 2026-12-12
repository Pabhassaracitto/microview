import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:microview/data/models/child_profile.dart';
import 'package:microview/data/models/bit.dart';
import 'package:microview/data/repositories/profile_repository.dart';
import 'package:microview/data/repositories/progress_repository.dart';
import 'package:microview/data/repositories/bit_repository.dart';
import 'package:microview/core/providers/repository_providers.dart';
import 'package:microview/domain/bit_lifecycle_service.dart';

class HomeState {
  final ChildProfile? activeProfile;
  final Map<String, List<String>> categoriesByRealm; // realmId → [bitIds]
  final Map<BitPhase, int> phaseStats;
  final List<String> retiringBitIds;
  final int sessionsCompletedToday;
  final DateTime? nextSessionTime;
  final bool isLoading;

  const HomeState({
    this.activeProfile,
    this.categoriesByRealm = const {},
    this.phaseStats = const {},
    this.retiringBitIds = const [],
    this.sessionsCompletedToday = 0,
    this.nextSessionTime,
    this.isLoading = true,
  });

  HomeState copyWith({
    ChildProfile? activeProfile,
    Map<String, List<String>>? categoriesByRealm,
    Map<BitPhase, int>? phaseStats,
    List<String>? retiringBitIds,
    int? sessionsCompletedToday,
    DateTime? nextSessionTime,
    bool? isLoading,
  }) {
    return HomeState(
      activeProfile: activeProfile ?? this.activeProfile,
      categoriesByRealm: categoriesByRealm ?? this.categoriesByRealm,
      phaseStats: phaseStats ?? this.phaseStats,
      retiringBitIds: retiringBitIds ?? this.retiringBitIds,
      sessionsCompletedToday: sessionsCompletedToday ?? this.sessionsCompletedToday,
      nextSessionTime: nextSessionTime ?? this.nextSessionTime,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class HomeNotifier extends StateNotifier<HomeState> {
  final ProfileRepository _profileRepo;
  final ProgressRepository _progressRepo;
  final BitRepository _bitRepo;
  final BitLifecycleService _lifecycleService = BitLifecycleService();

  HomeNotifier({
    required ProfileRepository profileRepo,
    required ProgressRepository progressRepo,
    required BitRepository bitRepo,
  }) : _profileRepo = profileRepo,
       _progressRepo = progressRepo,
       _bitRepo = bitRepo,
       super(const HomeState()) {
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

  Future<void> _loadData(ChildProfile profile) async {
    final allProgress = _progressRepo.getAllByChild(profile.id);
    final summary = _progressRepo.getSummary(allProgress);
    final retiring = _progressRepo.getNeedingRetirement(profile.id);

    final categoriesByRealm = <String, List<String>>{};
    for (final categoryId in profile.activeCategoryIds) {
      final bits = _bitRepo.getByCategory(categoryId);
      if (bits.isNotEmpty) {
        final realmId = bits.first.realmId;
        categoriesByRealm[realmId] = bits.map((b) => b.id).toList();
      }
    }

    state = state.copyWith(
      activeProfile: profile,
      categoriesByRealm: categoriesByRealm,
      phaseStats: {
        BitPhase.newBit: summary.newCount,
        BitPhase.learning: summary.learningCount,
        BitPhase.retiring: summary.retiringCount,
        BitPhase.archived: summary.archivedCount,
      },
      retiringBitIds: retiring.map((p) => p.bitId).toList(),
      isLoading: false,
    );
  }

  Future<void> refresh() async {
    final profile = _profileRepo.getActive();
    if (profile != null) {
      await _loadData(profile);
    }
  }
}

final homeProvider = StateNotifierProvider<HomeNotifier, HomeState>((ref) {
  return HomeNotifier(
    profileRepo: ref.watch(profileRepositoryProvider),
    progressRepo: ref.watch(progressRepositoryProvider),
    bitRepo: ref.watch(bitRepositoryProvider),
  );
});
