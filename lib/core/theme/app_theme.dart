import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../features/activities/domain/montessori_activity.dart';
import '../../features/content/domain/learning_item.dart';
import '../widgets/motion.dart';

abstract final class AppColors {
  static const paper = Color(0xFFFFF8EC);
  static const ink = Color(0xFF3A2E39);
  static const primary = Color(0xFFC94A22);
  static const navy = Color(0xFF17217F);
  static const blue = Color(0xFF1677F2);
  static const star = Color(0xFFF2A900);

  /// Cheerful colours taken in turn, so that neighbours never match.
  static const _candy = [
    Color(0xFFE5404A),
    Color(0xFFD96A00),
    Color(0xFF2B9655),
    Color(0xFF2F7DE1),
    Color(0xFF9B4FD0),
    Color(0xFFD6337C),
  ];
  static Color candy(int index) => _candy[index % _candy.length];

  /// The lower edge that makes cards look like chunky blocks.
  static Color edgeOf(Color color) => color.computeLuminance() > 0.6
      ? Color.lerp(color, const Color(0xFF4F8DB8), 0.45)!
      : Color.lerp(color, Colors.black, 0.3)!;

  /// A dark rim and soft shadow that turn plain letters into sticker letters.
  static List<Shadow> stickerRim(Color color) => [
    for (var i = 0; i < 12; i++)
      Shadow(color: edgeOf(color), offset: Offset.fromDirection(i * pi / 6, 4)),
    const Shadow(color: Color(0x33000000), offset: Offset(0, 9), blurRadius: 4),
  ];

  /// A colour lit gently from the top, dark enough at the foot for white text.
  static LinearGradient glossy(Color color) => LinearGradient(
    begin: Alignment.topCenter,
    end: Alignment.bottomCenter,
    colors: [Color.lerp(color, Colors.white, 0.22)!, color],
  );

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
    LearningCategory.vehicles => const Color(0xFF0E7490),
    LearningCategory.body => const Color(0xFFB5478A),
    LearningCategory.nature => const Color(0xFF3B7A2A),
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
    // The page transition paints the [Scenery] behind each screen.
    scaffoldBackgroundColor: Colors.transparent,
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
