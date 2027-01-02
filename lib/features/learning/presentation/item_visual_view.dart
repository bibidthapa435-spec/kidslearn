import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/child_widgets.dart';
import '../../content/data/number_names.dart';
import '../../content/domain/learning_item.dart';
import '../../settings/domain/app_settings.dart';

/// Draws any [ItemVisual], scaled to the space it is given.
class ItemVisualView extends StatelessWidget {
  const ItemVisualView({
    super.key,
    required this.visual,
    required this.color,
    required this.language,
  });

  final ItemVisual visual;
  final Color color;
  final AppLanguage language;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: switch (visual) {
      EmojiVisual(:final emoji) => EmojiPicture(emoji),
      ColorVisual(:final argb) => CustomPaint(
        painter: ShapePainter(ShapeKind.circle, Color(argb), outlined: true),
        child: const SizedBox.expand(),
      ),
      ShapeVisual(:final shape) => CustomPaint(
        painter: ShapePainter(shape, color),
        child: const SizedBox.expand(),
      ),
      LetterVisual(:final letter, :final example) => _SideBySide(
        main: _Symbol(letter, color),
        extra: example == null
            ? null
            : ItemVisualView(visual: example, color: color, language: language),
      ),
      NumberVisual(:final value) => _SideBySide(
        main: _Symbol(
          language == AppLanguage.nepali ? nepaliDigits(value) : '$value',
          color,
        ),
        // Above ten, counting single objects stops helping.
        extra: value <= 10 ? ObjectCounters(value) : null,
      ),
    },
  );
}

class _SideBySide extends StatelessWidget {
  const _SideBySide({required this.main, this.extra});

  final Widget main;
  final Widget? extra;

  @override
  Widget build(BuildContext context) {
    final extra = this.extra;
    if (extra == null) return main;
    return LayoutBuilder(
      builder: (context, box) => Flex(
        direction: box.maxWidth > box.maxHeight
            ? Axis.horizontal
            : Axis.vertical,
        children: [
          Expanded(child: SizedBox.expand(child: main)),
          const SizedBox.square(dimension: 12),
          Expanded(child: SizedBox.expand(child: extra)),
        ],
      ),
    );
  }
}

class _Symbol extends StatelessWidget {
  const _Symbol(this.text, this.color);

  final String text;
  final Color color;

  @override
  Widget build(BuildContext context) => FittedBox(
    child: Text(
      text,
      textScaler: TextScaler.noScaling,
      style: TextStyle(
        fontSize: 120,
        height: 1.3,
        fontWeight: FontWeight.w800,
        color: color,
        shadows: AppColors.stickerRim(color),
      ),
    ),
  );
}

/// Apples in rows of five, so the amount can be counted by touch.
class ObjectCounters extends StatelessWidget {
  const ObjectCounters(this.count, {super.key});

  final int count;

  @override
  Widget build(BuildContext context) => FittedBox(
    child: Column(
      children: [
        for (var row = 0; row * 5 < count; row++)
          Row(
            children: [
              for (var i = row * 5; i < min(count, row * 5 + 5); i++)
                const EmojiPicture('🍎', size: 48),
            ],
          ),
      ],
    ),
  );
}

class ShapePainter extends CustomPainter {
  const ShapePainter(this.shape, this.color, {this.outlined = false});

  final ShapeKind shape;
  final Color color;
  final bool outlined;

  @override
  void paint(Canvas canvas, Size size) {
    final side = size.shortestSide * 0.92;
    final path = _path(
      Rect.fromCenter(
        center: size.center(Offset.zero),
        width: side,
        height: side,
      ),
    );
    canvas.drawPath(path, Paint()..color = color);
    if (outlined) {
      canvas.drawPath(
        path,
        Paint()
          ..color = AppColors.ink.withValues(alpha: 0.25)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 4,
      );
    }
  }

  Path _path(Rect r) => switch (shape) {
    ShapeKind.circle => Path()..addOval(r),
    ShapeKind.square => Path()..addRect(r.deflate(r.width * 0.06)),
    ShapeKind.rectangle =>
      Path()..addRect(
        Rect.fromCenter(
          center: r.center,
          width: r.width,
          height: r.height * 0.58,
        ),
      ),
    ShapeKind.oval =>
      Path()..addOval(
        Rect.fromCenter(
          center: r.center,
          width: r.width,
          height: r.height * 0.64,
        ),
      ),
    ShapeKind.triangle => _polygon(r, 3),
    // Equal sides, but narrower than tall, so it is not a turned square.
    ShapeKind.diamond =>
      Path()..addPolygon([
        r.topCenter,
        Offset(r.center.dx + r.width * 0.34, r.center.dy),
        r.bottomCenter,
        Offset(r.center.dx - r.width * 0.34, r.center.dy),
      ], true),
    ShapeKind.pentagon => _polygon(r, 5),
    ShapeKind.hexagon => _polygon(r, 6),
    ShapeKind.star => _polygon(r, 10, inner: 0.45),
    ShapeKind.heart => _heart(r),
  };

  Path _polygon(Rect r, int points, {double inner = 1}) => Path()
    ..addPolygon([
      for (var i = 0; i < points; i++)
        r.center +
            Offset.fromDirection(
              -pi / 2 + 2 * pi * i / points,
              r.width / 2 * (i.isOdd ? inner : 1),
            ),
    ], true);

  Path _heart(Rect r) {
    Offset at(double x, double y) =>
        Offset(r.left + r.width * x, r.top + r.height * y);
    final path = Path()..moveTo(at(0.5, 0.95).dx, at(0.5, 0.95).dy);
    void curve(Offset a, Offset b, Offset c) =>
        path.cubicTo(a.dx, a.dy, b.dx, b.dy, c.dx, c.dy);
    curve(at(-0.3, 0.45), at(0.15, -0.15), at(0.5, 0.25));
    curve(at(0.85, -0.15), at(1.3, 0.45), at(0.5, 0.95));
    return path..close();
  }

  @override
  bool shouldRepaint(ShapePainter old) =>
      old.shape != shape || old.color != color || old.outlined != outlined;
}
