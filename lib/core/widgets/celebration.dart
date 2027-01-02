import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';
import 'child_widgets.dart';

/// A few seconds of falling paper over [child]. It never blocks a touch, and is
/// left out when the phone asks for less motion.
class Confetti extends StatelessWidget {
  const Confetti({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      Positioned.fill(child: child),
      if (!MediaQuery.disableAnimationsOf(context))
        Positioned.fill(
          child: IgnorePointer(
            child: TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 3200),
              builder: (_, t, _) => CustomPaint(painter: _Paper(t)),
            ),
          ),
        ),
    ],
  );
}

class _Paper extends CustomPainter {
  const _Paper(this.t);

  final double t;

  static const _colors = [
    AppColors.star,
    Color(0xFFE5484D),
    Color(0xFF2E9E5B),
    Color(0xFF2F7DE1),
    Color(0xFFB04FC9),
  ];

  @override
  void paint(Canvas canvas, Size size) {
    if (t >= 1) return;
    // The same seed each frame keeps every piece on its own path.
    final random = Random(3);
    for (var i = 0; i < 60; i++) {
      final x = random.nextDouble();
      final delay = random.nextDouble() * 0.35;
      final spin = random.nextDouble() * 6 + 3;
      final side = 8 + random.nextDouble() * 8;
      final fall = ((t - delay) / 0.65).clamp(0.0, 1.0);
      if (fall == 0 || fall == 1) continue;
      canvas
        ..save()
        ..translate(
          x * size.width + sin(fall * spin) * 24,
          fall * (size.height + 40) - 20,
        )
        ..rotate(fall * spin);
      canvas
        ..drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: side,
              height: side * 0.6,
            ),
            const Radius.circular(2),
          ),
          Paint()..color = _colors[i % _colors.length],
        )
        ..restore();
    }
  }

  @override
  bool shouldRepaint(_Paper old) => old.t != t;
}

/// The child's friend, jumping for joy a few times.
class DancingFriend extends StatelessWidget {
  const DancingFriend(this.avatar, {super.key, required this.size, this.child});

  final String avatar;
  final double size;

  /// Dances instead of the [avatar].
  final Widget? child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: 1),
    duration: Duration(
      milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 3000,
    ),
    builder: (_, t, child) => Transform.translate(
      offset: Offset(0, -sin(t * pi * 5).abs() * size * 0.25),
      child: Transform.rotate(angle: sin(t * pi * 10) * 0.12, child: child),
    ),
    child: child ?? EmojiPicture(avatar, size: size),
  );
}
