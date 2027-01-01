import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/save_safely.dart';
import '../domain/child_profile.dart';

final profileRepositoryProvider = Provider<ProfileRepository>(
  (ref) => throw UnimplementedError('Overridden at start-up'),
);

/// Null until onboarding is finished.
final profileProvider = NotifierProvider<ProfileNotifier, ChildProfile?>(
  ProfileNotifier.new,
);

class ProfileNotifier extends Notifier<ChildProfile?> {
  @override
  ChildProfile? build() => ref.watch(profileRepositoryProvider).load();

  Future<void> setProfile(ChildProfile profile) {
    state = profile;
    return saveSafely(() => ref.read(profileRepositoryProvider).save(profile));
  }
}
