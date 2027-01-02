import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../core/services/audio_output.dart';
import '../core/services/audio_service.dart';
import '../core/services/sound_navigator_observer.dart';
import '../core/storage/app_storage.dart';
import '../core/theme/app_theme.dart';
import '../features/garden/presentation/garden_notifier.dart';
import '../features/home/presentation/home_screen.dart';
import '../features/onboarding/presentation/onboarding_screens.dart';
import '../features/onboarding/presentation/splash_screen.dart';
import '../features/parent/presentation/break_reminder.dart';
import '../features/profile/presentation/profile_notifier.dart';
import '../features/progress/presentation/progress_notifier.dart';
import '../features/settings/presentation/settings_notifier.dart';

/// Shows the splash until storage is ready, then the app itself.
class SanoSathiBoot extends StatefulWidget {
  const SanoSathiBoot({
    super.key,
    this.openStorage = AppStorage.open,
    this.audio,
  });

  final Future<AppStorage> Function() openStorage;

  /// Replaces the phone's own sound in tests.
  final AudioOutput? audio;

  @override
  State<SanoSathiBoot> createState() => _SanoSathiBootState();
}

class _SanoSathiBootState extends State<SanoSathiBoot> {
  ProviderContainer? _container;
  bool _splashOver = false;

  @override
  void initState() {
    super.initState();
    _open();
  }

  @override
  void dispose() {
    _container?.dispose();
    super.dispose();
  }

  Future<void> _open() async {
    final splash = Future<void>.delayed(SplashScreen.time);
    final storage = await widget.openStorage();
    if (!mounted) return;
    final container = _container = ProviderContainer(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(storage.settings),
        profileRepositoryProvider.overrideWithValue(storage.profile),
        progressRepositoryProvider.overrideWithValue(storage.progress),
        gardenRepositoryProvider.overrideWithValue(storage.garden),
        if (widget.audio case final audio?)
          audioOutputProvider.overrideWithValue(audio),
      ],
    );
    // Only now is it known whether a parent has turned the sound off.
    container.read(audioServiceProvider).welcome();
    await splash;
    if (mounted) setState(() => _splashOver = true);
  }

  @override
  Widget build(BuildContext context) => _splashOver
      ? UncontrolledProviderScope(
          container: _container!,
          child: const SanoSathiApp(),
        )
      : MaterialApp(
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(),
          home: const SplashScreen(),
        );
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
      navigatorObservers: [ref.watch(soundNavigatorObserverProvider)],
      builder: (_, child) => BreakReminder(child: child!),
      home: profile == null
          ? const WelcomeScreen()
          : HomeScreen(profile: profile),
    );
  }
}
