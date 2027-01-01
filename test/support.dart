import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sano_sathi/core/services/app_audio.dart';
import 'package:sano_sathi/core/storage/memory_repositories.dart';
import 'package:sano_sathi/features/profile/domain/child_profile.dart';
import 'package:sano_sathi/features/profile/presentation/profile_notifier.dart';
import 'package:sano_sathi/features/progress/presentation/progress_notifier.dart';
import 'package:sano_sathi/features/settings/domain/app_settings.dart';
import 'package:sano_sathi/features/settings/presentation/settings_notifier.dart';

/// Shared by the widget tests.
class FakeAudio implements AudioOutput {
  FakeAudio({this.broken = false, this.hasVoice = true});

  final bool broken;
  final bool hasVoice;
  int stops = 0;
  final spoken = <(String, AppLanguage)>[];
  final effects = <SoundEffect>[];

  @override
  Future<void> speak(String text, AppLanguage language) async {
    if (broken) throw StateError('no voice');
    spoken.add((text, language));
  }

  @override
  Future<void> play(SoundEffect effect) async => effects.add(effect);

  @override
  Future<bool> canSpeak(AppLanguage language) async => hasVoice;

  @override
  Future<void> stop() async => stops++;
}

class Harness {
  Harness({ChildProfile? child, AppSettings? settings, FakeAudio? audio})
    : settings = MemorySettingsRepository(settings ?? const AppSettings()),
      profile = MemoryProfileRepository(child),
      audio = audio ?? FakeAudio();

  final MemorySettingsRepository settings;
  final MemoryProfileRepository profile;
  final progress = MemoryProgressRepository();
  final FakeAudio audio;

  Widget wrap(Widget child) => ProviderScope(
    overrides: [
      settingsRepositoryProvider.overrideWithValue(settings),
      profileRepositoryProvider.overrideWithValue(profile),
      progressRepositoryProvider.overrideWithValue(progress),
      audioOutputProvider.overrideWithValue(audio),
    ],
    child: child,
  );
}

Future<void> tapOn(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pump();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

void useScreen(WidgetTester tester, Size size, [double textScale = 1]) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}
