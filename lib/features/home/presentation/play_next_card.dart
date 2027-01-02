import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/strings.dart';
import '../../../core/l10n/strings_provider.dart';
import '../../../core/services/clock.dart';
import '../../../core/services/sound_effect.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/child_widgets.dart';
import '../../../core/widgets/menu_widgets.dart';
import '../../activities/presentation/montessori_options.dart';
import '../../content/domain/learning_level.dart';
import '../../games/presentation/game_options.dart';
import '../../learning/presentation/card_set_screen.dart';
import '../../parent/presentation/parent_strings.dart';
import '../../progress/domain/activity.dart';
import '../../progress/domain/next_activity.dart';
import '../../progress/presentation/progress_notifier.dart';
import '../../progress/presentation/progress_report_provider.dart';
import '../../quiz/presentation/phonics_options.dart';
import '../../settings/presentation/settings_notifier.dart';
import 'home_tiles.dart';
import '../../tracing/presentation/drawing_options.dart';
import '../../tracing/presentation/trace_screen.dart';

/// Opens [activity] directly, without its menus.
Widget activityScreen(
  BuildContext context,
  Activity activity,
  LearningLevel level,
  Strings strings,
) {
  switch (activity) {
    case CardsActivity(:final set):
      return CardSetScreen(set: set);
    case TraceActivity(:final item, :final category):
      final items = traceItems(category, level);
      return TraceScreen(
        items: items,
        startAt: items.indexOf(item),
        color: AppColors.category(category),
      );
    case MontessoriStep(:final activity, :final minLevel):
      return montessoriScreen(activity, minLevel, strings);
    case ListenActivity(:final id) || GameActivity(:final id):
      return [
        ...phonicsOptions(level, strings),
        ...gameOptions(level, strings),
      ].firstWhere((option) => option.key == ValueKey(id)).builder(context);
  }
}

/// One big button for a child who just wants to play, with a star for each
/// activity finished today, out of the goal a parent chose.
class PlayNextCard extends ConsumerWidget {
  const PlayNextCard({super.key, required this.level});

  final LearningLevel level;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final progress = ref.watch(progressProvider);
    final goal = ref.watch(settingsProvider.select((s) => s.dailyGoal));
    final done = progress.doneOn(ref.watch(clockProvider)());
    final next = nextActivity(ref.watch(activitiesProvider), progress, level);
    final name = ref.watch(parentStringsProvider).area(next.area);
    final text = Theme.of(context).textTheme;
    return Semantics(
      label:
          '${strings.playNext} $name. '
          '${strings.todaysStars}: $done / $goal',
      excludeSemantics: true,
      button: true,
      onTap: () => _open(context, next, strings),
      child: SizedBox(
        height: 124,
        child: TapCard(
          key: const ValueKey('playNext'),
          sound: SoundEffect.play,
          color: const Color(0xFFFFDF80),
          gradient: const LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [Color(0xFFFFF3C4), Color(0xFFFFDF80)],
          ),
          onTap: () => _open(context, next, strings),
          child: Row(
            children: [
              SizedBox.square(dimension: 88, child: _picture(next.area)),
              const SizedBox(width: 12),
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(strings.playNext, style: text.titleLarge),
                      Text(name, style: text.titleMedium),
                      const SizedBox(height: 4),
                      Row(
                        children: [
                          for (var i = 0; i < goal; i++)
                            Icon(
                              i < min(done, goal)
                                  ? Icons.star_rounded
                                  : Icons.star_outline_rounded,
                              size: 28,
                              color: i < done
                                  ? const Color(0xFFD98A00)
                                  : const Color(0xFF8A7440),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const Icon(
                Icons.play_circle_fill_rounded,
                size: 64,
                color: Color(0xFFFF6A0A),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _picture(ActivityArea area) => switch (area) {
    ActivityArea.alphabet => const HomeArt('book'),
    ActivityArea.numbers => const HomeDigits(),
    ActivityArea.phonics => const HomeArt('megaphone'),
    ActivityArea.shapesColors => const HomeArt('palette'),
    ActivityArea.animalsBirds => const HomeArt('elephant'),
    ActivityArea.fruitsVegetables => const HomeArt('apple'),
    ActivityArea.world => const HomeArt('globe'),
    ActivityArea.tracing => const HomeArt('pencil'),
    ActivityArea.games => const HomeArt('games'),
    ActivityArea.sorting => const HomeArt('sorting'),
    ActivityArea.matching => const HomeArt('matching'),
    ActivityArea.patterns => const HomeArt('patterns'),
    ActivityArea.puzzles => const HomeArt('puzzles'),
    ActivityArea.maths => const HomeArt('board'),
  };

  void _open(BuildContext context, Activity next, Strings strings) =>
      openScreen(context, (c) => activityScreen(c, next, level, strings));
}
