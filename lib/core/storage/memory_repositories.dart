import '../../features/garden/domain/garden.dart';
import '../../features/profile/domain/child_profile.dart';
import '../../features/progress/domain/learning_progress.dart';
import '../../features/settings/domain/app_settings.dart';

/// Used in tests, and as the fallback when device storage cannot be opened.
class MemorySettingsRepository implements SettingsRepository {
  MemorySettingsRepository([this.value = const AppSettings()]);
  AppSettings value;

  @override
  AppSettings load() => value;

  @override
  Future<void> save(AppSettings settings) async => value = settings;
}

class MemoryProfileRepository implements ProfileRepository {
  MemoryProfileRepository([this.value]);
  ChildProfile? value;

  @override
  ChildProfile? load() => value;

  @override
  Future<void> save(ChildProfile profile) async => value = profile;
}

class MemoryProgressRepository implements ProgressRepository {
  MemoryProgressRepository([this.value = const LearningProgress()]);
  LearningProgress value;

  @override
  LearningProgress load() => value;

  @override
  Future<void> save(LearningProgress progress) async => value = progress;
}

class MemoryGardenRepository implements GardenRepository {
  MemoryGardenRepository([this.value = const Garden()]);
  Garden value;

  @override
  Garden load() => value;

  @override
  Future<void> save(Garden garden) async => value = garden;
}
