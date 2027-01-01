import '../../content/domain/learning_item.dart';
import '../../content/domain/learning_level.dart';

const traceCategories = [
  LearningCategory.englishLetters,
  LearningCategory.nepaliLetters,
  LearningCategory.numbers,
];

String traceProgressId(LearningItem item) => 'trace_${item.id}';

/// Younger children trace 1 to 10. Two and three digits wait until UKG.
LearningLevel traceLevelOf(LearningSet set) =>
    set.category == LearningCategory.numbers &&
        set.minLevel != LearningLevel.nursery
    ? LearningLevel.ukg
    : set.minLevel;
