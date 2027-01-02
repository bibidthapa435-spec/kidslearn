import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sano_sathi/features/content/data/catalog.dart';
import 'package:sano_sathi/features/learning/presentation/card_set_screen.dart';
import 'package:sano_sathi/features/learning/presentation/lesson_scene.dart';
import 'package:sano_sathi/features/learning/presentation/lesson_words.dart';
import 'package:sano_sathi/features/settings/domain/app_settings.dart';

import 'support.dart';

void main() {
  testWidgets('a touched letter is sung among stars, then shown again', (
    tester,
  ) async {
    useScreen(tester, const Size(400, 850));
    final app = Harness(
      settings: const AppSettings(language: AppLanguage.english),
    );
    final set = Catalog.sets.singleWhere((s) => s.id == 'nepali_ka');
    await tester.pumpWidget(
      app.wrap(MaterialApp(home: CardSetScreen(set: set))),
    );
    await tester.pumpAndSettle();
    expect(find.text('Learn Nepali Alphabet'), findsOneWidget);
    expect(find.text('This is “क” (Ka).'), findsOneWidget);
    expect(find.text('1 / 10'), findsOneWidget);

    app.audio.talking = Completer();
    await tester.tap(find.byKey(const ValueKey('lessonCard')));
    await tester.pump(const Duration(seconds: 3));
    expect(find.text('क, बाट कलम!'), findsOneWidget);
    expect(find.byType(SingingStars), findsOneWidget);
    expect(app.audio.spoken.last.$1, 'क, बाट कलम');
    app.audio.talking!.complete();
    await tester.pumpAndSettle();
    expect(find.byType(SingingStars), findsNothing);

    // Moving on in the middle of a song shows the next card at once.
    await tester.tap(find.byTooltip('Listen'));
    await tester.pump();
    await tapOn(tester, find.byTooltip('Next'));
    expect(find.text('This is “ख” (Kha).'), findsOneWidget);
    expect(find.text('2 / 10'), findsOneWidget);
  });

  test('every Nepali letter tells an English reader how it sounds', () {
    for (final set in Catalog.sets) {
      if (!set.id.startsWith('nepali_')) continue;
      for (final item in set.items) {
        expect(showingWords(item, AppLanguage.english), contains('('));
      }
    }
  });
}
