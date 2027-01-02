import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../core/services/sound_effect.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/child_widgets.dart';
import 'home_sections.dart';

/// Shares [count] tiles between rows of at most [most], the fuller rows first,
/// so that no tile is ever left alone in the last one.
List<int> tileRows(int count, int most) {
  if (count == 0) return const [];
  final rows = (count / most).ceil();
  return [
    for (var i = 0; i < rows; i++) count ~/ rows + (i < count % rows ? 1 : 0),
  ];
}

/// Rows of tiles that always fill the width.
class TileRows extends StatelessWidget {
  const TileRows({super.key, required this.most, required this.tiles});

  final int most;
  final List<Widget> tiles;

  @override
  Widget build(BuildContext context) {
    var next = 0;
    return LayoutBuilder(
      builder: (_, box) {
        next = 0;
        return Column(
          children: [
            for (final count in tileRows(tiles.length, most))
              Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: SizedBox(
                  height: min(
                    168,
                    max(104, box.maxWidth / count * (count > 3 ? 1.2 : 0.9)),
                  ),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      for (var i = 0; i < count; i++) ...[
                        if (i > 0) const SizedBox(width: 10),
                        Expanded(child: tiles[next++]),
                      ],
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

/// One subject or game, with its picture above its name.
class HomeTile extends StatelessWidget {
  const HomeTile({
    super.key,
    required this.section,
    required this.label,
    required this.onTap,
  });

  final HomeSection section;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TapCard(
    color: section.tileColor,
    gradient: AppColors.glossy(section.tileColor),
    sound: SoundEffect.navigate,
    padding: const EdgeInsets.fromLTRB(6, 8, 6, 4),
    onTap: onTap,
    child: Column(
      children: [
        Expanded(child: SizedBox.expand(child: _picture())),
        const SizedBox(height: 4),
        SizedBox(
          height: 38,
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 124),
              child: Text(
                label,
                textAlign: TextAlign.center,
                textScaler: TextScaler.noScaling,
                style: const TextStyle(
                  fontSize: 17,
                  height: 1.15,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  shadows: [Shadow(color: Color(0x66000000), blurRadius: 3)],
                ),
              ),
            ),
          ),
        ),
      ],
    ),
  );

  Widget _picture() => switch (section) {
    HomeSection.nepaliLetters => const EmojiPicture('क', color: Colors.white),
    HomeSection.numbers => const HomeDigits(),
    _ =>
      section.art == null
          ? EmojiPicture(section.picture)
          : HomeArt(section.art!),
  };
}

/// A picture from `assets/images/home/`.
class HomeArt extends StatelessWidget {
  const HomeArt(this.name, {super.key, this.size});

  final String name;
  final double? size;

  @override
  Widget build(BuildContext context) => Image.asset(
    'assets/images/home/$name.webp',
    width: size,
    height: size,
    fit: BoxFit.contain,
    excludeFromSemantics: true,
  );
}

/// Three cheerful numbers, for the picture of Numbers.
class HomeDigits extends StatelessWidget {
  const HomeDigits({super.key});

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: FittedBox(
      child: Row(
        children: [
          for (final (digit, color, drop) in const [
            ('1', Color(0xFFFFC928), 0.0),
            ('2', Color(0xFFFFE04A), 4.0),
            ('3', Color(0xFFB7EA3C), 16.0),
          ])
            Padding(
              padding: EdgeInsets.only(top: drop),
              child: Text(
                digit,
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  fontSize: 64,
                  height: 1.2,
                  fontWeight: FontWeight.w900,
                  color: color,
                  shadows: const [
                    Shadow(color: Color(0x660B2A6B), offset: Offset(0, 3)),
                  ],
                ),
              ),
            ),
        ],
      ),
    ),
  );
}
