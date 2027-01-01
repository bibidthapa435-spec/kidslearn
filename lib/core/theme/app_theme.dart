import 'package:material_ui/material_ui.dart';

import '../../features/activities/domain/montessori_activity.dart';
import '../../features/content/domain/learning_item.dart';
import '../widgets/motion.dart';

abstract final class AppColors {
  static const paper = Color(0xFFFFF8EC);
  static const ink = Color(0xFF3A2E39);
  static const primary = Color(0xFFC94A22);
  static const star = Color(0xFFF2A900);

  /// One colour per subject, used wherever that subject appears.
  static Color category(LearningCategory category) => switch (category) {
    LearningCategory.englishLetters => const Color(0xFFC94A22),
    LearningCategory.nepaliLetters => const Color(0xFFC2397A),
    LearningCategory.numbers => const Color(0xFF2468B4),
    LearningCategory.colors => const Color(0xFF8248C6),
    LearningCategory.shapes => const Color(0xFF127A6D),
    LearningCategory.animals => const Color(0xFFA65A15),
    LearningCategory.birds => const Color(0xFF217891),
    LearningCategory.fruits => const Color(0xFFC92F46),
    LearningCategory.vegetables => const Color(0xFF437C26),
    LearningCategory.words => const Color(0xFF4656B8),
  };

  static Color group(ActivityGroup group) => switch (group) {
    ActivityGroup.sorting => const Color(0xFF0B7285),
    ActivityGroup.matching => const Color(0xFFAD1457),
    ActivityGroup.patterns => const Color(0xFF5E35B1),
    ActivityGroup.puzzles => const Color(0xFF2E7D32),
    ActivityGroup.maths => const Color(0xFF1565C0),
  };
}

ThemeData buildAppTheme() {
  final base = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: AppColors.primary,
      primary: AppColors.primary,
      surface: AppColors.paper,
      onSurface: AppColors.ink,
    ),
    scaffoldBackgroundColor: AppColors.paper,
    pageTransitionsTheme: PageTransitionsTheme(
      builders: {
        for (final platform in TargetPlatform.values)
          platform: const FadePageTransitions(),
      },
    ),
  );
  return base.copyWith(
    textTheme: base.textTheme
        .apply(bodyColor: AppColors.ink, displayColor: AppColors.ink)
        .copyWith(
          headlineMedium: base.textTheme.headlineMedium?.copyWith(
            color: AppColors.ink,
            fontWeight: FontWeight.w800,
          ),
          titleLarge: base.textTheme.titleLarge?.copyWith(
            color: AppColors.ink,
            fontWeight: FontWeight.w700,
          ),
        ),
  );
}
