import 'dart:async';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sano_sathi/app/app.dart';
import 'package:sano_sathi/core/services/audio_service.dart';
import 'package:sano_sathi/core/widgets/finished_view.dart';
import 'package:sano_sathi/features/content/data/catalog.dart';
import 'package:sano_sathi/features/content/domain/learning_item.dart';
import 'package:sano_sathi/features/content/domain/learning_level.dart';
import 'package:sano_sathi/features/parent/presentation/parent_settings_screen.dart';
import 'package:sano_sathi/features/profile/domain/child_profile.dart';
import 'package:sano_sathi/features/progress/domain/learning_progress.dart';
import 'package:sano_sathi/features/progress/domain/star_badge.dart';
import 'package:sano_sathi/features/settings/data/prefs_settings_repository.dart';
import 'package:sano_sathi/features/settings/domain/app_settings.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'support.dart';

const _child = ChildProfile(
  nickname: '',
  avatar: '🐼',
  level: LearningLevel.nursery,
);

void main() {
  late FakeAudio out;
  late AppSettings settings;
  late AudioService audio;

  setUp(() {
    out = FakeAudio();
    settings = const AppSettings();
    audio = AudioService(out, () => settings);
    addTearDown(audio.dispose);
  });

  void change(AppSettings next) {
    settings = next;
    audio.settingsChanged(next);
  }

  // testWidgets gives these a clock that can be moved by hand.
  group('taking turns', () {
    testWidgets('the voice waits for the chime', (tester) async {
      audio.correct();
      audio.speak('Apple', AppLanguage.english);
      await tester.pump(const Duration(milliseconds: 300));
      expect(out.heard, [SoundEffect.correct]);
      await tester.pump(const Duration(milliseconds: 200));
      expect(out.heard, [SoundEffect.correct, 'Apple']);
      audio.dispose();
    });

    testWidgets('music waits for the welcome tune', (tester) async {
      change(const AppSettings(musicOn: true));
      audio.welcome();
      expect(out.effects, [SoundEffect.welcome]);
      expect(out.musicLog.last, isNull);
      await tester.pump(const Duration(seconds: 2));
      expect(out.musicLog.last, isNotNull);
      audio.dispose();
    });

    testWidgets('a browser hears the welcome at the first touch', (
      tester,
    ) async {
      audio.welcome(afterTouch: true);
      expect(out.effects, isEmpty);
      audio.tap();
      await tester.pump(const Duration(milliseconds: 200));
      audio.tap();
      expect(out.effects, [SoundEffect.welcome, SoundEffect.tap]);
      audio.dispose();
    });

    testWidgets('a muted app opens in silence', (tester) async {
      change(const AppSettings(soundOn: false));
      audio
        ..welcome()
        ..boing();
      expect(out.effects, isEmpty);
      expect(out.musicLog.nonNulls, isEmpty);
      audio.dispose();
    });

    testWidgets('only the newest waiting word is said', (tester) async {
      audio.wrong();
      audio.speak('One', AppLanguage.english);
      audio.speak('Two', AppLanguage.english);
      await tester.pump(const Duration(seconds: 1));
      expect(out.spoken, [('Two', AppLanguage.english)]);
      audio.dispose();
    });

    testWidgets('leaving a screen drops what was waiting', (tester) async {
      audio.correct();
      audio.speak('Apple', AppLanguage.english);
      audio.stop();
      await tester.pump(const Duration(seconds: 2));
      expect(out.spoken, isEmpty);
    });

    testWidgets(
      'a finished activity celebrates, then gives its star or badge',
      (tester) async {
        audio.finished();
        expect(out.effects, [SoundEffect.finish]);
        await tester.pump(const Duration(seconds: 2));
        expect(out.effects, [SoundEffect.finish, SoundEffect.star]);
        out.effects.clear();
        audio.finished(rewards: [SoundEffect.badge]);
        await tester.pump(const Duration(seconds: 3));
        expect(out.effects, [SoundEffect.finish, SoundEffect.badge]);
      },
    );
  });

  group('music', () {
    testWidgets('pauses for the whole word and returns after a quiet moment', (
      tester,
    ) async {
      audio.startMusic();
      expect(out.musicLog.single, closeTo(0.18, 0.001));

      out.talking = Completer();
      audio.speak('Apple', AppLanguage.english);
      expect(out.musicLog.last, isNull);
      await tester.pump(const Duration(minutes: 1));
      expect(out.musicLog.last, isNull, reason: 'still talking');

      out.talking!.complete();
      await tester.pump(const Duration(seconds: 7));
      expect(out.musicLog.last, isNull);
      await tester.pump(const Duration(seconds: 2));
      expect(out.musicLog.last, isNotNull);
      expect(out.musicLog, hasLength(3));
    });

    testWidgets('is silent in the background and on the break screen', (
      tester,
    ) async {
      audio.startMusic();
      audio.inBackground = true;
      expect(out.musicLog.last, isNull);
      audio.inBackground = false;
      expect(out.musicLog.last, isNotNull);
      audio.resting = true;
      expect(out.musicLog.last, isNull);
      audio.tap();
      await tester.pump(const Duration(minutes: 1));
      expect(out.musicLog.last, isNull);
      expect(out.effects, isEmpty);
      audio.resting = false;
      expect(out.musicLog.last, isNotNull);
    });

    test('has its own switch and volume, which apply at once', () {
      audio.startMusic();
      change(settings.copyWith(musicVolume: 1));
      expect(out.musicLog.last, closeTo(0.3, 0.001));
      change(settings.copyWith(musicOn: false));
      expect(out.musicLog.last, isNull);
      audio.correct();
      expect(out.effects, [SoundEffect.correct]);
    });
  });

  group('settings', () {
    test('the main switch silences everything', () {
      audio.startMusic();
      change(settings.copyWith(soundOn: false));
      audio
        ..tap()
        ..correct()
        ..finished()
        ..speak('Apple', AppLanguage.english);
      expect(out.heard, isEmpty);
      expect(out.musicLog.last, isNull);
    });

    test('the voice can be off while effects stay', () {
      change(settings.copyWith(voiceOn: false));
      audio
        ..tap()
        ..speak('Apple', AppLanguage.english);
      expect(out.heard, [SoundEffect.tap]);
    });

    test('effects can be silent while the voice stays', () {
      change(settings.copyWith(effectsVolume: 0, voiceVolume: 0.4));
      audio
        ..correct()
        ..speak('Apple', AppLanguage.english);
      expect(out.heard, ['Apple']);
      expect(out.volumes, [0.4]);
    });

    test('are saved on the phone; bad values are ignored', () async {
      SharedPreferencesAsyncPlatform.instance =
          InMemorySharedPreferencesAsync.empty();
      final store = await PrefsSettingsRepository.open();
      final fresh = store.load();
      expect(
        (fresh.voiceOn, fresh.musicOn, fresh.voiceVolume),
        (true, true, 1),
      );
      expect((fresh.effectsOn, fresh.masterVolume), (true, 1));
      await store.save(
        const AppSettings(
          effectsOn: false,
          voiceOn: false,
          slowVoice: true,
          musicOn: false,
          masterVolume: 0.8,
          voiceVolume: 0.4,
          effectsVolume: 0,
          musicVolume: 7,
        ),
      );
      final again = (await PrefsSettingsRepository.open()).load();
      expect(
        (again.voiceOn, again.slowVoice, again.musicOn),
        (false, true, false),
      );
      expect((again.effectsOn, again.masterVolume), (false, 0.8));
      expect(
        (again.voiceVolume, again.effectsVolume, again.musicVolume),
        (0.4, 0, 0.6),
      );
    });
  });

  test('a broken speaker never breaks the app', () async {
    final broken = AudioService(FakeAudio(broken: true), () => settings);
    broken.speak('Apple', AppLanguage.english);
    await Future<void>.delayed(Duration.zero);
    broken.dispose();
  });

  test('every sound has its file', () {
    for (final name in [
      for (final effect in SoundEffect.values) '${effect.file}.wav',
      'music/background.mp3',
    ]) {
      expect(File('assets/audio/$name').existsSync(), isTrue, reason: name);
    }
  });

  test('everything that is taught can be heard in both languages', () {
    final numbers = <String>{};
    for (final set in Catalog.sets) {
      for (final item in set.items) {
        expect(item.spokenNepali, matches(RegExp('[ऀ-ॿ]')), reason: item.id);
        // Nepali letters with no example word have no English name.
        if (item.english.isNotEmpty) {
          expect(item.spokenEnglish, matches(RegExp('[A-Za-z]')));
        }
        if (set.category == LearningCategory.numbers) numbers.add(item.id);
      }
    }
    expect(numbers, {for (var n = 1; n <= 100; n++) 'number_$n'});
    expect(
      {for (final set in Catalog.sets) set.category},
      {...LearningCategory.values},
    );
  });

  test('badges come from stars, including ones earned before', () {
    expect(StarBadge.earnedWith(4), isEmpty);
    expect(StarBadge.earnedWith(16), [StarBadge.sprout, StarBadge.flower]);
    expect(StarBadge.unlockedAt(15), StarBadge.flower);
    expect(StarBadge.unlockedAt(16), isNull);
  });

  testWidgets('the fifth star shows its badge, plays it, and Home keeps it', (
    tester,
  ) async {
    useScreen(tester, const Size(320, 568), 1.3);
    final app = Harness(child: _child);
    app.progress.value = const LearningProgress(stars: 5);
    await tester.pumpWidget(
      app.wrap(MaterialApp(home: FinishedView(onAgain: () {}))),
    );
    expect(find.text('नयाँ ब्याज!'), findsOneWidget);
    await tester.pump(const Duration(seconds: 3));
    expect(app.audio.effects, [SoundEffect.finish, SoundEffect.badge]);

    await tester.pumpWidget(const SizedBox());
    app.progress.value = const LearningProgress(stars: 250);
    await tester.pumpWidget(app.wrap(const SanoSathiApp()));
    await tester.pumpAndSettle();
    for (final badge in StarBadge.values) {
      expect(find.text(badge.picture), findsOneWidget);
    }
    expect(tester.takeException(), isNull);
  });

  for (final (name, size, scale) in [
    ('phone', const Size(360, 740), 1.0),
    ('small, large text', const Size(320, 568), 2.0),
  ]) {
    testWidgets('a parent can set every sound choice: $name', (tester) async {
      useScreen(tester, size, scale);
      final app = Harness(
        child: _child,
        settings: const AppSettings(language: AppLanguage.english),
      );
      await tester.pumpWidget(
        app.wrap(const MaterialApp(home: ParentSettingsScreen())),
      );
      await tester.pumpAndSettle();
      Future<void> tap(String key) => tapOn(tester, find.byKey(ValueKey(key)));

      await tapOn(
        tester,
        find.descendant(
          of: find.byKey(const ValueKey('voice_nepali')),
          matching: find.byType(IconButton),
        ),
      );
      expect(app.audio.spoken.single.$2, AppLanguage.nepali);

      await tap('slowVoice');
      expect(app.settings.value.slowVoice, isTrue);
      for (final (key, read) in [
        ('masterVolume', (AppSettings s) => s.masterVolume),
        ('voiceVolume', (AppSettings s) => s.voiceVolume),
        ('effectsVolume', (AppSettings s) => s.effectsVolume),
        ('musicVolume', (AppSettings s) => s.musicVolume),
      ]) {
        final slider = find.descendant(
          of: find.byKey(ValueKey(key)),
          matching: find.byType(Slider),
        );
        await tester.ensureVisible(slider);
        await tester.pump();
        await tester.tapAt(
          tester.getRect(slider).centerLeft + const Offset(26, 0),
        );
        await tester.pumpAndSettle();
        expect(read(app.settings.value), key == 'effectsVolume' ? 0 : 0.2);
      }
      await tap('musicOn');
      expect(app.settings.value.musicOn, isFalse);
      expect(find.byKey(const ValueKey('musicVolume')), findsNothing);
      await tap('effectsOn');
      expect(app.settings.value.effectsOn, isFalse);
      expect(find.byKey(const ValueKey('effectsVolume')), findsNothing);
      await tap('voiceOn');
      expect(app.settings.value.voiceOn, isFalse);
      await tap('soundOn');
      expect(app.settings.value.soundOn, isFalse);
      expect(find.byKey(const ValueKey('musicOn')), findsNothing);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('a parent is told when Nepali has no voice', (tester) async {
    useScreen(tester, const Size(360, 740));
    final app = Harness(
      child: _child,
      settings: const AppSettings(language: AppLanguage.english),
      audio: FakeAudio(hasVoice: false),
    );
    await tester.pumpWidget(
      app.wrap(const MaterialApp(home: ParentSettingsScreen())),
    );
    await tester.pumpAndSettle();
    expect(find.textContaining('No voice.'), findsNWidgets(2));
  });
}
