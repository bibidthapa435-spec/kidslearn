import 'package:flutter/widgets.dart';

import '../../../core/l10n/strings.dart';
import '../../../core/services/sound_effect.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/menu_widgets.dart';
import '../../content/data/catalog.dart';
import '../../content/domain/learning_item.dart';
import '../../content/domain/learning_level.dart';
import '../../progress/domain/activity.dart';
import '../../quiz/domain/quiz.dart';
import '../../quiz/presentation/quiz_screen.dart';
import '../../settings/domain/app_settings.dart';
import '../domain/memory_game.dart';
import '../domain/spell_game.dart';
import 'memory_screen.dart';
import 'spell_screen.dart';
import 'xylophone_screen.dart';

List<LearningItem> _itemsOf(LearningCategory category, LearningLevel level) => [
  for (final set in Catalog.setsFor(category, level)) ...set.items,
];

/// The letter alone, without its example word.
LearningItem _bare(LearningItem item) {
  final letter = (item.visual as LetterVisual).letter;
  return LearningItem(
    id: item.id,
    english: letter,
    nepali: letter,
    visual: LetterVisual(letter),
  );
}

/// The youngest find one missing letter, and older children build the word.
List<MenuOption> spellOptions(LearningLevel level, Strings strings) {
  const color = Color(0xFFB4570B);
  final young = level == LearningLevel.nursery;
  return [
    for (final (id, language, letters) in const [
      (ActivityIds.spellEnglish, AppLanguage.english, 'ABC'),
      (ActivityIds.spellNepali, AppLanguage.nepali, 'कखग'),
    ])
      MenuOption(
        key: ValueKey(id),
        label: '${strings.buildWord} $letters',
        picture: '🧩',
        color: color,
        builder: (_) => SpellScreen(
          progressId: id,
          title: '${strings.buildWord} $letters',
          color: color,
          words: spellWords(language, level),
          gaps: young ? 1 : null,
          extraLetters: level == LearningLevel.lkg ? 0 : 2,
          language: language,
        ),
      ),
  ];
}

List<MenuOption> gameOptions(LearningLevel level, Strings strings) {
  final findColor = AppColors.category(LearningCategory.shapes);
  final memoryColor = AppColors.category(LearningCategory.colors);
  final balloonColor = AppColors.category(LearningCategory.nepaliLetters);
  const musicColor = Color(0xFF0E7490);
  return [
    MenuOption(
      key: const ValueKey(ActivityIds.findIt),
      label: strings.findIt,
      picture: '🔍',
      color: findColor,
      builder: (_) => QuizScreen(
        progressId: ActivityIds.findIt,
        title: strings.findIt,
        color: findColor,
        pools: [
          for (final category in const [
            LearningCategory.numbers,
            LearningCategory.colors,
            LearningCategory.shapes,
            LearningCategory.animals,
            LearningCategory.birds,
            LearningCategory.fruits,
            LearningCategory.vegetables,
            LearningCategory.vehicles,
            LearningCategory.body,
            LearningCategory.nature,
          ])
            _itemsOf(category, level),
        ],
        choices: choicesFor(level),
        language: strings.language,
        tune: SoundEffect.victory,
      ),
    ),
    MenuOption(
      key: const ValueKey(ActivityIds.balloons),
      label: strings.balloons,
      picture: '🎈',
      color: balloonColor,
      builder: (_) => QuizScreen(
        progressId: ActivityIds.balloons,
        title: strings.balloons,
        color: balloonColor,
        balloons: true,
        pools: [
          [
            for (final item in _itemsOf(
              strings.language == AppLanguage.nepali
                  ? LearningCategory.nepaliLetters
                  : LearningCategory.englishLetters,
              level,
            ))
              _bare(item),
          ],
          _itemsOf(LearningCategory.numbers, level).take(20).toList(),
        ],
        choices: switch (level) {
          LearningLevel.nursery => 3,
          LearningLevel.lkg => 4,
          LearningLevel.ukg => 6,
        },
        language: strings.language,
        tune: SoundEffect.victory,
      ),
    ),
    MenuOption(
      key: const ValueKey(ActivityIds.music),
      label: strings.xylophone,
      picture: '🎹',
      color: musicColor,
      builder: (_) => const XylophoneScreen(color: musicColor),
    ),
    ...spellOptions(level, strings),
    MenuOption(
      key: const ValueKey(ActivityIds.memoryMatch),
      label: strings.memoryMatch,
      picture: '🃏',
      color: memoryColor,
      builder: (_) => MemoryScreen(
        items: [
          ..._itemsOf(LearningCategory.animals, level),
          ..._itemsOf(LearningCategory.fruits, level),
        ],
        pairs: memoryPairsFor(level),
        color: memoryColor,
      ),
    ),
  ];
}
