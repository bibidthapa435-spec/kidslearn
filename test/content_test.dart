import 'package:flutter_test/flutter_test.dart';
import 'package:sano_sathi/features/content/data/catalog.dart';
import 'package:sano_sathi/features/content/data/number_names.dart';
import 'package:sano_sathi/features/content/domain/learning_item.dart';
import 'package:sano_sathi/features/content/domain/learning_level.dart';

List<LearningItem> _items(LearningCategory category, LearningLevel level) => [
  for (final set in Catalog.setsFor(category, level)) ...set.items,
];

void main() {
  test('set and item ids are unique', () {
    final setIds = [for (final set in Catalog.sets) set.id];
    expect(setIds.toSet(), hasLength(setIds.length));
    final itemIds = [
      for (final set in Catalog.sets) ...set.items.map((i) => i.id),
    ];
    expect(itemIds.toSet(), hasLength(itemIds.length));
  });

  test('every item has a Nepali name and something to say', () {
    for (final set in Catalog.sets) {
      for (final item in set.items) {
        expect(item.nepali, isNotEmpty, reason: item.id);
        expect(item.spokenNepali, isNotEmpty, reason: item.id);
        if (set.category != LearningCategory.nepaliLetters) {
          expect(item.english, isNotEmpty, reason: item.id);
        }
      }
    }
  });

  test('alphabets are complete', () {
    String letters(LearningCategory c) => _items(
      c,
      LearningLevel.ukg,
    ).map((i) => (i.visual as LetterVisual).letter).join(' ');
    expect(
      letters(LearningCategory.englishLetters),
      'A B C D E F G H I J K L M N O P Q R S T U V W X Y Z',
    );
    expect(
      letters(LearningCategory.nepaliLetters),
      'अ आ इ ई उ ऊ ऋ ए ऐ ओ औ अं अः '
      'क ख ग घ ङ च छ ज झ ञ ट ठ ड ढ ण त थ द ध न '
      'प फ ब भ म य र ल व श ष स ह क्ष त्र ज्ञ',
    );
  });

  test('numbers reach 10, 50 and 100 by level', () {
    for (final (level, last) in [
      (LearningLevel.nursery, 10),
      (LearningLevel.lkg, 50),
      (LearningLevel.ukg, 100),
    ]) {
      final values = _items(
        LearningCategory.numbers,
        level,
      ).map((i) => (i.visual as NumberVisual).value).toList();
      expect(values, [for (var n = 1; n <= last; n++) n]);
    }
  });

  test('letters are taught the way a teacher says them', () {
    final a = _items(LearningCategory.englishLetters, LearningLevel.ukg).first;
    expect(a.lessonEnglish, 'This is A. A for Apple.');
    final ka = _items(
      LearningCategory.nepaliLetters,
      LearningLevel.ukg,
    ).firstWhere((item) => item.id == 'nepali_क');
    expect(ka.lessonNepali, startsWith('यो क हो। क, '));
  });

  test('number names', () {
    expect(nepaliNumberNames, hasLength(100));
    expect(nepaliNumberNames.toSet(), hasLength(100));
    expect(englishNumberName(1), 'One');
    expect(englishNumberName(15), 'Fifteen');
    expect(englishNumberName(40), 'Forty');
    expect(englishNumberName(99), 'Ninety-nine');
    expect(englishNumberName(100), 'One hundred');
    expect(() => englishNumberName(0), throwsRangeError);
    expect(nepaliDigits(100), '१००');
  });

  test('a level includes the ones below it, and no empty subject', () {
    final nursery = Catalog.categoriesFor(LearningLevel.nursery);
    expect(nursery, isNot(contains(LearningCategory.birds)));
    expect(Catalog.categoriesFor(LearningLevel.lkg), containsAll(nursery));
    for (final level in LearningLevel.values) {
      for (final category in Catalog.categoriesFor(level)) {
        expect(_items(category, level), isNotEmpty);
      }
    }
  });
}
