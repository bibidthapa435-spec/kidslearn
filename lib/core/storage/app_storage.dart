import 'package:flutter/foundation.dart';
import 'package:hive_ce_flutter/hive_ce_flutter.dart';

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
  });

  final SettingsRepository settings;
  final ProfileRepository profile;
  final ProgressRepository progress;

  static Future<AppStorage> open() async {
    try {
      await Hive.initFlutter('sano_sathi');
      return AppStorage(
        settings: await PrefsSettingsRepository.open(),
        profile: HiveProfileRepository(await Hive.openBox<dynamic>('profile')),
        progress: HiveProgressRepository(
          await Hive.openBox<dynamic>('progress'),
        ),
      );
    } catch (error) {
      debugPrint('Storage unavailable, using memory: $error');
      return AppStorage(
        settings: MemorySettingsRepository(),
        profile: MemoryProfileRepository(),
        progress: MemoryProgressRepository(),
      );
    }
  }
}
