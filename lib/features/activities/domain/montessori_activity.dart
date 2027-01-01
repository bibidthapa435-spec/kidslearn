import '../../content/domain/learning_level.dart';

enum ActivityGroup { sorting, matching, patterns, puzzles, maths }

/// The Montessori activities. Each class adds a harder step of an activity.
enum MontessoriActivity {
  sortColor('sort_color', ActivityGroup.sorting, to: LearningLevel.lkg),
  sortShape('sort_shape', ActivityGroup.sorting, to: LearningLevel.lkg),
  sortSize('sort_size', ActivityGroup.sorting, to: LearningLevel.lkg),
  sortKind('sort_kind', ActivityGroup.sorting, to: LearningLevel.lkg),
  matchSame('match_same', ActivityGroup.matching),
  matchShadow('match_shadow', ActivityGroup.matching),
  matchHome('match_home', ActivityGroup.matching, from: LearningLevel.lkg),
  matchEnglish(
    'match_english',
    ActivityGroup.matching,
    from: LearningLevel.lkg,
  ),
  matchNepali('match_nepali', ActivityGroup.matching, from: LearningLevel.lkg),
  matchQuantity('match_quantity', ActivityGroup.matching),
  patternColor(
    'pattern_color',
    ActivityGroup.patterns,
    from: LearningLevel.lkg,
  ),
  patternShape(
    'pattern_shape',
    ActivityGroup.patterns,
    from: LearningLevel.lkg,
  ),
  patternObject(
    'pattern_object',
    ActivityGroup.patterns,
    from: LearningLevel.lkg,
  ),
  puzzlePicture('puzzle_picture', ActivityGroup.puzzles),
  puzzleShape('puzzle_shape', ActivityGroup.puzzles),
  puzzleAnimal('puzzle_animal', ActivityGroup.puzzles),
  mathsCount('maths_count', ActivityGroup.maths),
  mathsNumber('maths_number', ActivityGroup.maths),
  mathsAdd('maths_add', ActivityGroup.maths, from: LearningLevel.lkg),
  mathsCompare('maths_compare', ActivityGroup.maths, from: LearningLevel.lkg),
  mathsSubtract('maths_subtract', ActivityGroup.maths, from: LearningLevel.ukg);

  const MontessoriActivity(
    this.code,
    this.group, {
    this.from = LearningLevel.nursery,
    this.to = LearningLevel.ukg,
  });

  /// Part of the id saved with a child's progress. Never change one.
  final String code;
  final ActivityGroup group;
  final LearningLevel from;
  final LearningLevel to;

  List<LearningLevel> get steps => [
    for (final level in LearningLevel.values)
      if (level.includes(from) && to.includes(level)) level,
  ];

  /// A child can also play the easier steps of the classes below.
  List<LearningLevel> stepsFor(LearningLevel level) => [
    for (final step in steps)
      if (level.includes(step)) step,
  ];

  String idFor(LearningLevel step) => '${code}_${step.name}';
}
