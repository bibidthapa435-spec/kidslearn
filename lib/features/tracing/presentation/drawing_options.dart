import 'package:flutter/widgets.dart';

import '../../../core/l10n/strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/menu_widgets.dart';
import '../../content/data/catalog.dart';
import '../../content/domain/learning_item.dart';
import '../../content/domain/learning_level.dart';
import '../domain/trace_items.dart';
import 'free_drawing_screen.dart';
import 'trace_menu_screen.dart';

/// The letters or numbers a child at [level] can trace.
List<LearningItem> traceItems(LearningCategory category, LearningLevel level) =>
    [
      for (final set in Catalog.setsFor(category, level))
        if (level.includes(traceLevelOf(set))) ...set.items,
    ];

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
