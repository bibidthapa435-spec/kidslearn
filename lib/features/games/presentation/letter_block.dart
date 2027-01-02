import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';

/// A shiny block with a letter on it. In a word, blocks join like the pieces
/// of a puzzle: each but the first has a [knob] that reaches into the one
/// before it. An empty place has no [letter], or a faint one to match.
class LetterBlock extends StatelessWidget {
  const LetterBlock({
    super.key,
    required this.letter,
    required this.color,
    this.empty = false,
    this.lit = false,
    this.knob = false,
  });

  final String? letter;
  final Color color;
  final bool empty;

  /// Glows, because this is where the letter goes, or it is being carried.
  final bool lit;
  final bool knob;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: _Block(color: color, empty: empty, lit: lit, knob: knob),
    child: LayoutBuilder(
      builder: (_, box) => Padding(
        padding: EdgeInsets.all(box.biggest.shortestSide * 0.1),
        child: SizedBox.expand(
          child: letter == null
              ? null
              : ExcludeSemantics(
                  child: FittedBox(
                    child: Text(
                      letter!,
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(
                        locale: const Locale('ne'),
                        fontSize: 100,
                        height: 1.2,
                        fontWeight: FontWeight.w900,
                        color: empty ? const Color(0xFFAFBFCC) : Colors.white,
                        shadows: [
                          if (!empty)
                            Shadow(
                              color: AppColors.edgeOf(color),
                              offset: const Offset(0, 6),
                              blurRadius: 3,
                            ),
                        ],
                      ),
                    ),
                  ),
                ),
        ),
      ),
    ),
  );
}

class _Block extends CustomPainter {
  const _Block({
    required this.color,
    required this.empty,
    required this.lit,
    required this.knob,
  });

  final Color color;
  final bool empty;
  final bool lit;
  final bool knob;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    final body = Offset.zero & size;
    var shape = Path()
      ..addRRect(RRect.fromRectAndRadius(body, Radius.circular(side * 0.16)));
    if (knob) {
      shape = Path.combine(
        PathOperation.union,
        shape,
        Path()..addOval(
          Rect.fromCircle(
            center: Offset(-side * 0.05, size.height / 2),
            radius: side * 0.13,
          ),
        ),
      );
    }
    if (lit) {
      canvas.drawPath(
        shape,
        Paint()
          ..color = AppColors.star
          ..style = PaintingStyle.stroke
          ..strokeWidth = side * 0.16
          ..maskFilter = MaskFilter.blur(BlurStyle.normal, side * 0.08),
      );
    }
    if (empty) {
      canvas.drawPath(shape, Paint()..color = const Color(0xFFE3EBF1));
    } else {
      canvas
        ..drawPath(
          shape.shift(Offset(0, side * 0.06)),
          Paint()..color = AppColors.edgeOf(color),
        )
        ..drawPath(
          shape,
          Paint()..shader = AppColors.glossy(color).createShader(body),
        )
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(
              side * 0.1,
              side * 0.07,
              size.width - side * 0.2,
              side * 0.16,
            ),
            Radius.circular(side * 0.08),
          ),
          Paint()..color = Colors.white.withValues(alpha: 0.28),
        );
    }
    canvas.drawPath(
      shape,
      Paint()
        ..color = lit
            ? AppColors.star
            : empty
            ? const Color(0xFFB4C4D2)
            : Colors.white
        ..style = PaintingStyle.stroke
        ..strokeJoin = StrokeJoin.round
        ..strokeWidth = max(2, side * 0.04),
    );
  }

  @override
  bool shouldRepaint(_Block old) =>
      old.color != color ||
      old.empty != empty ||
      old.lit != lit ||
      old.knob != knob;
}

/// A block that has just landed: it bounces, and little stars fly off.
class Landing extends StatelessWidget {
  const Landing({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 650),
      builder: (_, t, child) => CustomPaint(
        foregroundPainter: _Burst(t),
        child: Transform.scale(
          scale: 1 + 0.2 * sin(pi * t) * (1 - t),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

class _Burst extends CustomPainter {
  const _Burst(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    if (t >= 1) return;
    final side = size.shortestSide;
    for (var i = 0; i < 9; i++) {
      final at =
          size.center(Offset.zero) +
          Offset.fromDirection(
            i * 2 * pi / 9,
            side * (0.35 + 0.5 * Curves.easeOut.transform(t)),
          );
      final radius = side * (i.isEven ? 0.09 : 0.06) * (1 - t);
      canvas.drawPath(
        Path()..addPolygon([
          for (var p = 0; p < 10; p++)
            at +
                Offset.fromDirection(
                  p * pi / 5 - pi / 2,
                  p.isOdd ? radius * 0.5 : radius,
                ),
        ], true),
        Paint()..color = AppColors.star,
      );
    }
  }

  @override
  bool shouldRepaint(_Burst old) => old.t != t;
}

/// A hand that slides up from a letter towards the word, to show how.
class ShowingHand extends StatelessWidget {
  const ShowingHand({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return IgnorePointer(
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: 0, end: 1),
        duration: Duration(milliseconds: still ? 0 : 3600),
        builder: (_, t, child) {
          // Gone once it has shown how, so that it does not hide the letter.
          if (t >= 1 && !still) return const SizedBox();
          final slide = t >= 1 ? 0.0 : t * 3 % 1;
          return Transform.translate(
            offset: Offset(
              size * 0.35,
              size * (0.35 - 0.8 * Curves.easeInOut.transform(slide)),
            ),
            child: child,
          );
        },
        child: Image.asset(
          'assets/images/home/hand.webp',
          width: size,
          height: size,
          excludeFromSemantics: true,
        ),
      ),
    );
  }
}
