import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/strings.dart';
import '../../../core/l10n/strings_provider.dart';
import '../../../core/services/sound_effect.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/menu_widgets.dart';
import '../../content/data/catalog.dart';
import '../../content/data/number_names.dart';
import '../../content/domain/learning_item.dart';
import '../../content/domain/learning_level.dart';
import '../../progress/presentation/progress_notifier.dart';
import '../../quiz/domain/quiz.dart';
import '../../quiz/presentation/quiz_screen.dart';
import '../../settings/domain/app_settings.dart';
import '../domain/montessori_activity.dart';
import 'rounds_screen.dart';

String _picture(MontessoriActivity activity) => switch (activity) {
  MontessoriActivity.sortColor => '🎨',
  MontessoriActivity.sortShape => '🔷',
  MontessoriActivity.sortSize => '🐘🐁',
  MontessoriActivity.sortKind => '🧺',
  MontessoriActivity.matchSame => '🧦',
  MontessoriActivity.matchShadow => '👤',
  MontessoriActivity.matchHome => '🏠',
  MontessoriActivity.matchEnglish => '🔤',
  MontessoriActivity.matchNepali => 'कख',
  MontessoriActivity.matchQuantity => '🔢',
  MontessoriActivity.patternColor => '🔴🔵',
  MontessoriActivity.patternShape => '🔷⭐',
  MontessoriActivity.patternObject => '🍎🍌',
  MontessoriActivity.puzzlePicture => '🖼️',
  MontessoriActivity.puzzleShape => '🔷',
  MontessoriActivity.puzzleAnimal => '🐘',
  MontessoriActivity.mathsCount => '🧮',
  MontessoriActivity.mathsNumber => '👂',
  MontessoriActivity.mathsAdd => '1+2',
  MontessoriActivity.mathsSubtract => '3−1',
  MontessoriActivity.mathsCompare => '< >',
};

/// What one Home tile offers a child at [level].
List<MenuOption> montessoriOptions(
  ActivityGroup group,
  LearningLevel level,
  Strings strings,
) => [
  for (final activity in MontessoriActivity.values)
    if (activity.group == group)
      if (activity.stepsFor(level) case final steps when steps.isNotEmpty)
        MenuOption(
          key: ValueKey(activity),
          label: strings.montessori(activity),
          picture: _picture(activity),
          color: AppColors.group(group),
          builder: (_) => steps.length == 1
              ? montessoriScreen(activity, steps.single, strings)
              : StepsScreen(activity: activity, steps: steps),
        ),
];

/// One step, ready to play.
Widget montessoriScreen(
  MontessoriActivity activity,
  LearningLevel step,
  Strings strings,
) {
  final title = strings.montessori(activity);
  final color = AppColors.group(activity.group);
  return activity == MontessoriActivity.mathsNumber
      ? QuizScreen(
          progressId: activity.idFor(step),
          title: title,
          color: color,
          pools: [
            for (final set in Catalog.sets)
              if (set.category == LearningCategory.numbers &&
                  set.minLevel == step)
                set.items,
          ],
          choices: choicesFor(step),
          language: strings.language,
          tune: SoundEffect.level,
        )
      : RoundsScreen(
          activity: activity,
          step: step,
          title: title,
          color: color,
          language: switch (activity) {
            MontessoriActivity.matchEnglish => AppLanguage.english,
            MontessoriActivity.matchNepali => AppLanguage.nepali,
            _ => strings.language,
          },
        );
}

/// The steps of one activity, one for each class, with a star on those done.
class StepsScreen extends ConsumerWidget {
  const StepsScreen({super.key, required this.activity, required this.steps});

  final MontessoriActivity activity;
  final List<LearningLevel> steps;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final progress = ref.watch(progressProvider);
    final color = AppColors.group(activity.group);
    return MenuScreen(
      title: strings.montessori(activity),
      color: color,
      options: [
        for (final (i, step) in steps.indexed)
          MenuOption(
            key: ValueKey(activity.idFor(step)),
            label: strings.level(step),
            picture: strings.language == AppLanguage.nepali
                ? nepaliDigits(i + 1)
                : '${i + 1}',
            color: color,
            done: progress.isCompleted(activity.idFor(step)),
            builder: (_) => montessoriScreen(activity, step, strings),
          ),
      ],
    );
  }
}
