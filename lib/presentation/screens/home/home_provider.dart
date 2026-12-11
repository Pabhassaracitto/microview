import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive/hive.dart';
import 'package:microview/core/constants/doman_constants.dart';
import 'package:microview/core/database/hive_setup.dart';
import 'package:microview/data/models/child_profile.dart';
import 'package:microview/data/models/bit.dart';
import 'package:microview/data/repositories/profile_repository.dart';
import 'package:microview/data/repositories/progress_repository.dart';
import 'package:microview/data/repositories/bit_repository.dart';
import 'package:microview/core/providers/repository_providers.dart';
import 'package:microview/domain/notification_service.dart';
import 'package:microview/domain/reminder_rotation_coordinator.dart';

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

  /// AC-07: mức Intelligence trung bình đã unlock (1.0 → 10.0).
  final double avgIntelLevel;

  const CategoryView({
    required this.categoryId,
    required this.realmId,
    required this.bitCount,
    required this.avgIntelLevel,
  });
}

/// Kế hoạch session do HomeNotifier chuẩn bị (PRD 3.3 + 4.2).
class SessionPlan {
  final List<Bit> bits;

  /// Tên các bit re-introduce (đã unlock Intelligence Level kế tiếp) —
  /// hiển thị toast "Bé đã biết [tên]! 🌟".
  final List<String> reintroducedNames;

  const SessionPlan({required this.bits, required this.reintroducedNames});
}

/// Một bit vừa nghỉ hưu trong session cuối — cho prompt AC-14.
class RetirementCandidate {
  final String bitId;
  final String name;

  const RetirementCandidate({required this.bitId, required this.name});
}

/// Trạng thái toàn màn hình Home.
class HomeViewState {
  final ChildProfileView? activeProfile;
  final List<CategoryView> activeCategories; // theo categoryId, không gộp realm
  final Map<String, int> phaseStats; // BitPhase.name → số lượng
  final List<String> retiringBitIds;
  final int sessionsToday;
  final int targetSessionsPerDay;
  final String? nextSessionLabel;
  final bool skippedToday;
  final bool isLoading;

  const HomeViewState({
    this.activeProfile,
    this.activeCategories = const [],
    this.phaseStats = const {},
    this.retiringBitIds = const [],
    this.sessionsToday = 0,
    this.targetSessionsPerDay = DomanConstants.sessionsPerDay,
    this.nextSessionLabel,
    this.skippedToday = false,
    this.isLoading = true,
  });

  HomeViewState copyWith({
    ChildProfileView? activeProfile,
    List<CategoryView>? activeCategories,
    Map<String, int>? phaseStats,
    List<String>? retiringBitIds,
    int? sessionsToday,
    String? nextSessionLabel,
    bool clearNextSessionLabel = false,
    bool? skippedToday,
    bool? isLoading,
  }) {
    return HomeViewState(
      activeProfile: activeProfile ?? this.activeProfile,
      activeCategories: activeCategories ?? this.activeCategories,
      phaseStats: phaseStats ?? this.phaseStats,
      retiringBitIds: retiringBitIds ?? this.retiringBitIds,
      sessionsToday: sessionsToday ?? this.sessionsToday,
      targetSessionsPerDay: targetSessionsPerDay,
      nextSessionLabel: clearNextSessionLabel
          ? null
          : (nextSessionLabel ?? this.nextSessionLabel),
      skippedToday: skippedToday ?? this.skippedToday,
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

  /// Tạo hồ sơ mới (P1-8, PRD 10 Phase 1: MVP CHỈ 1 hồ sơ) — nếu đã có hồ sơ
  /// thì đặt hồ sơ đó làm active, KHÔNG tạo trùng.
  Future<void> createProfile(String name, int ageMonths) async {
    final existing = _profileRepo.getAll();
    if (existing.isNotEmpty) {
      await _profileRepo.setActive(existing.first.id);
      await _loadData(existing.first);
      return;
    }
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
        // AC-07: mức Intelligence trung bình đã unlock của danh mục.
        var levelSum = 0.0;
        for (final bit in bits) {
          levelSum += _progressRepo
                  .getForBit(profile.id, bit.id)
                  ?.currentIntelligenceProgramLevel ??
              1;
        }
        categories.add(CategoryView(
          categoryId: categoryId,
          realmId: bits.first.realmId,
          bitCount: bits.length,
          avgIntelLevel: levelSum / bits.length,
        ));
      }
    }

    // AC-11: đếm buổi trong ngày + slot kế tiếp (8:00 / 14:00 / 19:00 — PRD 6.5).
    final sessionsToday = _profileRepo.getSessionCountToday(profile.id);
    final skipped = _profileRepo.isSkippedToday(profile.id);
    String? nextLabel;
    if (!skipped && sessionsToday < DomanConstants.sessionsPerDay) {
      nextLabel = _nextSlotLabel(DateTime.now());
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
      sessionsToday: sessionsToday,
      nextSessionLabel: nextLabel,
      clearNextSessionLabel: nextLabel == null,
      skippedToday: skipped,
      isLoading: false,
    );
  }

  String _nextSlotLabel(DateTime now) {
    const slots = [8, 14, 19]; // PRD 6.5: sáng / chiều / tối
    for (final hour in slots) {
      if (now.hour < hour) return '$hour:00';
    }
    return '8:00'; // buổi sáng ngày mai
  }

  /// Chuẩn bị session: chọn bits, xử lý re-introduce + unlock Intelligence
  /// Level kế tiếp (PRD 3.3 Rollout, AC-06).
  ///
  /// Lưu ý: nếu re-introduced bits rơi ngoài maxCards sau shuffle, chúng sẽ
  /// được học trong session kế tiếp (unlock đã ghi nhận, không mất dữ kiện).
  Future<SessionPlan?> prepareSession({String? onlyCategoryId}) async {
    final profile = _profileRepo.getActive();
    if (profile == null) return null;

    final List<Bit> bits;
    if (onlyCategoryId != null) {
      bits = _bitRepo.getByCategory(onlyCategoryId);
    } else if (profile.activeCategoryIds.isNotEmpty) {
      bits = profile.activeCategoryIds
          .expand((categoryId) => _bitRepo.getByCategory(categoryId))
          .toList();
    } else {
      bits = _bitRepo.getAll();
    }
    if (bits.isEmpty) return null;

    final reintroducedNames = <String>[];
    final reintroducedIds = _progressRepo
        .getReintroducible(profile.id)
        .map((p) => p.bitId)
        .toSet();
    for (final bit in bits) {
      if (reintroducedIds.contains(bit.id)) {
        await _progressRepo.unlockNextIntelligenceLevel(profile.id, bit.id);
        reintroducedNames.add(bit.nameVi);
      }
    }

    return SessionPlan(bits: bits, reintroducedNames: reintroducedNames);
  }

  /// Gọi sau khi session kết thúc: đếm buổi (AC-11), tăng totalBitsLearned
  /// khi bit nghỉ hưu lần đầu (P1-2), trả về danh sách cho prompt AC-14.
  Future<List<RetirementCandidate>> onSessionCompleted() async {
    final profile = _profileRepo.getActive();
    if (profile == null) return const [];

    await _profileRepo.incrementSessionCountToday(profile.id);
    final pending = _progressRepo.takePendingRetirements(profile.id);
    await _profileRepo.incrementTotalBitsLearned(profile.id, pending.length);
    await _loadData(profile);

    return pending
        .map((p) => RetirementCandidate(
              bitId: p.bitId,
              name: _bitRepo.getById(p.bitId)?.nameVi ?? p.bitId,
            ))
        .toList();
  }

  /// AC-14 nhánh "Thêm 10 lần nữa".
  Future<void> extendRetirement(String bitId) async {
    final profile = _profileRepo.getActive();
    if (profile == null) return;
    await _progressRepo.extendRetirement(profile.id, bitId);
    await _loadData(profile);
  }

  /// AC-35: "Bỏ qua hôm nay" — không penalty; tắt nhắc còn lại trong ngày.
  Future<void> skipToday() async {
    final profile = _profileRepo.getActive();
    if (profile == null) return;
    await _profileRepo.skipToday(profile.id);
    await NotificationService.cancelAllReminders();
    await _loadData(profile);
  }

  /// AC-22: thêm danh mục (max 10 active).
  Future<void> addCategory(String categoryId) async {
    final profile = _profileRepo.getActive();
    if (profile == null) return;
    if (profile.activeCategoryIds.contains(categoryId)) return;
    if (profile.activeCategoryIds.length >= 10) return;
    await _profileRepo.update(_copyProfileWith(
      profile,
      activeCategoryIds: [...profile.activeCategoryIds, categoryId],
    ));
    await _loadData(profile);
    // P1-9 phần 2 (PACK-44 — gateway wire): danh mục active đổi → đặt lại
    // nhắc LUÂN CHUYỂN per-category (coordinator cancelAll + lập hôm nay/
    // ngày mai — không dùng scheduleRemindersPerCategory lặp cũ nữa).
    final updated = _profileRepo.getActive();
    if (updated != null && _profileRepo.getRemindersEnabled()) {
      await ReminderRotationCoordinator(
        _profileRepo,
        _bitRepo,
        Hive.box<dynamic>(HiveSetup.settingsBox),
      ).reschedule();
    }
  }

  /// Danh mục có nội dung trong repo nhưng chưa active (cho "+ Thêm").
  List<CategoryView> availableCategoriesToAdd() {
    final profile = _profileRepo.getActive();
    if (profile == null) return const [];
    final active = profile.activeCategoryIds.toSet();
    final result = <CategoryView>[];
    final seen = <String>{};
    for (final bit in _bitRepo.getAll()) {
      if (active.contains(bit.categoryId) || seen.contains(bit.categoryId)) {
        continue;
      }
      seen.add(bit.categoryId);
      result.add(CategoryView(
        categoryId: bit.categoryId,
        realmId: bit.realmId,
        bitCount: _bitRepo.getByCategory(bit.categoryId).length,
        avgIntelLevel: 1.0,
      ));
    }
    return result;
  }

  ChildProfile _copyProfileWith(ChildProfile p, {List<String>? activeCategoryIds}) {
    return ChildProfile(
      id: p.id,
      name: p.name,
      birthDate: p.birthDate,
      avatarEmoji: p.avatarEmoji,
      activeCategoryIds: activeCategoryIds ?? p.activeCategoryIds,
      createdAt: p.createdAt,
      totalBitsLearned: p.totalBitsLearned,
      currentStreakDays: p.currentStreakDays,
      lastSessionAt: p.lastSessionAt,
      sessionSpeedMs: p.sessionSpeedMs,
      cardsPerSession: p.cardsPerSession,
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
