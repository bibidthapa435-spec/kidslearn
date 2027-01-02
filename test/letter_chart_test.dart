import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sano_sathi/app/app.dart';
import 'package:sano_sathi/features/content/domain/learning_item.dart';
import 'package:sano_sathi/features/content/domain/learning_level.dart';
import 'package:sano_sathi/features/home/presentation/home_sections.dart';
import 'package:sano_sathi/features/learning/presentation/card_set_screen.dart';
import 'package:sano_sathi/features/learning/presentation/letter_chart_screen.dart';
import 'package:sano_sathi/features/profile/domain/child_profile.dart';
import 'package:sano_sathi/features/settings/domain/app_settings.dart';

import 'support.dart';

final _english = 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.split('');
const _consonants = [
  'क', 'ख', 'ग', 'घ', 'ङ', 'च', 'छ', 'ज', 'झ', 'ञ', 'ट', 'ठ', //
  'ड', 'ढ', 'ण', 'त', 'थ', 'द', 'ध', 'न', 'प', 'फ', 'ब', 'भ', //
  'म', 'य', 'र', 'ल', 'व', 'श', 'ष', 'स', 'ह', 'क्ष', 'त्र', 'ज्ञ', //
];
const _vowels = [
  'अ', 'आ', 'इ', 'ई', 'उ', 'ऊ', 'ऋ', 'ए', 'ऐ', 'ओ', 'औ', 'अं', 'अः', //
];

Finder _letter(String letter) => find.byKey(ValueKey('letter_$letter'));

/// The letter in "A for Apple." or "क, बाट कलम".
String _taught(String text) =>
    RegExp(r'^(?:This is )?([^\s.,]+)').firstMatch(text)![1]!;

void main() {
  for (final (name, size, scale) in [
    ('phone', const Size(375, 812), 1.0),
    ('small, large text', const Size(320, 568), 2.0),
    ('landscape', const Size(720, 360), 1.0),
    ('tablet', const Size(1280, 800), 1.0),
  ]) {
    for (final (category, letters, language) in [
      (LearningCategory.englishLetters, _english, AppLanguage.english),
      (
        LearningCategory.nepaliLetters,
        [..._consonants, ..._vowels],
        AppLanguage.nepali,
      ),
    ]) {
      testWidgets('${category.name}: every letter can be touched and heard, in '
          'order: $name', (tester) async {
        useScreen(tester, size, scale);
        final app = Harness();
        await tester.pumpWidget(
          app.wrap(MaterialApp(home: LetterChartScreen(category: category))),
        );
        await tester.pumpAndSettle();
        app.audio.spoken.clear();
        for (final letter in letters) {
          await tester.scrollUntilVisible(
            _letter(letter),
            60,
            scrollable: find.byType(Scrollable).first,
          );
          await tapOn(tester, _letter(letter));
          expect(tester.takeException(), isNull, reason: letter);
        }
        expect([
          for (final (text, _) in app.audio.spoken) _taught(text),
        ], letters);
        expect(app.audio.spoken.map((s) => s.$2).toSet(), {language});
        // Each letter asks for the recording made for it, in the same order.
        if (language == AppLanguage.nepali) {
          final list = jsonDecode(
            File('tool/nepali_letters.json').readAsStringSync(),
          ) as List;
          expect(
            {for (final clip in app.audio.clips) 'ne_$clip.mp3'},
            {for (final item in list) (item as Map)['file']},
          );
        }
        expect(app.progress.value.stars, 0);
      });
    }
  }

  testWidgets('Nursery can open the whole alphabet and still its own cards', (
    tester,
  ) async {
    useScreen(tester, const Size(375, 812));
    final app = Harness(
      child: const ChildProfile(
        nickname: '',
        avatar: '🐼',
        level: LearningLevel.nursery,
      ),
    );
    await tester.pumpWidget(app.wrap(const SanoSathiApp()));
    await tapOn(tester, find.byKey(const ValueKey(HomeSection.englishLetters)));
    await tapOn(tester, find.byKey(const ValueKey('letterChart')));
    await tapOn(tester, _letter('C'));
    expect(app.audio.spoken.last, ('C for Cat.', AppLanguage.english));
    expect(find.text('Cat'), findsOneWidget);
    await tapOn(tester, find.byKey(const ValueKey('chosenLetter')));
    expect(app.audio.spoken.last.$1, 'C for Cat.');

    await tapOn(tester, find.byTooltip('पछाडि'));
    await tapOn(tester, find.byKey(const ValueKey('english_a')));
    expect(find.byType(CardSetScreen), findsOneWidget);
  });
}
