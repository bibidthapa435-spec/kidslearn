import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sano_sathi/app/app.dart';
import 'package:sano_sathi/core/services/audio_output.dart';
import 'package:sano_sathi/core/services/audio_service.dart';
import 'package:sano_sathi/core/services/sound_library.dart';
import 'package:sano_sathi/core/widgets/finished_view.dart';
import 'package:sano_sathi/features/content/data/catalog.dart';
import 'package:sano_sathi/features/content/domain/learning_item.dart';
import 'package:sano_sathi/features/content/domain/learning_level.dart';
import 'package:sano_sathi/features/games/presentation/memory_screen.dart';
import 'package:sano_sathi/features/garden/presentation/garden_screen.dart';
import 'package:sano_sathi/features/home/presentation/home_sections.dart';
import 'package:sano_sathi/features/learning/presentation/card_set_screen.dart';
import 'package:sano_sathi/features/parent/presentation/parent_gate_screen.dart';
import 'package:sano_sathi/features/parent/presentation/parent_settings_screen.dart';
import 'package:sano_sathi/features/profile/domain/child_profile.dart';
import 'package:sano_sathi/features/progress/domain/learning_progress.dart';
import 'package:sano_sathi/features/quiz/presentation/quiz_screen.dart';
import 'package:sano_sathi/features/settings/domain/app_settings.dart';
import 'package:sano_sathi/features/tracing/presentation/free_drawing_screen.dart';

import 'support.dart';

const _child = ChildProfile(
  nickname: '',
  avatar: '🐼',
  level: LearningLevel.nursery,
);
const _english = AppSettings(language: AppLanguage.english);

LearningSet _set(String id) => Catalog.sets.singleWhere((s) => s.id == id);

void main() {
  group('whose turn it is', () {
    late FakeAudio out;
    late AppSettings settings;
    late AudioService audio;
    setUp(() {
      out = FakeAudio();
      settings = _english;
      audio = AudioService(out, () => settings);
    });
    tearDown(() => audio.dispose());

    testWidgets('drumming on a button does not rattle', (tester) async {
      for (var i = 0; i < 100; i++) {
        audio.tap();
        await tester.pump(const Duration(milliseconds: 10));
      }
      expect(out.effects.length, inInclusiveRange(10, 17));
      audio.dispose();
    });

    testWidgets('a button and the screen it closes make one sound', (
      tester,
    ) async {
      audio
        ..play(SoundEffect.back)
        ..screenClosed();
      expect(out.effects, [SoundEffect.back]);
      audio.dispose();
    });

    testWidgets('bubble, then ding, then the word', (tester) async {
      audio
        ..play(SoundEffect.select)
        ..correct()
        ..speak('Apple', AppLanguage.english);
      expect(out.heard, [SoundEffect.select]);
      await tester.pump(SoundEffect.select.length);
      expect(out.heard, [SoundEffect.select, SoundEffect.correct]);
      // A touch does not cut off the ding.
      await tester.pump(const Duration(milliseconds: 100));
      audio.tap();
      await tester.pump(SoundEffect.correct.length);
      expect(out.heard, [SoundEffect.select, SoundEffect.correct, 'Apple']);
      audio.dispose();
    });

    testWidgets('of two quick answers only the last counts', (tester) async {
      audio
        ..play(SoundEffect.select)
        ..wrong()
        ..correct();
      await tester.pump(const Duration(seconds: 1));
      expect(out.effects, [SoundEffect.select, SoundEffect.correct]);
    });

    testWidgets('prizes follow one another, without music', (tester) async {
      audio.startMusic();
      const prizes = [
        SoundEffect.badge,
        SoundEffect.unlock,
        SoundEffect.streak,
        SoundEffect.goal,
      ];
      audio.finished(tune: SoundEffect.victory, rewards: prizes);
      expect(out.musicLog.last, isNull);
      for (final (i, effect) in [SoundEffect.victory, ...prizes].indexed) {
        expect(out.effects, hasLength(i + 1));
        expect(out.effects.last, effect);
        await tester.pump(effect.length);
      }
      expect(out.musicLog.last, isNotNull);
      audio.dispose();
    });

    testWidgets('a touch ends the party and its praise', (tester) async {
      audio.finished(praise: ('Yay!', AppLanguage.english));
      await tester.pump(const Duration(milliseconds: 300));
      audio.tap();
      await tester.pump(const Duration(seconds: 5));
      expect(out.heard, [SoundEffect.finish, SoundEffect.tap]);
      expect(out.stops, 2);
    });

    testWidgets('a chime silences the word before it', (tester) async {
      audio.speak('Apple', AppLanguage.english);
      await tester.pump();
      audio.speak('Apple', AppLanguage.english);
      out.hushes = 0;
      audio.correct();
      expect(out.hushes, 1);
      audio.dispose();
    });

    testWidgets('an animal is heard after its name', (tester) async {
      Future<void> say() => audio.speak(
        'Cow',
        AppLanguage.english,
        clip: 'animals_cow',
        animal: 'cow',
      );
      await say();
      expect(out.heard, ['Cow', 'the voice of cow']);
      expect(out.clips, ['animals_cow']);
      settings = settings.copyWith(voiceOn: false);
      await say();
      expect(out.heard.skip(2), ['the voice of cow']);
      settings = settings.copyWith(voiceOn: true, effectsOn: false);
      await say();
      expect(out.heard.skip(3), ['Cow']);
      audio.dispose();
    });

    testWidgets('a word that is never said does not keep anyone waiting', (
      tester,
    ) async {
      audio.correct();
      var over = false;
      audio.speak('A', AppLanguage.english).then((_) => over = true);
      audio.stop();
      await tester.pump();
      expect(over, isTrue);
      audio.dispose();
    });

    testWidgets('effects have their own switch', (tester) async {
      settings = settings.copyWith(effectsOn: false);
      audio
        ..startMusic()
        ..tap()
        ..finished(praise: ('Yay!', AppLanguage.english));
      expect(out.heard, ['Yay!']);
      expect(out.musicLog.first, isNotNull);
      audio.dispose();
    });

    testWidgets('the main volume turns everything down', (tester) async {
      settings = settings.copyWith(masterVolume: 0.5);
      audio
        ..startMusic()
        ..tap();
      await tester.pump(const Duration(seconds: 1));
      audio.speak('Apple', AppLanguage.english);
      expect(out.musicLog.first, closeTo(0.09, 0.001));
      expect(out.effectVolumes.single, closeTo(0.21, 0.001));
      expect(out.volumes.single, 0.5);
      audio.dispose();
    });

    testWidgets('a switch clicks once, when turned off and when turned on', (
      tester,
    ) async {
      void flip() => audio.toggled(() {
        settings = settings.copyWith(soundOn: !settings.soundOn);
        audio.settingsChanged(settings);
      });
      flip();
      expect(out.effects, [SoundEffect.toggle]);
      await tester.pump(const Duration(seconds: 1));
      flip();
      expect(out.effects, [SoundEffect.toggle, SoundEffect.toggle]);
      audio.dispose();
    });

    testWidgets('a broken speaker never breaks the app', (tester) async {
      final broken = AudioService(FakeAudio(broken: true), () => settings);
      for (final effect in SoundEffect.values) {
        broken.play(effect);
        await tester.pump(const Duration(seconds: 3));
      }
      broken.dispose();
      expect(tester.takeException(), isNull);
    });
  });

  group('the files', () {
    test('are short, soft, and all different', () {
      final seen = <String>{};
      for (final effect in SoundEffect.values) {
        final bytes = File('assets/audio/${effect.file}.wav').readAsBytesSync();
        final data = ByteData.sublistView(bytes);
        final rate = data.getUint32(24, Endian.little);
        final ms = (bytes.length - 44) / 2 / rate * 1000;
        expect(
          ms,
          inInclusiveRange(70, effect.folder == 'celebration' ? 3500 : 2000),
          reason: effect.file,
        );
        expect(effect.length.inMilliseconds, lessThanOrEqualTo(ms + 1));
        var peak = 0;
        for (var at = 44; at + 1 < bytes.length; at += 2) {
          peak = max(peak, data.getInt16(at, Endian.little).abs());
        }
        expect(peak / 32768, inInclusiveRange(0.15, 0.5), reason: effect.file);
        expect(seen.add(String.fromCharCodes(bytes)), isTrue);
      }
    });

    test('are all used by the app', () {
      final code = [
        for (final file in Directory('lib').listSync(recursive: true))
          if (file is File && !file.path.endsWith('sound_effect.dart'))
            file.readAsStringSync(),
      ].join();
      for (final effect in SoundEffect.values) {
        if (effect.rank == SoundRank.note) continue;
        expect(code, contains('SoundEffect.${effect.name}'));
      }
    });

    test('a missing one is named once and skipped', () async {
      TestWidgetsFlutterBinding.ensureInitialized();
      final log = <String>[];
      final print = debugPrint;
      debugPrint = (text, {wrapWidth}) => log.add('$text');
      addTearDown(() => debugPrint = print);
      final library = SoundLibrary(
        () async => ['assets/audio/animals/cow.mp3'],
      );
      expect(await library.find('animals/cow'), 'audio/animals/cow.mp3');
      final output = DeviceAudioOutput(library: library);
      await output.play(SoundEffect.tap, 1);
      await output.play(SoundEffect.tap, 1);
      await output.play(SoundEffect.goal, 1);
      expect(log, hasLength(2));
      expect(log.first, contains('assets/audio/ui/tap.wav'));
    });

    test('every card can have a recording, named in plain letters', () {
      final clips = <String>{};
      for (final item in Catalog.sets.expand((set) => set.items)) {
        expect(item.clip, matches(RegExp(r'^[a-z0-9_]+$')), reason: item.id);
        expect(clips.add(item.clip!), isTrue, reason: item.id);
      }
    });
  });

  group('each touch has its own sound:', () {
    Future<FakeAudio> open(
      WidgetTester tester,
      Widget screen, {
      int stars = 0,
    }) async {
      useScreen(tester, const Size(400, 850));
      final app = Harness(child: _child, settings: _english);
      app.progress.value = LearningProgress(stars: stars);
      await tester.pumpWidget(app.wrap(MaterialApp(home: screen)));
      await tester.pumpAndSettle();
      app.audio.effects.clear();
      return app.audio;
    }

    Future<void> hear(
      WidgetTester tester,
      FakeAudio audio,
      Finder finder,
      SoundEffect sound,
    ) async {
      await tester.pump(const Duration(seconds: 1));
      audio.effects.clear();
      await tapOn(tester, finder);
      expect(audio.effects, [sound], reason: '$finder');
    }

    testWidgets('Home, menus and every way back', (tester) async {
      useScreen(tester, const Size(400, 850));
      final app = Harness(child: _child, settings: _english);
      await tester.pumpWidget(app.wrap(const SanoSathiApp()));
      await tester.pumpAndSettle();
      expect(app.audio.effects, isEmpty);
      final out = app.audio;
      await hear(tester, out, find.byTooltip('नेपाली'), SoundEffect.toggle);
      await hear(tester, out, find.byTooltip('English'), SoundEffect.toggle);
      await hear(
        tester,
        out,
        find.byTooltip('Turn sound off'),
        SoundEffect.toggle,
      );
      await hear(
        tester,
        out,
        find.byTooltip('Turn sound on'),
        SoundEffect.toggle,
      );
      await hear(
        tester,
        out,
        find.byKey(const ValueKey('classPicker')),
        SoundEffect.locked,
      );
      await hear(
        tester,
        out,
        find.byKey(const ValueKey('playNext')),
        SoundEffect.play,
      );
      // The phone's own Back.
      await tester.pump(const Duration(seconds: 1));
      out.effects.clear();
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(out.effects, [SoundEffect.back]);
      await hear(
        tester,
        out,
        find.byKey(const ValueKey('nav_parents')),
        SoundEffect.navigate,
      );
      await hear(tester, out, find.byType(BackButton), SoundEffect.back);
      await tester.scrollUntilVisible(
        find.byKey(const ValueKey(HomeSection.numbers)),
        100,
      );
      await hear(
        tester,
        out,
        find.byKey(const ValueKey(HomeSection.numbers)),
        SoundEffect.navigate,
      );
      await hear(
        tester,
        out,
        find.byIcon(Icons.home_rounded),
        SoundEffect.back,
      );
    });

    testWidgets('cards', (tester) async {
      final out = await open(tester, CardSetScreen(set: _set('numbers_1')));
      await hear(tester, out, find.byTooltip('Next'), SoundEffect.next);
      await hear(tester, out, find.byTooltip('Back'), SoundEffect.previous);
      await hear(tester, out, find.text('एक'), SoundEffect.tap);
    });

    testWidgets('an animal card asks for its voice', (tester) async {
      final out = await open(
        tester,
        CardSetScreen(set: _set('animals_common')),
      );
      expect(out.animals, ['cat']);
    });

    testWidgets('drawing', (tester) async {
      final out = await open(tester, const FreeDrawingScreen());
      await hear(
        tester,
        out,
        find.byKey(const ValueKey('colors_blue')),
        SoundEffect.crayon,
      );
      await hear(tester, out, find.byTooltip('Eraser'), SoundEffect.eraser);
      await hear(tester, out, find.byTooltip('Undo'), SoundEffect.undo);
      await hear(tester, out, find.byTooltip('Clear'), SoundEffect.clear);
    });

    testWidgets('memory cards and the locked toy', (tester) async {
      var out = await open(
        tester,
        MemoryScreen(
          items: _set('animals_common').items,
          pairs: 2,
          color: Colors.purple,
        ),
      );
      await hear(
        tester,
        out,
        find.byKey(const ValueKey('card_0')),
        SoundEffect.flip,
      );
      await tester.pumpWidget(const SizedBox());
      out = await open(tester, const GardenScreen());
      await hear(
        tester,
        out,
        find.bySemanticsLabel('1 stars'),
        SoundEffect.locked,
      );
    });

    testWidgets('a quiz: question, bubble, boop, hint, ding', (tester) async {
      useScreen(tester, const Size(400, 850));
      final app = Harness(settings: _english);
      final items = _set('animals_common').items;
      await tester.pumpWidget(
        app.wrap(
          MaterialApp(
            home: QuizScreen(
              progressId: 'quiz',
              title: 'Quiz',
              color: Colors.teal,
              pools: [items],
              choices: 3,
              language: AppLanguage.english,
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final out = app.audio;
      expect(out.effects, [SoundEffect.question]);
      await tester.pump(const Duration(milliseconds: 200));
      final answer = items.singleWhere(
        (i) => i.spokenEnglish == out.spoken.last.$1,
      );
      final shown = [
        for (final item in items)
          if (find.byKey(ValueKey(item.id)).evaluate().isNotEmpty) item,
      ];
      for (final item in [...shown.where((i) => i != answer), answer]) {
        await tester.tap(find.byKey(ValueKey(item.id)));
        await tester.pump(const Duration(milliseconds: 1100));
        await tester.pump(const Duration(milliseconds: 50));
      }
      expect(out.effects, [
        SoundEffect.question,
        SoundEffect.select,
        SoundEffect.wrong,
        SoundEffect.select,
        SoundEffect.wrong,
        SoundEffect.hint,
        SoundEffect.select,
        SoundEffect.correct,
      ]);
      await tester.pumpWidget(const SizedBox());
    });

    testWidgets('the parent check and settings', (tester) async {
      var out = await open(tester, const ParentGateScreen());
      await hear(
        tester,
        out,
        find.byKey(const ValueKey('digit_9')),
        SoundEffect.tap,
      );
      // No sum here has 99 as its answer.
      await hear(
        tester,
        out,
        find.byKey(const ValueKey('digit_9')),
        SoundEffect.locked,
      );
      await tester.pumpWidget(const SizedBox());
      out = await open(tester, const ParentSettingsScreen());
      for (final key in ['effectsOn', 'effectsOn', 'musicOn', 'soundOn']) {
        await hear(tester, out, find.byKey(ValueKey(key)), SoundEffect.toggle);
      }
    });
  });

  testWidgets('a toy, a streak and the daily goal are all celebrated', (
    tester,
  ) async {
    useScreen(tester, const Size(400, 850));
    final now = DateTime(2027, 3, 1, 9);
    final app = Harness(
      child: _child,
      settings: _english.copyWith(dailyGoal: 1),
    )..clock = () => now;
    app.progress.value = const LearningProgress()
        .withCompleted('a', DateTime(2027, 2, 28))
        .withCompleted('b', now);
    await tester.pumpWidget(
      app.wrap(
        MaterialApp(
          home: FinishedView(tune: SoundEffect.level, onAgain: () {}),
        ),
      ),
    );
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(seconds: 1));
    }
    expect(app.audio.effects, [
      SoundEffect.level,
      SoundEffect.star,
      SoundEffect.unlock,
      SoundEffect.streak,
      SoundEffect.goal,
    ]);
    expect(app.audio.spoken, hasLength(1));
  });

  test('a streak counts days in a row, over the end of a month', () {
    var progress = const LearningProgress();
    for (final day in [26, 28, 29, 30, 31]) {
      progress = progress.withCompleted('a', DateTime(2027, 3, day, 20));
    }
    progress = progress.withCompleted('a', DateTime(2027, 4, 1, 7));
    expect(progress.streakOn(DateTime(2027, 4, 1)), 5);
    expect(progress.streakOn(DateTime(2027, 4, 2)), 0);
    expect(progress.doneOn(DateTime(2027, 4, 1)), 1);
  });
}
