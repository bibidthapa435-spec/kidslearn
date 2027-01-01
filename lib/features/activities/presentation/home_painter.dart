import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../domain/face.dart';

/// Simple drawings of animal homes. Few phones have emoji for these.
class HomePainter extends CustomPainter {
  const HomePainter(this.kind);

  final HomeKind kind;

  static Paint _fill(int argb) => Paint()..color = Color(argb);

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide;
    canvas
      ..save()
      ..translate((size.width - side) / 2, (size.height - side) / 2)
      // Everything below is drawn on a 100 by 100 sheet.
      ..scale(side / 100);
    switch (kind) {
      case HomeKind.nest:
        _nest(canvas);
      case HomeKind.kennel:
        _house(canvas, wall: 0xFFE0A458, roof: 0xFFC0392B, arch: true);
      case HomeKind.cowshed:
        _cowshed(canvas);
      case HomeKind.hive:
        _hive(canvas);
      case HomeKind.den:
        _den(canvas);
      case HomeKind.pond:
        _pond(canvas);
      case HomeKind.web:
        break; // Shown as an emoji.
    }
    canvas.restore();
  }

  void _nest(Canvas canvas) {
    for (final x in const [36.0, 50.0, 64.0]) {
      canvas.drawOval(
        Rect.fromCenter(center: Offset(x, 46), width: 18, height: 26),
        _fill(0xFFBFE3EE),
      );
    }
    canvas.drawPath(
      Path()
        ..moveTo(10, 48)
        ..quadraticBezierTo(50, 66, 90, 48)
        ..quadraticBezierTo(84, 88, 50, 88)
        ..quadraticBezierTo(16, 88, 10, 48),
      _fill(0xFF8D5A2B),
    );
    final twig = Paint()
      ..color = const Color(0xFF5E3A18)
      ..strokeWidth = 2.5
      ..strokeCap = StrokeCap.round;
    for (var i = 0; i < 7; i++) {
      final x = 20.0 + i * 9;
      canvas.drawLine(
        Offset(x, 64 + (i.isEven ? 0 : 6)),
        Offset(x + 12, 70 + (i.isEven ? 6 : -2)),
        twig,
      );
    }
  }

  void _house(
    Canvas canvas, {
    required int wall,
    required int roof,
    required bool arch,
  }) {
    canvas
      ..drawRect(const Rect.fromLTRB(20, 42, 80, 90), _fill(wall))
      ..drawPath(
        Path()..addPolygon(const [
          Offset(10, 46),
          Offset(50, 10),
          Offset(90, 46),
        ], true),
        _fill(roof),
      );
    if (arch) {
      canvas.drawRRect(
        RRect.fromRectAndCorners(
          const Rect.fromLTRB(35, 54, 65, 90),
          topLeft: const Radius.circular(15),
          topRight: const Radius.circular(15),
        ),
        _fill(0xFF3A2414),
      );
    }
  }

  /// Wide and open, with a thatched roof, posts and hay.
  void _cowshed(Canvas canvas) {
    canvas.drawRect(const Rect.fromLTRB(14, 44, 86, 88), _fill(0xFF6B4A2B));
    for (final x in const [14.0, 46.0, 78.0]) {
      canvas.drawRect(Rect.fromLTWH(x, 42, 8, 46), _fill(0xFFB98A54));
    }
    canvas
      ..drawPath(
        Path()..addPolygon(const [
          Offset(4, 46),
          Offset(22, 16),
          Offset(78, 16),
          Offset(96, 46),
        ], true),
        _fill(0xFFE0B84C),
      )
      ..drawOval(const Rect.fromLTRB(22, 72, 48, 92), _fill(0xFFF0D264))
      ..drawOval(const Rect.fromLTRB(54, 72, 80, 92), _fill(0xFFF0D264));
  }

  void _hive(Canvas canvas) {
    for (final (i, width) in const [34.0, 56.0, 68.0, 64.0, 48.0].indexed) {
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(50, 20 + i * 15),
            width: width,
            height: 17,
          ),
          const Radius.circular(9),
        ),
        _fill(i.isEven ? 0xFFF2B134 : 0xFFE09A1A),
      );
    }
    canvas.drawCircle(const Offset(50, 64), 8, _fill(0xFF4A2F0B));
  }

  void _den(Canvas canvas) {
    canvas
      ..drawPath(
        Path()
          ..moveTo(4, 90)
          ..lineTo(14, 48)
          ..lineTo(34, 22)
          ..lineTo(56, 14)
          ..lineTo(80, 32)
          ..lineTo(96, 90)
          ..close(),
        _fill(0xFF8C8F94),
      )
      ..drawPath(
        Path()
          ..moveTo(28, 90)
          ..quadraticBezierTo(28, 48, 50, 48)
          ..quadraticBezierTo(74, 48, 74, 90)
          ..close(),
        _fill(0xFF25272B),
      );
  }

  void _pond(Canvas canvas) {
    canvas
      ..drawOval(const Rect.fromLTRB(4, 34, 96, 88), _fill(0xFF7CB65A))
      ..drawOval(const Rect.fromLTRB(11, 39, 89, 83), _fill(0xFF3C9BE0));
    final wave = Paint()
      ..color = const Color(0xFFCBE8FA)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 3
      ..strokeCap = StrokeCap.round;
    for (final centre in const [Offset(36, 56), Offset(62, 68)]) {
      canvas.drawArc(
        Rect.fromCenter(center: centre, width: 22, height: 8),
        0.2,
        pi - 0.4,
        false,
        wave,
      );
    }
  }

  @override
  bool shouldRepaint(HomePainter old) => old.kind != kind;
}
