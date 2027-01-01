import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/services/audio_service.dart';
import '../core/storage/app_storage.dart';
import '../core/theme/app_theme.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/onboarding/presentation/onboarding_screens.dart';
import '../features/onboarding/presentation/splash_screen.dart';
import '../features/parent/presentation/break_reminder.dart';
import '../features/profile/presentation/profile_notifier.dart';
import '../features/progress/presentation/progress_notifier.dart';
import '../features/settings/presentation/settings_notifier.dart';

/// Shows the splash until storage is ready, then the app itself.
class SanoSathiBoot extends StatefulWidget {
  const SanoSathiBoot({super.key, this.openStorage = AppStorage.open});

  final Future<AppStorage> Function() openStorage;

  @override
  State<SanoSathiBoot> createState() => _SanoSathiBootState();
}

class _SanoSathiBootState extends State<SanoSathiBoot> {
  AppStorage? _storage;

  @override
  void initState() {
    super.initState();
    _open();
  }

  Future<void> _open() async {
    final storage = widget.openStorage();
    await Future<void>.delayed(const Duration(milliseconds: 900));
    final ready = await storage;
    if (mounted) setState(() => _storage = ready);
  }

  @override
  Widget build(BuildContext context) {
    final storage = _storage;
    if (storage == null) {
      return MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildAppTheme(),
        home: const SplashScreen(),
      );
    }
    return ProviderScope(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(storage.settings),
        profileRepositoryProvider.overrideWithValue(storage.profile),
        progressRepositoryProvider.overrideWithValue(storage.progress),
      ],
      child: const SanoSathiApp(),
    );
  }
}

class SanoSathiApp extends ConsumerWidget {
  const SanoSathiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Kept from the start, for the background music.
    ref.watch(audioServiceProvider);
    final profile = ref.watch(profileProvider);
    return MaterialApp(
      title: 'Sano Sathi',
      debugShowCheckedModeBanner: false,
      theme: buildAppTheme(),
      builder: (_, child) => BreakReminder(child: child!),
      home: profile == null
          ? const WelcomeScreen()
          : HomeScreen(profile: profile),
    );
  }
}
