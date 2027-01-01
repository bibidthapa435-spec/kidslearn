import '../../activities/domain/montessori_activity.dart';
import '../../content/domain/learning_item.dart';
import '../../content/domain/learning_level.dart';
import '../../tracing/domain/trace_items.dart';

/// Ids saved with a child's progress. Changing one would lose its history.
abstract final class ActivityIds {
  static const listenEnglish = 'phonics_english';
  static const listenNepali = 'phonics_nepali';
  static const findIt = 'game_find';
  static const memoryMatch = 'game_memory';
  static const balloons = 'game_balloons';
  static const spellEnglish = 'game_spell_english';
  static const spellNepali = 'game_spell_nepali';
  static const music = 'game_music';
}

/// The subjects that progress is reported under.
enum ActivityArea {
  alphabet,
  numbers,
  phonics,
  shapesColors,
  animalsBirds,
  fruitsVegetables,
  world,
  tracing,
  games,
  sorting,
  matching,
  patterns,
  puzzles,
  maths;

  static ActivityArea ofGroup(ActivityGroup group) => switch (group) {
    ActivityGroup.sorting => sorting,
    ActivityGroup.matching => matching,
    ActivityGroup.patterns => patterns,
    ActivityGroup.puzzles => puzzles,
    ActivityGroup.maths => maths,
  };

  static ActivityArea of(LearningCategory category) => switch (category) {
    LearningCategory.englishLetters ||
    LearningCategory.nepaliLetters => alphabet,
    LearningCategory.numbers => numbers,
    LearningCategory.colors || LearningCategory.shapes => shapesColors,
    LearningCategory.animals || LearningCategory.birds => animalsBirds,
    LearningCategory.fruits || LearningCategory.vegetables => fruitsVegetables,
    LearningCategory.words => phonics,
    LearningCategory.vehicles ||
    LearningCategory.body ||
    LearningCategory.nature => world,
  };
}

/// Something a child can finish and earn a star for.
sealed class Activity {
  const Activity(this.id, this.area, this.minLevel);

  final String id;
  final ActivityArea area;

  /// The class that first offers it.
  final LearningLevel minLevel;
}

class CardsActivity extends Activity {
  CardsActivity(this.set)
    : super(set.id, ActivityArea.of(set.category), set.minLevel);
  final LearningSet set;
}

class TraceActivity extends Activity {
  TraceActivity(this.item, this.category, LearningLevel level)
    : super(traceProgressId(item), ActivityArea.tracing, level);
  final LearningItem item;
  final LearningCategory category;
}

class ListenActivity extends Activity {
  const ListenActivity(String id, this.category)
    : super(id, ActivityArea.phonics, LearningLevel.nursery);
  final LearningCategory category;
}

class GameActivity extends Activity {
  const GameActivity(String id, [LearningLevel level = LearningLevel.nursery])
    : super(id, ActivityArea.games, level);
}

/// One class's step of a Montessori activity.
class MontessoriStep extends Activity {
  MontessoriStep(this.activity, LearningLevel step)
    : super(activity.idFor(step), ActivityArea.ofGroup(activity.group), step);
  final MontessoriActivity activity;
}

/// Everything that can be finished, built from the same [sets] children see.
List<Activity> buildActivities(List<LearningSet> sets) => [
  for (final set in sets) CardsActivity(set),
  const ListenActivity(
    ActivityIds.listenEnglish,
    LearningCategory.englishLetters,
  ),
  const ListenActivity(
    ActivityIds.listenNepali,
    LearningCategory.nepaliLetters,
  ),
  for (final set in sets)
    if (traceCategories.contains(set.category))
      for (final item in set.items)
        TraceActivity(item, set.category, traceLevelOf(set)),
  const GameActivity(ActivityIds.findIt),
  const GameActivity(ActivityIds.memoryMatch),
  const GameActivity(ActivityIds.balloons),
  const GameActivity(ActivityIds.music),
  const GameActivity(ActivityIds.spellEnglish, LearningLevel.lkg),
  const GameActivity(ActivityIds.spellNepali, LearningLevel.lkg),
  for (final activity in MontessoriActivity.values)
    for (final step in activity.steps) MontessoriStep(activity, step),
];
