import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sano_sathi/app/app.dart';
import 'package:sano_sathi/core/l10n/strings.dart';
import 'package:sano_sathi/features/content/domain/learning_level.dart';
import 'package:sano_sathi/features/home/presentation/home_sections.dart';
import 'package:sano_sathi/features/profile/domain/child_profile.dart';
import 'package:sano_sathi/features/settings/domain/app_settings.dart';

import 'support.dart';

/// Opens every Home tile and every menu choice, plus one screen further where
/// there is a grid of things to pick, and fails on any overflow or error.
void main() {
  for (final (name, size, scale) in [
    ('small phone', const Size(320, 568), 1.0),
    ('small phone with large text', const Size(320, 568), 2.0),
    ('landscape phone', const Size(720, 360), 1.0),
    ('tablet', const Size(1280, 800), 1.0),
  ]) {
    for (final language in AppLanguage.values) {
      testWidgets('every screen fits a $name in ${language.name}', (
        tester,
      ) async {
        useScreen(tester, size, scale);
        final strings = Strings(language);
        final app = Harness(
          child: const ChildProfile(
            nickname: 'Anu',
            avatar: '🐯',
            level: LearningLevel.ukg,
          ),
          settings: AppSettings(language: language),
        );
        await tester.pumpWidget(app.wrap(const SanoSathiApp()));
        await tester.pumpAndSettle();
        final navigator = tester.state<NavigatorState>(find.byType(Navigator));

        Future<void> open(Key key) async {
          await tester.scrollUntilVisible(
            find.byKey(key),
            150,
            scrollable: find.byType(Scrollable).last,
          );
          await tapOn(tester, find.byKey(key));
          expect(tester.takeException(), isNull, reason: '$key');
        }

        Future<void> home() async {
          navigator.popUntil((route) => route.isFirst);
          await tester.pumpAndSettle();
        }

        for (final section in HomeSection.values) {
          final options = section.options(LearningLevel.ukg, strings);
          expect(options, isNotEmpty, reason: section.name);
          for (final option in options) {
            await home();
            tester
                .state<ScrollableState>(find.byType(Scrollable).first)
                .position
                .jumpTo(0);
            await tester.pumpAndSettle();
            await open(ValueKey(section));
            if (options.length > 1) await open(option.key);

            // The first card of a set list, or letter of a tracing list.
            final grid = find.byType(GridView);
            if (grid.evaluate().isNotEmpty) {
              await tapOn(
                tester,
                find.descendant(of: grid, matching: find.byType(InkWell)).first,
              );
              expect(tester.takeException(), isNull, reason: '${option.key}');
            }
          }
        }
      });
    }
  }
}
