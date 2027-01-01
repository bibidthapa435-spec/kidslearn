import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../activities/domain/montessori_activity.dart';
import '../../progress/domain/activity.dart';

/// Calm blues and squarer cards, so no one mistakes this for a play screen.
abstract final class ParentColors {
  static const background = Color(0xFFEDF3F6);
  static const ink = Color(0xFF1F2F38);
  static const primary = Color(0xFF2B6178);
  static const danger = Color(0xFFB3382C);
}

final ThemeData parentTheme = _buildTheme();

ThemeData _buildTheme() {
  final base = ThemeData(
    colorScheme: ColorScheme.fromSeed(
      seedColor: ParentColors.primary,
      primary: ParentColors.primary,
      surface: Colors.white,
      onSurface: ParentColors.ink,
      error: ParentColors.danger,
    ),
    scaffoldBackgroundColor: ParentColors.background,
  );
  return base.copyWith(
    appBarTheme: const AppBarTheme(
      backgroundColor: ParentColors.primary,
      foregroundColor: Colors.white,
    ),
  );
}

/// A parent screen: themed, scrolling, and not too wide to read on tablets.
class ParentPage extends StatelessWidget {
  const ParentPage({
    super.key,
    required this.title,
    required this.children,
    this.actions,
  });

  final String title;
  final List<Widget> children;
  final List<Widget>? actions;

  @override
  Widget build(BuildContext context) => Theme(
    data: parentTheme,
    child: Scaffold(
      appBar: AppBar(title: Text(title), actions: actions),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 720),
            child: ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: children.length,
              separatorBuilder: (_, _) => const SizedBox(height: 12),
              itemBuilder: (_, index) => children[index],
            ),
          ),
        ),
      ),
    ),
  );
}

/// A white panel with an optional heading.
class ParentCard extends StatelessWidget {
  const ParentCard({
    super.key,
    this.title,
    this.subtitle,
    this.trailing,
    required this.child,
  });

  final String? title;
  final String? subtitle;
  final Widget? trailing;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (title != null)
              Wrap(
                alignment: WrapAlignment.spaceBetween,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    title!,
                    style: text.titleMedium?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  ?trailing,
                ],
              ),
            if (subtitle != null) Text(subtitle!, style: text.bodySmall),
            if (title != null) const SizedBox(height: 12),
            child,
          ],
        ),
      ),
    );
  }
}

/// A picture, a name, a bar and a count such as "3 / 8".
class ProgressRow extends StatelessWidget {
  const ProgressRow({
    super.key,
    required this.picture,
    required this.label,
    required this.count,
    required this.fraction,
    required this.color,
    this.onTap,
  });

  final String picture;
  final String label;
  final String count;
  final double fraction;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) => InkWell(
    onTap: onTap,
    borderRadius: BorderRadius.circular(12),
    child: Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          ExcludeSemantics(
            child: SizedBox.square(
              dimension: 36,
              child: FittedBox(
                child: Text(
                  picture,
                  style: TextStyle(color: color, fontWeight: FontWeight.w700),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  children: [
                    Text(
                      label,
                      style: const TextStyle(fontWeight: FontWeight.w600),
                    ),
                    Text(count),
                  ],
                ),
                const SizedBox(height: 6),
                TweenAnimationBuilder<double>(
                  tween: Tween(begin: 0, end: fraction),
                  duration: Duration(
                    milliseconds: MediaQuery.disableAnimationsOf(context)
                        ? 0
                        : 500,
                  ),
                  curve: Curves.easeOut,
                  builder: (_, value, _) => LinearProgressIndicator(
                    value: value,
                    minHeight: 10,
                    color: color,
                    backgroundColor: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(5),
                  ),
                ),
              ],
            ),
          ),
          if (onTap != null) const Icon(Icons.chevron_right_rounded),
        ],
      ),
    ),
  );
}

String areaPicture(ActivityArea area) => switch (area) {
  ActivityArea.alphabet => 'कA',
  ActivityArea.numbers => '🔢',
  ActivityArea.phonics => '👂',
  ActivityArea.shapesColors => '🎨',
  ActivityArea.animalsBirds => '🐘',
  ActivityArea.fruitsVegetables => '🍎',
  ActivityArea.world => '🌍',
  ActivityArea.tracing => '🖍️',
  ActivityArea.games => '🧩',
  ActivityArea.sorting => '🧺',
  ActivityArea.matching => '🧦',
  ActivityArea.patterns => '🔴🔵',
  ActivityArea.puzzles => '🖼️',
  ActivityArea.maths => '🧮',
};

Color areaColor(ActivityArea area) => switch (area) {
  ActivityArea.alphabet => const Color(0xFFC94A22),
  ActivityArea.numbers => const Color(0xFF2468B4),
  ActivityArea.phonics => const Color(0xFF4656B8),
  ActivityArea.shapesColors => const Color(0xFF8248C6),
  ActivityArea.animalsBirds => const Color(0xFFA65A15),
  ActivityArea.fruitsVegetables => const Color(0xFF437C26),
  ActivityArea.world => const Color(0xFF0E7490),
  ActivityArea.tracing => const Color(0xFF217891),
  ActivityArea.games => const Color(0xFFC92F46),
  ActivityArea.sorting => AppColors.group(ActivityGroup.sorting),
  ActivityArea.matching => AppColors.group(ActivityGroup.matching),
  ActivityArea.patterns => AppColors.group(ActivityGroup.patterns),
  ActivityArea.puzzles => AppColors.group(ActivityGroup.puzzles),
  ActivityArea.maths => AppColors.group(ActivityGroup.maths),
};
