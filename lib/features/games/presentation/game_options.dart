import 'package:flutter/widgets.dart';

import '../../../core/l10n/strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/menu_widgets.dart';
import '../../content/data/catalog.dart';
import '../../content/domain/learning_item.dart';
import '../../content/domain/learning_level.dart';
import '../../progress/domain/activity.dart';
import '../../quiz/domain/quiz.dart';
import '../../quiz/presentation/quiz_screen.dart';
import '../domain/memory_game.dart';
import 'memory_screen.dart';

List<LearningItem> _itemsOf(LearningCategory category, LearningLevel level) => [
  for (final set in Catalog.setsFor(category, level)) ...set.items,
];

List<MenuOption> gameOptions(LearningLevel level, Strings strings) {
  final findColor = AppColors.category(LearningCategory.shapes);
  final memoryColor = AppColors.category(LearningCategory.colors);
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
          ])
            _itemsOf(category, level),
        ],
        choices: choicesFor(level),
        language: strings.language,
      ),
    ),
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
