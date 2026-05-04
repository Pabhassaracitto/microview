import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:microview/data/repositories/bit_repository.dart';
import 'package:microview/data/repositories/profile_repository.dart';
import 'package:microview/data/models/child_profile.dart';

final bitRepositoryProvider = Provider<BitRepository>((ref) {
  return BitRepository();
});

final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository();
});

// For simplicity, we define a basic progress repository as a provider here too
// In a full app this would be a separate file
final progressRepositoryProvider = Provider<dynamic>((ref) {
  return null; // TODO: Implement ProgressRepository properly if needed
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
