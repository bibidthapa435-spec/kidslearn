import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/friend.dart';

const lessonBlue = Color(0xFF1677F2);
const lessonInk = Color(0xFF12326E);

/// The girl on her hill, saying [words]. Her eyes close while she is [singing].
class LessonScene extends StatelessWidget {
  const LessonScene({super.key, required this.words, required this.singing});

  final String words;
  final bool singing;

  @override
  Widget build(BuildContext context) => CustomPaint(
    painter: const _Hills(),
    foregroundPainter: const _Hills(front: true),
    child: LayoutBuilder(
      builder: (_, box) {
        final girl = min(box.maxHeight * 0.95, box.maxWidth * 0.5);
        return Padding(
          padding: EdgeInsets.only(top: box.maxHeight * 0.04),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              SizedBox(
                width: girl,
                child: Friend(
                  picture:
                      'assets/images/${singing ? 'girl_sing' : 'girl_talk'}.webp',
                  move: singing ? FriendMove.hop : FriendMove.talk,
                  count: Object.hash(words, singing),
                  alignment: Alignment.bottomLeft,
                ),
              ),
              Expanded(
                child: Align(
                  alignment: const Alignment(0, -0.5),
                  child: Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: CustomPaint(
                      painter: const _Bubble(),
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(18, 12, 18, 24),
                        child: ConstrainedBox(
                          constraints: BoxConstraints(
                            maxHeight: box.maxHeight * 0.45,
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 190),
                              child: Text(
                                words,
                                key: const ValueKey('bubble'),
                                textAlign: TextAlign.center,
                                textScaler: TextScaler.noScaling,
                                style: TextStyle(
                                  fontSize: singing ? 27 : 23,
                                  height: 1.35,
                                  fontWeight: FontWeight.w800,
                                  color: lessonInk,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ),
        );
      },
    ),
  );
}

class _Bubble extends CustomPainter {
  const _Bubble();

  @override
  void paint(Canvas canvas, Size size) {
    final body = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(0, 0, size.width, size.height - 12),
          const Radius.circular(26),
        ),
      );
    final tail = Path()
      ..moveTo(26, size.height - 16)
      ..lineTo(14, size.height)
      ..lineTo(50, size.height - 16)
      ..close();
    final path = Path.combine(PathOperation.union, body, tail);
    canvas
      ..drawPath(path, Paint()..color = Colors.white)
      ..drawPath(
        path,
        Paint()
          ..color = lessonBlue
          ..style = PaintingStyle.stroke
          ..strokeJoin = StrokeJoin.round
          ..strokeWidth = 2,
      );
  }

  @override
  bool shouldRepaint(_Bubble old) => false;
}

/// Green hills. The [front] one is drawn over the girl, and hides her edge.
class _Hills extends CustomPainter {
  const _Hills({this.front = false});

  final bool front;

  @override
  void paint(Canvas canvas, Size size) {
    final Size(width: w, height: h) = size;
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    void oval(double x, double y, double rx, double ry, Color color) =>
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(w * x, h * y),
            width: w * rx * 2,
            height: h * ry * 2,
          ),
          Paint()..color = color,
        );
    if (front) {
      oval(0.3, 1.5, 1.1, 0.57, const Color(0xFF8FD14F));
    } else {
      oval(0.9, 0.3, 0.2, 0.2, const Color(0xFFCFEBFF));
      oval(0.03, 0.16, 0.12, 0.17, const Color(0xFF7CC65A));
      oval(1, 0.95, 0.9, 0.6, const Color(0xFFBCE67E));
      oval(0, 1, 0.9, 0.72, const Color(0xFFA5DB63));
      for (var i = 0; i < 5; i++) {
        canvas.drawCircle(
          Offset(w * 0.93, h * 0.76) + Offset.fromDirection(i * 2 * pi / 5, 7),
          5,
          Paint()..color = Colors.white,
        );
      }
      canvas.drawCircle(
        Offset(w * 0.93, h * 0.76),
        4,
        Paint()..color = const Color(0xFFF6A21A),
      );
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(_Hills old) => false;
}

/// Soft rays and stars, which grow out of the middle while the girl sings.
class SingingStars extends StatelessWidget {
  const SingingStars({super.key});

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(
      begin: MediaQuery.disableAnimationsOf(context) ? 1 : 0.3,
      end: 1,
    ),
    duration: const Duration(milliseconds: 700),
    curve: Curves.easeOutBack,
    builder: (_, t, _) =>
        CustomPaint(painter: _Stars(t), child: const SizedBox.expand()),
  );
}

class _Stars extends CustomPainter {
  const _Stars(this.t);

  final double t;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final reach = size.shortestSide / 2 * t;
    final circle = Rect.fromCircle(center: center, radius: reach);
    final glow = Paint()
      ..shader = const RadialGradient(
        colors: [Color(0xFFFFE9A8), Color(0x00FFF3CF)],
      ).createShader(circle);
    for (var i = 0; i < 12; i++) {
      canvas.drawArc(circle, i * pi / 6, pi / 12, true, glow);
    }
    for (final (x, y, r) in const [
      (-0.75, -0.6, 0.12),
      (0.45, -0.75, 0.1),
      (0.85, -0.15, 0.15),
      (-0.55, 0.45, 0.11),
      (0.7, 0.6, 0.13),
      (0.0, 0.85, 0.09),
    ]) {
      final at = center + Offset(x, y) * reach;
      canvas.drawPath(
        Path()..addPolygon([
          for (var i = 0; i < 10; i++)
            at +
                Offset.fromDirection(
                  -pi / 2 + i * pi / 5,
                  reach * r * (i.isOdd ? 0.5 : 1),
                ),
        ], true),
        Paint()
          ..color = const Color(0xFFFFCB2E)
          ..strokeJoin = StrokeJoin.round,
      );
    }
  }

  @override
  bool shouldRepaint(_Stars old) => old.t != t;
}
