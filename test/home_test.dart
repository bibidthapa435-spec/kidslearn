import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sano_sathi/app/app.dart';
import 'package:sano_sathi/features/content/domain/learning_level.dart';
import 'package:sano_sathi/features/home/presentation/home_sections.dart';
import 'package:sano_sathi/features/home/presentation/home_tiles.dart';
import 'package:sano_sathi/features/parent/presentation/parent_gate_screen.dart';
import 'package:sano_sathi/features/profile/domain/child_profile.dart';
import 'package:sano_sathi/features/progress/domain/learning_progress.dart';
import 'package:sano_sathi/features/progress/presentation/my_progress_screen.dart';
import 'package:sano_sathi/features/progress/presentation/rewards_screen.dart';
import 'package:sano_sathi/features/settings/domain/app_settings.dart';

import 'support.dart';

void main() {
  test('tiles are shared out, so none is left alone', () {
    expect(tileRows(7, 4), [4, 3]);
    expect(tileRows(8, 3), [3, 3, 2]);
    expect(tileRows(9, 5), [5, 4]);
    expect(tileRows(0, 3), isEmpty);
  });

  test('every tile has its picture', () {
    for (final section in HomeSection.values) {
      if (section.art case final art?) {
        expect(File('assets/images/home/$art.webp').existsSync(), isTrue);
      }
    }
  });

  testWidgets('the first screen is in English', (tester) async {
    await tester.pumpWidget(Harness().wrap(const SanoSathiApp()));
    expect(find.text('Sano Sathi'), findsOneWidget);
    expect(find.text('Start'), findsOneWidget);
  });

  for (final (size, scale) in [
    (const Size(320, 568), 2.0),
    (const Size(720, 360), 1.0),
    (const Size(1280, 800), 1.0),
  ]) {
    for (final language in AppLanguage.values) {
      testWidgets('the menu at the foot of Home: $size ${language.name}', (
        tester,
      ) async {
        useScreen(tester, size, scale);
        final app = Harness(
          child: const ChildProfile(
            nickname: 'Anu',
            avatar: '🐼',
            level: LearningLevel.ukg,
          ),
          settings: AppSettings(language: language),
        );
        app.progress.value = const LearningProgress(stars: 250);
        await tester.pumpWidget(app.wrap(const SanoSathiApp()));
        await tester.pumpAndSettle();
        for (final (key, screen) in [
          ('nav_progress', MyProgressScreen),
          ('nav_rewards', RewardsScreen),
          ('nav_settings', ParentGateScreen),
          ('nav_parents', ParentGateScreen),
          ('nav_home', CustomScrollView),
        ]) {
          await tester.tap(find.byKey(ValueKey(key)));
          await tester.pumpAndSettle();
          expect(find.byType(screen), findsWidgets);
          expect(tester.takeException(), isNull, reason: key);
          if (key != 'nav_home') {
            await tester.binding.handlePopRoute();
            await tester.pumpAndSettle();
          }
        }
        for (final art in ['puzzle', 'gamepad']) {
          final viewAll = find.byKey(ValueKey('viewAll_$art'));
          await tester.scrollUntilVisible(viewAll, 100);
          await tapOn(tester, viewAll);
          expect(find.byType(HomeTile), findsWidgets);
          expect(tester.takeException(), isNull);
          await tester.binding.handlePopRoute();
          await tester.pumpAndSettle();
        }
      });
    }
  }
}
