import 'package:flutter/widgets.dart';

import '../../../core/l10n/strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/menu_widgets.dart';
import '../../content/data/catalog.dart';
import '../../content/domain/learning_item.dart';
import '../../content/domain/learning_level.dart';
import '../../games/presentation/game_options.dart';
import '../../learning/presentation/category_screen.dart';
import '../../progress/domain/activity.dart';
import '../../settings/domain/app_settings.dart';
import '../domain/quiz.dart';
import 'quiz_screen.dart';

/// Letters that have an example picture to listen for.
List<LearningItem> _lettersWithPictures(
  LearningCategory category,
  LearningLevel level,
) => [
  for (final set in Catalog.setsFor(category, level))
    for (final item in set.items)
      if (item.visual case LetterVisual(example: != null)) item,
];

List<MenuOption> phonicsOptions(LearningLevel level, Strings strings) {
  MenuOption listen(
    LearningCategory category,
    AppLanguage language,
    String id,
  ) {
    final title = '${strings.listen} ${strings.category(category)}';
    final color = AppColors.category(category);
    return MenuOption(
      key: ValueKey(id),
      label: title,
      picture: '👂',
      color: color,
      builder: (_) => QuizScreen(
        progressId: id,
        title: title,
        color: color,
        pools: [_lettersWithPictures(category, level)],
        choices: choicesFor(level),
        language: language,
      ),
    );
  }

  return [
    listen(
      LearningCategory.englishLetters,
      AppLanguage.english,
      ActivityIds.listenEnglish,
    ),
    listen(
      LearningCategory.nepaliLetters,
      AppLanguage.nepali,
      ActivityIds.listenNepali,
    ),
    ...spellOptions(level, strings),
    if (Catalog.setsFor(LearningCategory.words, level).isNotEmpty)
      MenuOption(
        key: const ValueKey(LearningCategory.words),
        label: strings.category(LearningCategory.words),
        picture: categoryPicture(LearningCategory.words),
        color: AppColors.category(LearningCategory.words),
        builder: (_) => categoryDestination(LearningCategory.words, level),
      ),
  ];
}
