// Lists everything the app says aloud, with the name of its recording.
// Run from the project root: dart run tool/spoken_words.dart > words.json
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:sano_sathi/core/l10n/strings.dart';
import 'package:sano_sathi/core/services/clip_name.dart';
import 'package:sano_sathi/features/activities/data/montessori_content.dart';
import 'package:sano_sathi/features/activities/domain/montessori_activity.dart';
import 'package:sano_sathi/features/activities/domain/round_builder.dart';
import 'package:sano_sathi/features/activities/domain/rounds.dart';
import 'package:sano_sathi/features/content/data/catalog.dart';
import 'package:sano_sathi/features/content/domain/learning_item.dart';
import 'package:sano_sathi/features/content/domain/learning_level.dart';
import 'package:sano_sathi/features/games/domain/spell_game.dart';
import 'package:sano_sathi/features/settings/domain/app_settings.dart';
import 'package:sano_sathi/features/songs/domain/songs.dart';

Set<String> spokenWords(AppLanguage language) {
  final nepali = language == AppLanguage.nepali;
  final strings = Strings(language);
  final words = <String>{
    '${strings.hello}!',
    ...strings.praises,
    strings.voiceSample,
    for (final category in LearningCategory.values) strings.category(category),
    for (final group in ActivityGroup.values) strings.group(group),
    strings.shapesAndColors,
    strings.animalsAndBirds,
    strings.fruitsAndVegetables,
    strings.myWorld,
    strings.garden,
    strings.phonics,
    strings.drawing,
    strings.games,
  };
  for (final item in Catalog.sets.expand((set) => set.items)) {
    words.addAll(
      nepali
          ? [item.spokenNepali, item.lessonNepali]
          : [
              if (item.english.isNotEmpty) item.spokenEnglish,
              item.lessonEnglish,
            ],
    );
    if (item.visual case LetterVisual(:final letter)) words.add(letter);
  }
  words.add(strings.songs);
  for (final song in songs.where((s) => s.language == language)) {
    words.addAll(song.lines.map(Song.words));
  }
  for (final level in LearningLevel.values) {
    for (final word in spellWords(language, level)) {
      words.add(word.word.toLowerCase());
    }
  }
  // Rounds are made by chance, so many are made to meet every answer.
  for (final activity in MontessoriActivity.values) {
    for (final step in activity.steps) {
      for (var seed = 0; seed < 400; seed++) {
        if (activity == MontessoriActivity.mathsNumber) break;
        for (final round in RoundBuilder(
          montessoriContent,
          Random(seed),
        ).build(activity, step)) {
          words.add(round.instruction.of(language));
          if (round case ChoiceRound(:final choices, :final answer)) {
            words.add(choices[answer].label.of(language));
          }
        }
      }
    }
  }
  return words..remove('');
}

void main() => stdout.add(
  utf8.encode(
    jsonEncode([
      for (final language in AppLanguage.values)
        for (final text in spokenWords(language).toList()..sort())
          {
            'language': language == AppLanguage.nepali ? 'ne' : 'en',
            'text': text,
            'file': clipName(text, nepali: language == AppLanguage.nepali),
          },
    ]),
  ),
);
