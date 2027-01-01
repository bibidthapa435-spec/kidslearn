import 'package:flutter/widgets.dart';

import '../../../core/l10n/strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/menu_widgets.dart';
import '../../content/data/catalog.dart';
import '../../content/domain/learning_item.dart';
import '../../content/domain/learning_level.dart';
import 'free_drawing_screen.dart';
import 'trace_menu_screen.dart';

/// Younger children trace 1 to 10. Two and three digits wait until UKG.
List<LearningItem> traceItems(LearningCategory category, LearningLevel level) {
  final items = [
    for (final set in Catalog.setsFor(category, level)) ...set.items,
  ];
  return category == LearningCategory.numbers && level != LearningLevel.ukg
      ? items.take(10).toList()
      : items;
}

List<MenuOption> drawingOptions(LearningLevel level, Strings strings) => [
  MenuOption(
    key: const ValueKey('free_drawing'),
    label: strings.freeDrawing,
    picture: '🖍️',
    color: AppColors.category(LearningCategory.birds),
    builder: (_) => const FreeDrawingScreen(),
  ),
  for (final (category, picture) in const [
    (LearningCategory.englishLetters, 'A'),
    (LearningCategory.nepaliLetters, 'क'),
    (LearningCategory.numbers, '1'),
  ])
    MenuOption(
      key: ValueKey('trace_${category.name}'),
      label: strings.category(category),
      picture: picture,
      color: AppColors.category(category),
      builder: (_) => TraceMenuScreen(
        title: strings.category(category),
        color: AppColors.category(category),
        items: traceItems(category, level),
      ),
    ),
];
