import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../data/profile_repository.dart';
import '../data/interests_repository.dart';
import '../data/photo_repository.dart';

/// Singleton providers for onboarding repositories.
final profileRepositoryProvider = Provider<ProfileRepository>((ref) {
  return ProfileRepository();
});

final interestsRepositoryProvider = Provider<InterestsRepository>((ref) {
  return InterestsRepository();
});

final photoRepositoryProvider = Provider<PhotoRepository>((ref) {
  return PhotoRepository();
});

/// Provider to check if onboarding is complete for the current user.
final onboardingCompleteProvider = FutureProvider.family<bool, String>(
  (ref, userId) async {
    final repo = ref.read(profileRepositoryProvider);
    return repo.isOnboardingComplete(userId);
  },
);

/// Provider to fetch all interests from the seed table.
final allInterestsProvider = FutureProvider<List<Map<String, dynamic>>>(
  (ref) async {
    final repo = ref.read(interestsRepositoryProvider);
    return repo.getAllInterests();
  },
);

/// Provider to fetch the current user's profile data.
final profileProvider = FutureProvider.family<Map<String, dynamic>?, String>(
  (ref, userId) async {
    final repo = ref.read(profileRepositoryProvider);
    return repo.getProfile(userId);
  },
);
