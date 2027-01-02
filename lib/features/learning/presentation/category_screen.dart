import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/strings_provider.dart';
import '../../../core/services/sound_effect.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/child_widgets.dart';
import '../../../core/widgets/menu_widgets.dart';
import '../../content/data/catalog.dart';
import '../../content/domain/learning_item.dart';
import '../../content/domain/learning_level.dart';
import '../../progress/presentation/progress_notifier.dart';
import '../../settings/domain/app_settings.dart';
import '../../settings/presentation/settings_notifier.dart';
import 'card_set_screen.dart';
import 'item_visual_view.dart';
import 'letter_chart_screen.dart';

String categoryPicture(LearningCategory category) => switch (category) {
  LearningCategory.englishLetters => '🔤',
  LearningCategory.nepaliLetters => 'कख',
  LearningCategory.numbers => '🔢',
  LearningCategory.colors => '🎨',
  LearningCategory.shapes => '🔷',
  LearningCategory.animals => '🐘',
  LearningCategory.birds => '🦚',
  LearningCategory.fruits => '🍎',
  LearningCategory.vegetables => '🥕',
  LearningCategory.words => '📖',
  LearningCategory.vehicles => '🚗',
  LearningCategory.body => '✋',
  LearningCategory.nature => '🌳',
};

/// Opens a subject: straight to the cards when there is only one set.
Widget categoryDestination(LearningCategory category, LearningLevel level) {
  final sets = Catalog.setsFor(category, level);
  // Letters always have a menu, because it also offers the whole alphabet.
  return sets.length == 1 && letterChartTitle(category) == null
      ? CardSetScreen(set: sets.single)
      : CategoryScreen(category: category, sets: sets);
}

class CategoryScreen extends ConsumerWidget {
  const CategoryScreen({super.key, required this.category, required this.sets});

  final LearningCategory category;
  final List<LearningSet> sets;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final progress = ref.watch(progressProvider);
    final language = ref.watch(settingsProvider.select((s) => s.language));
    final color = AppColors.category(category);
    final chart = letterChartTitle(category);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(title: strings.category(category), color: color),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: tileGridDelegate,
                itemCount: sets.length + (chart == null ? 0 : 1),
                itemBuilder: (context, position) {
                  if (chart != null && position == 0) {
                    return MenuTile(
                      key: const ValueKey('letterChart'),
                      label: chart,
                      picture: categoryPicture(category),
                      color: color,
                      onTap: () => openScreen(
                        context,
                        (_) => LetterChartScreen(category: category),
                      ),
                    );
                  }
                  final index = position - (chart == null ? 0 : 1);
                  final set = sets[index];
                  final first = set.items.first;
                  final name = language == AppLanguage.nepali
                      ? first.nepali
                      : first.english;
                  return Semantics(
                    label: '$name ${index + 1}',
                    child: TapCard(
                      key: ValueKey(set.id),
                      sound: SoundEffect.navigate,
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute<void>(
                          builder: (_) => CardSetScreen(set: set),
                        ),
                      ),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: Padding(
                              padding: const EdgeInsets.all(12),
                              child: ItemVisualView(
                                visual: first.visual,
                                color: AppColors.candy(index),
                                language: language,
                              ),
                            ),
                          ),
                          if (progress.isCompleted(set.id))
                            Positioned(
                              right: 0,
                              top: 0,
                              child: Icon(
                                Icons.star_rounded,
                                size: 40,
                                color: AppColors.star,
                                semanticLabel: strings.done,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
