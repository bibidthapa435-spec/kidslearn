import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sano_sathi/app/app.dart';
import 'package:sano_sathi/features/content/domain/learning_level.dart';
import 'package:sano_sathi/features/parent/domain/parent_question.dart';
import 'package:sano_sathi/features/parent/presentation/activity_screens.dart';
import 'package:sano_sathi/features/parent/presentation/parent_dashboard_screen.dart';
import 'package:sano_sathi/features/parent/presentation/parent_gate_screen.dart';
import 'package:sano_sathi/features/parent/presentation/parent_settings_screen.dart';
import 'package:sano_sathi/features/profile/domain/child_profile.dart';
import 'package:sano_sathi/features/progress/domain/activity.dart';
import 'package:sano_sathi/features/progress/domain/learning_progress.dart';
import 'package:sano_sathi/features/settings/data/prefs_settings_repository.dart';
import 'package:sano_sathi/features/settings/domain/app_settings.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
// ignore: depend_on_referenced_packages
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'support.dart';

const _child = ChildProfile(
  nickname: 'Anu',
  avatar: '🐯',
  level: LearningLevel.ukg,
);
final _now = DateTime(2027, 3, 3, 10, 5);

/// Two dated finishes, and two from before dates were kept.
final _progress =
    const LearningProgress(stars: 2, completions: {'game_memory': 2})
        .withCompleted('numbers_1', DateTime(2027, 3, 2, 9))
        .withCompleted('trace_english_A', _now);

Future<Harness> _start(
  WidgetTester tester, {
  AppLanguage language = AppLanguage.english,
  LearningProgress? progress,
  int breakMinutes = 0,
}) async {
  final app = Harness(
    child: _child,
    settings: AppSettings(language: language, breakMinutes: breakMinutes),
  )..clock = () => _now;
  await app.progress.save(progress ?? _progress);
  await tester.pumpWidget(app.wrap(const SanoSathiApp()));
  await tester.pumpAndSettle();
  return app;
}

Future<void> _openGate(WidgetTester tester) =>
    tapOn(tester, find.byIcon(Icons.supervisor_account_rounded));

/// Reads the sum on screen and returns its answer.
int _answer(WidgetTester tester) {
  final sum = tester.widget<Text>(find.textContaining('×')).data!;
  final western = sum.replaceAllMapped(
    RegExp('[०-९]'),
    (m) => '${m[0]!.codeUnitAt(0) - '०'.codeUnitAt(0)}',
  );
  final numbers = RegExp(r'\d+')
      .allMatches(western)
      .map((m) => int.parse(m[0]!))
      .toList();
  return numbers[0] * numbers[1];
}

Future<void> _type(WidgetTester tester, int number) async {
  for (final digit in '$number'.split('')) {
    await tapOn(tester, find.byKey(ValueKey('digit_$digit')));
  }
}

Future<void> _openDashboard(WidgetTester tester) async {
  await _openGate(tester);
  await _type(tester, _answer(tester));
  expect(find.byType(ParentDashboardScreen), findsOneWidget);
}

Future<void> _scrollTap(WidgetTester tester, Finder finder) async {
  await tester.scrollUntilVisible(
    finder,
    150,
    scrollable: find.byType(Scrollable).first,
  );
  await tapOn(tester, finder);
}

void main() {
  test('every parent question has a two-digit answer', () {
    final random = Random(1);
    for (var i = 0; i < 500; i++) {
      expect(ParentQuestion.random(random).answer, hasLength(2));
    }
  });

  testWidgets('the gate refuses a wrong answer and asks a new sum', (
    tester,
  ) async {
    await _start(tester);
    await _openGate(tester);
    final right = _answer(tester);
    await _type(tester, right == 10 ? 11 : 10);
    expect(find.byType(ParentDashboardScreen), findsNothing);
    expect(find.text('Not quite. Try this:'), findsOneWidget);
    await _type(tester, _answer(tester));
    expect(find.byType(ParentDashboardScreen), findsOneWidget);

    // Back goes to the child's Home, not to the sum.
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(ParentGateScreen), findsNothing);
    expect(find.text('Hello, Anu!'), findsOneWidget);
  });

  testWidgets('the dashboard shows the child, totals and subjects', (
    tester,
  ) async {
    useScreen(tester, const Size(800, 3000));
    await _start(tester);
    await _openDashboard(tester);
    expect(find.text('Anu'), findsOneWidget);
    expect(find.textContaining('UKG ·'), findsOneWidget);
    expect(find.text('4'), findsNWidgets(2)); // stars and activities done
    expect(find.text('1 / 3'), findsOneWidget); // today's goal
    for (final area in ActivityArea.values) {
      expect(find.byKey(ValueKey(area)), findsOneWidget);
    }
    expect(find.text('1 / 6'), findsOneWidget); // games
    expect(find.text('Trace: A'), findsOneWidget);

    await tapOn(tester, find.byKey(const ValueKey(ActivityArea.games)));
    expect(find.byType(AreaScreen), findsOneWidget);
    expect(find.text('Completed × 2'), findsOneWidget);
    expect(find.text('Not yet'), findsNWidgets(5));
  });

  testWidgets('history lists newest first, then undated activities', (
    tester,
  ) async {
    useScreen(tester, const Size(800, 3000));
    await _start(tester);
    await _openDashboard(tester);
    await tapOn(tester, find.byKey(const ValueKey('history')));
    final tiles = tester
        .widgetList<CompletionTile>(find.byType(CompletionTile))
        .map((t) => (t.activityId, t.stars));
    expect(tiles, [
      ('trace_english_A', 1),
      ('numbers_1', 1),
      ('game_memory', 2),
    ]);
    expect(
      find.text('Tracing · 3 Mar 2027, 10:05 · Completed'),
      findsOneWidget,
    );
    expect(find.textContaining('Date not recorded'), findsOneWidget);
  });

  testWidgets('a new child sees a friendly empty dashboard', (tester) async {
    useScreen(tester, const Size(800, 3000));
    await _start(tester, progress: const LearningProgress());
    await _openDashboard(tester);
    expect(find.text('No activities finished yet.'), findsOneWidget);
  });

  testWidgets('older undated activities are not called "none yet"', (
    tester,
  ) async {
    useScreen(tester, const Size(800, 3000));
    await _start(
      tester,
      progress: const LearningProgress(
        stars: 1,
        completions: {'game_memory': 1},
      ),
    );
    await _openDashboard(tester);
    expect(find.text('No activities finished yet.'), findsNothing);
    expect(find.textContaining('Date not recorded'), findsOneWidget);
  });

  testWidgets('settings change language, sound, class, goal and break', (
    tester,
  ) async {
    useScreen(tester, const Size(800, 2000));
    final app = await _start(tester);
    await _openDashboard(tester);
    await tapOn(tester, find.byIcon(Icons.settings_rounded));
    await tapOn(tester, find.byKey(const ValueKey('soundOn')));
    await tapOn(tester, find.text('LKG'));
    await tapOn(tester, find.text('5 activities'));
    await tapOn(tester, find.text('15 min'));
    await tapOn(tester, find.text('नेपाली'));
    expect(find.text('सेटिङ'), findsOneWidget);
    final saved = app.settings.load();
    expect(
      (saved.language, saved.soundOn, saved.dailyGoal, saved.breakMinutes),
      (AppLanguage.nepali, false, 5, 15),
    );
    final profile = app.profile.load()!;
    expect((profile.nickname, profile.level), ('Anu', LearningLevel.lkg));
  });

  testWidgets('the profile can be edited and keeps its class', (tester) async {
    useScreen(tester, const Size(800, 2000));
    final app = await _start(tester);
    await _openDashboard(tester);
    await tapOn(tester, find.byIcon(Icons.edit_rounded));
    await tester.enterText(find.byType(TextField), ' Maya ');
    final avatar = ChildProfile.avatars.firstWhere((a) => a != '🐯');
    await tapOn(tester, find.byKey(ValueKey(avatar)));
    await tapOn(tester, find.text('Save'));
    final saved = app.profile.load()!;
    expect(
      (saved.nickname, saved.avatar, saved.level),
      ('Maya', avatar, LearningLevel.ukg),
    );
    expect(find.text('Maya'), findsOneWidget);
  });

  testWidgets('reset needs confirmation and keeps profile and settings', (
    tester,
  ) async {
    useScreen(tester, const Size(800, 2000));
    final app = await _start(tester);
    await _openDashboard(tester);
    await tapOn(tester, find.byIcon(Icons.settings_rounded));

    await tapOn(tester, find.byKey(const ValueKey('reset')));
    await tapOn(tester, find.text('Cancel'));
    expect(app.progress.load().stars, 4);

    await tapOn(tester, find.byKey(const ValueKey('reset')));
    await tapOn(tester, find.byKey(const ValueKey('confirmReset')));
    expect(app.progress.load().stars, 0);
    expect(app.progress.load().history, isEmpty);
    expect(app.profile.load()!.nickname, 'Anu');
    expect(app.settings.load().language, AppLanguage.english);
    expect(find.text('Progress was reset'), findsOneWidget);
  });

  testWidgets('leaving the app closes the parent area, even mid-dialog', (
    tester,
  ) async {
    useScreen(tester, const Size(800, 2000));
    final app = await _start(tester);
    await _openDashboard(tester);
    await tapOn(tester, find.byIcon(Icons.settings_rounded));
    await tapOn(tester, find.byKey(const ValueKey('reset')));
    for (final state in const [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tester.pumpAndSettle();
    expect(find.byType(ParentSettingsScreen), findsNothing);
    expect(find.byType(ParentDashboardScreen), findsNothing);
    expect(find.text('Hello, Anu!'), findsOneWidget);
    expect(app.progress.load().stars, 4);
  });

  testWidgets('the break covers the app until an adult holds the lock', (
    tester,
  ) async {
    await _start(tester, breakMinutes: 15);
    final rest = find.text('Time for a little rest!');
    await tester.pump(const Duration(minutes: 14));
    expect(rest, findsNothing);
    await tester.pump(const Duration(minutes: 2));
    await tester.pump();
    expect(rest, findsOneWidget);

    final lock = find.byKey(const ValueKey('endBreak'));
    await tester.tap(lock);
    await tester.pump();
    expect(rest, findsOneWidget);

    final hold = await tester.startGesture(tester.getCenter(lock));
    await tester.pump(const Duration(milliseconds: 200));
    await tester.pump(const Duration(milliseconds: 3100));
    await hold.up();
    await tester.pump();
    expect(rest, findsNothing);

    // It counts again from the start.
    await tester.pump(const Duration(minutes: 14));
    expect(rest, findsNothing);
    await tester.pump(const Duration(minutes: 2));
    await tester.pump();
    expect(rest, findsOneWidget);
  });

  testWidgets('time away counts as a rest', (tester) async {
    final app = await _start(tester, breakMinutes: 15);
    await tester.pump(const Duration(minutes: 14));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.hidden);
    await tester.pump(const Duration(minutes: 6));
    app.clock = () => _now.add(const Duration(minutes: 6));
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump(const Duration(minutes: 14));
    expect(find.text('Time for a little rest!'), findsNothing);
  });

  test('parent settings survive a restart; bad values are ignored', () async {
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    final first = await PrefsSettingsRepository.open();
    expect((first.load().dailyGoal, first.load().breakMinutes), (3, 0));
    await first.save(
      const AppSettings(soundOn: false, dailyGoal: 10, breakMinutes: 45),
    );
    final again = (await PrefsSettingsRepository.open()).load();
    expect(
      (again.soundOn, again.dailyGoal, again.breakMinutes),
      (false, 10, 45),
    );
    await first.save(const AppSettings(dailyGoal: 99, breakMinutes: -1));
    final safe = (await PrefsSettingsRepository.open()).load();
    expect((safe.dailyGoal, safe.breakMinutes), (3, 0));
  });

  for (final (name, size, scale) in [
    ('small phone', const Size(320, 568), 1.0),
    ('small phone with large text', const Size(320, 568), 2.0),
    ('landscape phone', const Size(720, 360), 1.0),
    ('tablet', const Size(1280, 800), 1.0),
  ]) {
    for (final language in AppLanguage.values) {
      testWidgets('parent screens fit a $name in ${language.name}', (
        tester,
      ) async {
        useScreen(tester, size, scale);
        await _start(tester, language: language);
        await _openDashboard(tester);

        Future<void> visit(Finder button) async {
          await _scrollTap(tester, button);
          // Scrolls to the end so that every row is laid out.
          for (var i = 0; i < 12; i++) {
            await tester.drag(
              find.byType(Scrollable).first,
              const Offset(0, -300),
              warnIfMissed: false,
            );
            await tester.pump();
          }
          await tester.pumpAndSettle();
          expect(tester.takeException(), isNull, reason: '$button');
          await tester.pageBack();
          await tester.pumpAndSettle();
        }

        await visit(find.byIcon(Icons.edit_rounded));
        for (final area in ActivityArea.values) {
          await visit(find.byKey(ValueKey(area)));
        }
        await visit(find.byKey(const ValueKey('history')));
        await tapOn(tester, find.byIcon(Icons.settings_rounded));
        await _scrollTap(tester, find.byKey(const ValueKey('reset')));
        expect(find.byType(AlertDialog), findsOneWidget);
        expect(tester.takeException(), isNull);
      });
    }
  }
}
