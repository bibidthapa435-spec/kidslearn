import 'package:flutter/foundation.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

import '../../features/garden/data/hive_garden_repository.dart';
import '../../features/garden/domain/garden.dart';
import '../../features/profile/data/hive_profile_repository.dart';
import '../../features/profile/domain/child_profile.dart';
import '../../features/progress/data/hive_progress_repository.dart';
import '../../features/progress/domain/learning_progress.dart';
import '../../features/settings/data/prefs_settings_repository.dart';
import '../../features/settings/domain/app_settings.dart';
import 'memory_repositories.dart';

class AppStorage {
  const AppStorage({
    required this.settings,
    required this.profile,
    required this.progress,
    required this.garden,
  });

  final SettingsRepository settings;
  final ProfileRepository profile;
  final ProgressRepository progress;
  final GardenRepository garden;

  static Future<AppStorage> open() {
    final hive = Hive.initFlutter('sano_sathi');
    Future<Box<dynamic>> box(String name) async {
      await hive;
      return Hive.openBox<dynamic>(name);
    }

    return openEach(
      settings: PrefsSettingsRepository.open,
      profile: () async => HiveProfileRepository(await box('profile')),
      progress: () async => HiveProgressRepository(await box('progress')),
      garden: () async => HiveGardenRepository(await box('garden')),
    );
  }

  /// Opens each store on its own. One that fails is kept in memory for this
  /// session, and the others still load and save normally.
  static Future<AppStorage> openEach({
    required Future<SettingsRepository> Function() settings,
    required Future<ProfileRepository> Function() profile,
    required Future<ProgressRepository> Function() progress,
    required Future<GardenRepository> Function() garden,
  }) async {
    final (openSettings, openProfile, openProgress, openGarden) = await (
      _orMemory(settings, MemorySettingsRepository.new),
      _orMemory(profile, MemoryProfileRepository.new),
      _orMemory(progress, MemoryProgressRepository.new),
      _orMemory(garden, MemoryGardenRepository.new),
    ).wait;
    return AppStorage(
      settings: openSettings,
      profile: openProfile,
      progress: openProgress,
      garden: openGarden,
    );
  }

  static Future<T> _orMemory<T>(
    Future<T> Function() open,
    T Function() memory,
  ) async {
    try {
      return await open();
    } catch (error) {
      debugPrint('Storage unavailable, using memory: $error');
      return memory();
    }
  }
}
