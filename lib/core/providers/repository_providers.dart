import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:microview/data/repositories/bit_repository.dart';
import 'package:microview/data/repositories/profile_repository.dart';
import 'package:microview/data/repositories/progress_repository.dart';
import 'package:microview/data/models/child_profile.dart';

final bitRepositoryProvider = Provider<BitRepository>((ref) {
  return BitRepository();
});

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository();
});

final progressRepositoryProvider = Provider<ProgressRepository>((ref) {
  return ProgressRepository();
});

final activeProfileProvider = StreamProvider<ChildProfile?>((ref) {
  final repo = ref.watch(profileRepositoryProvider);
  return repo.watch().map((_) => repo.getActive());
});

final activeProfileIdProvider = Provider<String?>((ref) {
  final profileAsync = ref.watch(activeProfileProvider);
  return profileAsync.maybeWhen(
    data: (profile) => profile?.id,
    orElse: () => null,
  );
});
