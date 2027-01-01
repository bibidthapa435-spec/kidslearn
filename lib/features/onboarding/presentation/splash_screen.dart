import 'dart:ui';

import 'package:material_ui/material_ui.dart';

/// Shown while storage opens, before the saved language is known.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  /// Long enough to enjoy the picture and see the bar fill.
  static const time = Duration(milliseconds: 2600);

  static const _picture = AssetImage('assets/images/splash.webp');
  static const _size = Size(852, 1846);

  /// Where the picture has its loading bar.
  static const _bar = Rect.fromLTRB(120, 1608, 740, 1657);

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: const Color(0xFF2AA0FC),
    body: LayoutBuilder(
      builder: (context, box) {
        final shape = box.maxWidth / box.maxHeight;
        // Tall phones are filled. On others the whole picture is shown, over a
        // blurred copy of itself.
        final fills = shape > 0.42 && shape < 0.5;
        return Stack(
          fit: StackFit.expand,
          children: [
            if (!fills)
              ImageFiltered(
                imageFilter: ImageFilter.blur(sigmaX: 30, sigmaY: 30),
                child: const Image(
                  image: _picture,
                  fit: BoxFit.cover,
                  excludeFromSemantics: true,
                ),
              ),
            ClipRect(
              child: FittedBox(
                fit: fills ? BoxFit.cover : BoxFit.contain,
                clipBehavior: Clip.hardEdge,
                child: SizedBox.fromSize(
                  size: _size,
                  child: const _LivePicture(),
                ),
              ),
            ),
          ],
        );
      },
    ),
  );
}

/// The picture, with a bar that really moves over its painted one.
class _LivePicture extends StatelessWidget {
  const _LivePicture();

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: SplashScreen.time - const Duration(milliseconds: 200),
    curve: Curves.easeInOut,
    builder: (_, filled, _) => Image(
      image: SplashScreen._picture,
      fit: BoxFit.fill,
      semanticLabel: 'Sano Sathi',
      frameBuilder: (_, picture, frame, _) => Stack(
        fit: StackFit.expand,
        children: [
          picture,
          if (frame != null)
            Positioned.fromRect(
              rect: SplashScreen._bar,
              child: _Bar(filled: filled),
            ),
        ],
      ),
    ),
  );
}

class _Bar extends StatelessWidget {
  const _Bar({required this.filled});

  final double filled;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: BoxDecoration(
      color: const Color(0xFFCADDE9),
      borderRadius: BorderRadius.circular(25),
      border: Border.all(color: const Color(0xFFB1BED3), width: 3),
    ),
    child: Align(
      alignment: Alignment.centerLeft,
      child: FractionallySizedBox(
        widthFactor: 0.08 + 0.92 * filled,
        heightFactor: 1,
        child: const DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.all(Radius.circular(25)),
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xFFFFD84A), Color(0xFFFFB800), Color(0xFFF79A00)],
            ),
          ),
        ),
      ),
    ),
  );
}
