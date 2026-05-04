import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:microview/data/models/child_profile.dart';
import 'package:microview/data/models/bit.dart';
import 'package:microview/core/providers/repository_providers.dart';
import 'package:microview/domain/bit_lifecycle_service.dart';

class HomeState {
  final ChildProfile? activeProfile;
  final Map<BitPhase, int> phaseStats;
  final bool isLoading;

  const HomeState({
    this.activeProfile,
    this.phaseStats = const {},
    this.isLoading = true,
  });

  HomeState copyWith({
    ChildProfile? activeProfile,
    Map<BitPhase, int>? phaseStats,
    bool? isLoading,
  }) {
    return HomeState(
      activeProfile: activeProfile ?? this.activeProfile,
      phaseStats: phaseStats ?? this.phaseStats,
      isLoading: isLoading ?? this.isLoading,
    );
  }
}

class HomeNotifier extends StateNotifier<HomeState> {
  final ProfileRepository _profileRepo;
  
  HomeNotifier({
    required ProfileRepository profileRepo,
  }) : _profileRepo = profileRepo,
       super(const HomeState()) {
    _init();
  }

  Future<void> _init() async {
    final profile = _profileRepo.getActive();
    state = state.copyWith(activeProfile: profile, isLoading: false);
  }

  Future<void> refresh() async {
    final profile = _profileRepo.getActive();
    state = state.copyWith(activeProfile: profile);
  }
}

final homeProvider = StateNotifierProvider<HomeNotifier, HomeState>((ref) {
  return HomeNotifier(
    profileRepo: ref.watch(profileRepositoryProvider),
  );
});
