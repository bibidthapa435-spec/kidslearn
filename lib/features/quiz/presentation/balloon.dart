import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/child_widgets.dart';

/// A balloon that floats in, sways to rest, and bursts when it is right. It
/// comes to rest so that small hands can catch it.
class Balloon extends StatelessWidget {
  const Balloon({
    super.key,
    required this.label,
    required this.index,
    required this.popped,
    required this.onTap,
  });

  final String label;

  /// Gives its colour and its moment to rise.
  final int index;
  final bool popped;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    final color = AppColors.candy(index);
    final balloon = Center(
      child: AspectRatio(
        aspectRatio: 0.72,
        child: CustomPaint(
          painter: _BalloonPainter(color),
          child: Align(
            alignment: const Alignment(0, -0.5),
            child: FractionallySizedBox(
              widthFactor: 0.56,
              heightFactor: 0.5,
              child: EmojiPicture(label, color: Colors.white, sticker: true),
            ),
          ),
        ),
      ),
    );
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: LayoutBuilder(
        builder: (_, box) => TweenAnimationBuilder<double>(
          tween: Tween(begin: still ? 1 : 0, end: 1),
          duration: Duration(milliseconds: still ? 0 : 4200 + 250 * index),
          builder: (_, t, child) {
            final rise = Curves.easeOutCubic.transform(min(1, t * 3));
            final sway = sin(t * pi * 6 + index) * (1 - t) * 10;
            return Transform.translate(
              offset: Offset(sway, (1 - rise) * box.maxHeight * 1.6),
              child: child,
            );
          },
          child: TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: popped ? 1 : 0),
            duration: Duration(milliseconds: still || !popped ? 0 : 420),
            builder: (_, burst, child) => burst == 0
                ? child!
                : CustomPaint(
                    painter: _BurstPainter(burst, color),
                    child: Opacity(
                      opacity: max(0, 1 - burst * 3),
                      child: Transform.scale(
                        scale: 1 + burst * 0.5,
                        child: child,
                      ),
                    ),
                  ),
            child: balloon,
          ),
        ),
      ),
    );
  }
}

class _BalloonPainter extends CustomPainter {
  const _BalloonPainter(this.color);

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final Size(width: w, height: h) = size;
    final body = Rect.fromLTWH(0, 0, w, h * 0.78);
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.5, h * 0.82)
        ..quadraticBezierTo(w * 0.38, h * 0.9, w * 0.5, h * 0.94)
        ..quadraticBezierTo(w * 0.6, h * 0.97, w * 0.5, h),
      Paint()
        ..color = AppColors.ink.withValues(alpha: 0.5)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    canvas.drawPath(
      Path()
        ..moveTo(w * 0.5, h * 0.76)
        ..lineTo(w * 0.43, h * 0.83)
        ..lineTo(w * 0.57, h * 0.83)
        ..close(),
      Paint()..color = AppColors.edgeOf(color),
    );
    canvas.drawOval(
      body,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.35, -0.45),
          colors: [
            Color.lerp(color, Colors.white, 0.45)!,
            color,
            AppColors.edgeOf(color),
          ],
          stops: const [0, 0.6, 1],
        ).createShader(body),
    );
    canvas.drawOval(
      Rect.fromLTWH(w * 0.17, h * 0.09, w * 0.16, h * 0.13),
      Paint()..color = Colors.white.withValues(alpha: 0.65),
    );
  }

  @override
  bool shouldRepaint(_BalloonPainter old) => old.color != color;
}

class _BurstPainter extends CustomPainter {
  const _BurstPainter(this.t, this.color);

  final double t;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final reach = size.shortestSide * (0.25 + 0.4 * t);
    for (var i = 0; i < 14; i++) {
      canvas.drawCircle(
        size.center(Offset.zero) + Offset.fromDirection(i * pi / 7, reach),
        9 * (1 - t) + 1,
        Paint()
          ..color = (i.isEven ? color : AppColors.star).withValues(
            alpha: 1 - t,
          ),
      );
    }
  }

  @override
  bool shouldRepaint(_BurstPainter old) => old.t != t;
}
