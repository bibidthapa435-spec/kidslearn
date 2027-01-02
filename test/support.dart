import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sano_sathi/core/services/audio_output.dart';
import 'package:sano_sathi/core/services/audio_service.dart';
import 'package:sano_sathi/core/services/clock.dart';
import 'package:sano_sathi/core/storage/memory_repositories.dart';
import 'package:sano_sathi/features/garden/presentation/garden_notifier.dart';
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

  final volumes = <double>[];
  final effectVolumes = <double>[];
  final clips = <String?>[];
  final animals = <String>[];
  int hushes = 0;
  bool disposed = false;

  /// Each change to the music: its volume, or null for paused.
  final musicLog = <double?>[];

  /// Everything heard, in order.
  final heard = <Object>[];

  /// Set to keep a word going until it completes.
  Completer<void>? talking;

  @override
  Future<void> speak(
    String text,
    AppLanguage language, {
    double volume = 1,
    bool slow = false,
    String? clip,
  }) async {
    if (broken) throw StateError('no voice');
    spoken.add((text, language));
    clips.add(clip);
    heard.add(text);
    volumes.add(volume);
    await talking?.future;
  }

  @override
  Future<void> play(SoundEffect effect, double volume) async {
    if (broken) throw StateError('no speaker');
    effects.add(effect);
    effectVolumes.add(volume);
    heard.add(effect);
  }

  @override
  Future<void> animal(String name, double volume) async {
    animals.add(name);
    heard.add('the voice of $name');
  }

  @override
  Future<void> preload() async {}

  @override
  Future<void> hush() async => hushes++;

  @override
  Future<void> dispose() async => disposed = true;

  @override
  Future<void> music(double? volume) async => musicLog.add(volume);

  @override
  Future<VoiceMatch> findVoice(AppLanguage language) async =>
      hasVoice ? VoiceMatch.own : VoiceMatch.none;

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
  final garden = MemoryGardenRepository();
  final FakeAudio audio;
  DateTime Function() clock = DateTime.now;

  Widget wrap(Widget child) => ProviderScope(
    overrides: [
      settingsRepositoryProvider.overrideWithValue(settings),
      profileRepositoryProvider.overrideWithValue(profile),
      progressRepositoryProvider.overrideWithValue(progress),
      gardenRepositoryProvider.overrideWithValue(garden),
      audioOutputProvider.overrideWithValue(audio),
      clockProvider.overrideWithValue(() => clock()),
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
