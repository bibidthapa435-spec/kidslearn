// Writes the list that tool/letter_voices.py records: every Nepali letter, what
// is said for it, and the name of its file.
// Run from the project root: dart run tool/nepali_letters.dart
import 'dart:convert';
import 'dart:io';

import 'package:sano_sathi/features/content/data/catalog.dart';
import 'package:sano_sathi/features/content/domain/learning_item.dart';

String nepaliLettersJson() => const JsonEncoder.withIndent(' ').convert([
  for (final set in Catalog.sets)
    if (set.category == LearningCategory.nepaliLetters)
      for (final item in set.items)
        {
          'letter': (item.visual as LetterVisual).letter,
          'say': item.spokenNepali,
          'file': 'ne_${item.clip}.mp3',
        },
]);

void main() =>
    File('tool/nepali_letters.json')
        .writeAsStringSync('${nepaliLettersJson()}\n');
