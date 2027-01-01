import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sano_sathi/app/app.dart';
import 'package:sano_sathi/core/services/audio_output.dart';
import 'package:sano_sathi/core/storage/app_storage.dart';
import 'package:sano_sathi/features/content/data/catalog.dart';
import 'package:sano_sathi/features/content/domain/learning_item.dart';
import 'package:sano_sathi/features/content/domain/learning_level.dart';
import 'package:sano_sathi/features/home/presentation/home_screen.dart';
import 'package:sano_sathi/features/home/presentation/home_sections.dart';
import 'package:sano_sathi/features/learning/presentation/card_set_screen.dart';
import 'package:sano_sathi/features/onboarding/presentation/splash_screen.dart';
import 'package:sano_sathi/features/profile/domain/child_profile.dart';
import 'package:sano_sathi/features/settings/domain/app_settings.dart';

import 'support.dart';

const _english = AppSettings(language: AppLanguage.english);
const _child = ChildProfile(
  nickname: 'Anu',
  avatar: '🐯',
  level: LearningLevel.nursery,
);

LearningSet _set(String id) => Catalog.sets.singleWhere((s) => s.id == id);

/// Welcome to Home, then through one whole set of cards.
Future<void> _wholeJourney(WidgetTester tester, Harness app) async {
  await tester.pumpWidget(app.wrap(const SanoSathiApp()));
  await tapOn(tester, find.text('सुरु गरौँ'));
  await tapOn(tester, find.text('English'));
  await tapOn(tester, find.byKey(const ValueKey('🐯')));
  await tester.ensureVisible(find.byType(TextField));
  await tester.enterText(find.byType(TextField), '  Anu ');
  await tapOn(tester, find.text('Next'));
  await tapOn(tester, find.byKey(const ValueKey(LearningLevel.nursery)));
  expect(find.text('Hello, Anu!'), findsOneWidget);

  await tester.scrollUntilVisible(
    find.byKey(const ValueKey(HomeSection.numbers)),
    100,
  );
  await tapOn(tester, find.byKey(const ValueKey(HomeSection.numbers)));
  for (var i = 1; i < 10; i++) {
    await tapOn(tester, find.byTooltip('Next'));
  }
  await tapOn(tester, find.byTooltip('Next'));
  expect(find.text('Great job!'), findsOneWidget);
  await tapOn(tester, find.text('Done'));
  expect(find.byType(HomeScreen), findsOneWidget);
  expect(find.byType(CardSetScreen), findsNothing);
}

void main() {
  testWidgets('start-up shows the splash, then the welcome screen', (
    tester,
  ) async {
    final app = Harness();
    await tester.pumpWidget(
      SanoSathiBoot(
        openStorage: () async => AppStorage(
          settings: app.settings,
          profile: app.profile,
          progress: app.progress,
          garden: app.garden,
        ),
        audio: app.audio,
      ),
    );
    await tester.pump();
    expect(find.byType(SplashScreen), findsOneWidget);
    expect(app.audio.effects, [SoundEffect.welcome]);
    await tester.pumpAndSettle(const Duration(seconds: 1));
    expect(find.text('सुरु गरौँ'), findsOneWidget);
  });

  testWidgets('onboarding saves the child and a finished set earns a star', (
    tester,
  ) async {
    useScreen(tester, const Size(400, 850));
    final app = Harness();
    await _wholeJourney(tester, app);

    expect(app.profile.value!.nickname, 'Anu');
    expect(app.profile.value!.avatar, '🐯');
    expect(app.settings.value.language, AppLanguage.english);
    expect(app.progress.value.stars, 1);
    expect(app.progress.value.completions, {'numbers_1': 1});
    expect(app.audio.spoken.first, ('One', AppLanguage.english));
    expect(app.audio.spoken, contains(('Ten', AppLanguage.english)));
    expect(app.audio.effects, contains(SoundEffect.finish));
  });

  for (final (name, size, scale) in [
    ('small phone', const Size(320, 568), 1.0),
    ('small phone with large text', const Size(320, 568), 2.0),
    ('landscape phone', const Size(720, 360), 1.0),
    ('tablet', const Size(1280, 800), 1.0),
  ]) {
    testWidgets('the whole journey fits a $name', (tester) async {
      useScreen(tester, size, scale);
      await _wholeJourney(tester, Harness());
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('every card of every set draws on a small screen', (
    tester,
  ) async {
    useScreen(tester, const Size(320, 568));
    for (final language in AppLanguage.values) {
      for (final set in Catalog.sets) {
        final app = Harness(settings: AppSettings(language: language));
        await tester.pumpWidget(
          app.wrap(
            MaterialApp(
              key: UniqueKey(),
              home: CardSetScreen(set: set),
            ),
          ),
        );
        for (var i = 1; i < set.items.length; i++) {
          await tester.tap(find.byIcon(Icons.chevron_right_rounded));
          await tester.pumpAndSettle();
        }
        expect(tester.takeException(), isNull, reason: '${set.id} $language');
      }
    }
  });

  testWidgets('letters are spoken in their own language, both on request', (
    tester,
  ) async {
    final app = Harness();
    await tester.pumpWidget(
      app.wrap(MaterialApp(home: CardSetScreen(set: _set('english_a')))),
    );
    expect(app.audio.spoken.single, (
      'This is A. A for Apple.',
      AppLanguage.english,
    ));
    await tapOn(tester, find.text('स्याउ'));
    expect(app.audio.spoken.last, ('यो A हो। A, स्याउ।', AppLanguage.nepali));
  });

  testWidgets('mute silences speech and effects', (tester) async {
    final app = Harness(child: _child, settings: _english);
    await tester.pumpWidget(app.wrap(const SanoSathiApp()));
    await tapOn(tester, find.byTooltip('Turn sound off'));
    expect(app.settings.value.soundOn, isFalse);
    app.audio.effects.clear();
    await tapOn(tester, find.byKey(const ValueKey(HomeSection.numbers)));
    await tapOn(tester, find.byTooltip('Next'));
    expect(app.audio.spoken, isEmpty);
    expect(app.audio.effects, isEmpty);
  });

  testWidgets('the language button switches the whole home screen', (
    tester,
  ) async {
    final app = Harness(child: _child, settings: _english);
    await tester.pumpWidget(app.wrap(const SanoSathiApp()));
    await tapOn(tester, find.byTooltip('नेपाली'));
    expect(find.text('नमस्ते, Anu!'), findsOneWidget);
    expect(app.settings.value.language, AppLanguage.nepali);
  });

  testWidgets('a subject with several sets lists them and marks finished', (
    tester,
  ) async {
    useScreen(tester, const Size(400, 850));
    final app = Harness(
      child: const ChildProfile(
        nickname: '',
        avatar: '🐼',
        level: LearningLevel.lkg,
      ),
      settings: _english,
    );
    await tester.pumpWidget(app.wrap(const SanoSathiApp()));
    await tapOn(tester, find.byKey(const ValueKey(HomeSection.shapesColors)));
    await tapOn(tester, find.byKey(const ValueKey(LearningCategory.colors)));
    await tapOn(tester, find.byKey(const ValueKey('colors_more')));
    for (var i = 0; i < 4; i++) {
      await tapOn(tester, find.byTooltip('Next'));
    }
    await tapOn(tester, find.text('Done'));
    expect(find.bySemanticsLabel(RegExp('Done')), findsOneWidget);
  });

  testWidgets('the class picker needs the friend picture held', (tester) async {
    useScreen(tester, const Size(400, 850));
    final app = Harness(child: _child, settings: _english);
    await tester.pumpWidget(app.wrap(const SanoSathiApp()));
    await tester.pumpAndSettle();
    final friend = find.byKey(const ValueKey('classPicker'));

    await tester.tap(friend);
    await tester.pumpAndSettle();
    expect(find.text('Pick a class'), findsNothing);

    final hold = await tester.startGesture(tester.getCenter(friend));
    for (var i = 0; i < 40; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    await hold.up();
    await tester.pumpAndSettle();
    await tapOn(tester, find.byKey(const ValueKey(LearningLevel.ukg)));

    expect(app.profile.value!.level, LearningLevel.ukg);
    expect(app.profile.value!.nickname, 'Anu');
    expect(find.byType(HomeScreen), findsOneWidget);
  });

  testWidgets('the Back button retraces onboarding without saving', (
    tester,
  ) async {
    useScreen(tester, const Size(400, 850));
    final app = Harness();
    await tester.pumpWidget(app.wrap(const SanoSathiApp()));
    await tapOn(tester, find.text('सुरु गरौँ'));
    await tapOn(tester, find.text('English'));
    await tapOn(tester, find.text('Next'));
    expect(find.text('Pick a class'), findsOneWidget);

    Future<void> back() async {
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
    }

    await back();
    expect(find.text('Pick a friend'), findsOneWidget);
    await back();
    expect(find.text('नेपाली'), findsOneWidget);
    await back();
    expect(find.text('Start'), findsOneWidget);
    expect(app.profile.value, isNull);
  });

  testWidgets('the whole journey works with reduced motion', (tester) async {
    useScreen(tester, const Size(400, 850));
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    final app = Harness();
    await _wholeJourney(tester, app);
    expect(app.progress.value.stars, 1);
    expect(tester.takeException(), isNull);
  });

  testWidgets('a phone without a voice still shows the cards', (tester) async {
    final app = Harness(audio: FakeAudio(broken: true));
    await tester.pumpWidget(
      app.wrap(MaterialApp(home: CardSetScreen(set: _set('english_a')))),
    );
    await tapOn(tester, find.byTooltip('अर्को'));
    expect(find.text('Ball'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
