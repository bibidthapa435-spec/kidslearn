import 'package:material_ui/material_ui.dart';

/// Sky, clouds, the Himalaya and green hills. Pale, so that words and tiles in
/// front of it stay easy to read.
class Scenery extends CustomPainter {
  const Scenery();

  @override
  void paint(Canvas canvas, Size size) {
    final Size(width: w, height: h) = size;
    canvas
      ..save()
      ..clipRect(Offset.zero & size);
    canvas.drawRect(
      Offset.zero & size,
      Paint()
        ..shader = const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFB5E2FF), Color(0xFFE9F7FF), Color(0xFFFFF6DD)],
          stops: [0, 0.55, 1],
        ).createShader(Offset.zero & size),
    );

    final unit = size.shortestSide;
    for (final (x, y, s) in const [
      (0.16, 0.16, 0.16),
      (0.86, 0.30, 0.20),
      (0.30, 0.52, 0.13),
    ]) {
      _cloud(canvas, Offset(w * x, h * y), unit * s);
    }

    // Left foot, peak and right foot of each mountain.
    for (final (left, peak, right, top) in const [
      (-0.15, 0.17, 0.52, 0.66),
      (0.52, 0.86, 1.2, 0.62),
      (0.25, 0.52, 0.82, 0.71),
    ]) {
      _mountain(canvas, size, left, peak, right, top);
    }

    for (final (color, start, middle, end) in const [
      (Color(0xFFC5E8B0), 0.86, 0.79, 0.87),
      (Color(0xFFA9DB8D), 0.90, 0.95, 0.88),
      (Color(0xFF8FCE70), 0.97, 0.93, 0.97),
    ]) {
      canvas.drawPath(
        Path()
          ..moveTo(0, h * start)
          ..quadraticBezierTo(
            w * 0.35,
            h * (middle - 0.05),
            w * 0.6,
            h * middle,
          )
          ..quadraticBezierTo(w * 0.85, h * (middle + 0.03), w, h * end)
          ..lineTo(w, h)
          ..lineTo(0, h)
          ..close(),
        Paint()..color = color,
      );
    }
    for (final (x, y) in const [(0.08, 0.965), (0.2, 0.985), (0.9, 0.97)]) {
      _flower(canvas, Offset(w * x, h * y), unit * 0.018);
    }
    canvas.restore();
  }

  void _cloud(Canvas canvas, Offset at, double s) {
    final paint = Paint()..color = const Color(0xE6FFFFFF);
    canvas
      ..drawCircle(at, s * 0.34, paint)
      ..drawCircle(at + Offset(-s * 0.36, s * 0.1), s * 0.24, paint)
      ..drawCircle(at + Offset(s * 0.38, s * 0.08), s * 0.26, paint)
      ..drawRRect(
        RRect.fromLTRBR(
          at.dx - s * 0.6,
          at.dy + s * 0.05,
          at.dx + s * 0.64,
          at.dy + s * 0.34,
          Radius.circular(s * 0.15),
        ),
        paint,
      );
  }

  void _mountain(
    Canvas canvas,
    Size size,
    double left,
    double peak,
    double right,
    double top,
  ) {
    Offset at(double x, double y) => Offset(size.width * x, size.height * y);
    const foot = 0.92;
    final summit = at(peak, top);
    Offset down(double side, double part) =>
        Offset.lerp(summit, at(side, foot), part)!;
    canvas
      ..drawPath(
        Path()..addPolygon([at(left, foot), summit, at(right, foot)], true),
        Paint()..color = const Color(0xFFB4CFEC),
      )
      // The side away from the sun.
      ..drawPath(
        Path()..addPolygon([summit, at(right, foot), at(peak, foot)], true),
        Paint()..color = const Color(0xFFA3C1E3),
      )
      ..drawPath(
        Path()..addPolygon([
          summit,
          down(right, 0.36),
          down(peak + (right - peak) * 0.4, 0.28),
          down(peak, 0.4),
          down(peak + (left - peak) * 0.45, 0.27),
          down(left, 0.34),
        ], true),
        Paint()..color = Colors.white,
      );
  }

  void _flower(Canvas canvas, Offset at, double r) {
    for (var i = 0; i < 6; i++) {
      canvas.drawCircle(
        at + Offset.fromDirection(i * 1.0472, r),
        r * 0.6,
        Paint()..color = Colors.white,
      );
    }
    canvas.drawCircle(at, r * 0.6, Paint()..color = const Color(0xFFFFC21A));
  }

  @override
  bool shouldRepaint(Scenery old) => false;
}
