import 'dart:math';

import 'package:material_ui/material_ui.dart';

class Stroke {
  Stroke(this.color, this.width, Offset start) : points = [start];

  /// Null rubs out.
  final Color? color;
  final double width;
  final List<Offset> points;
}

/// Holds the strokes and repaints the board as they grow.
class DrawingController extends ChangeNotifier {
  /// Measured on the board as it was when the drawing began.
  final strokes = <Stroke>[];
  Size? _canvas;

  /// How the drawing sits on a board of another size, such as after the phone
  /// is turned: scaled evenly to fit, and centred.
  (double scale, Offset shift) fit(Size board) {
    final canvas = _canvas;
    if (canvas == null) return (1, Offset.zero);
    final scale = min(board.width / canvas.width, board.height / canvas.height);
    return (
      scale,
      board.center(Offset.zero) - canvas.center(Offset.zero) * scale,
    );
  }

  Offset _toCanvas(Offset at, Size board) {
    final (scale, shift) = fit(board);
    return (at - shift) / scale;
  }

  void begin(Color? color, double width, Offset at, Size board) {
    if (strokes.isEmpty) _canvas = board;
    strokes.add(Stroke(color, width / fit(board).$1, _toCanvas(at, board)));
    notifyListeners();
  }

  void extend(Offset to, Size board) {
    strokes.last.points.add(_toCanvas(to, board));
    notifyListeners();
  }

  /// Draws every stroke so far on a board of [size].
  void paint(Canvas canvas, Size size) {
    final (scale, shift) = fit(size);
    canvas
      ..save()
      ..translate(shift.dx, shift.dy)
      ..scale(scale);
    for (final stroke in strokes) {
      final paint = Paint()
        ..color = stroke.color ?? const Color(0xFF000000)
        ..blendMode = stroke.color == null ? BlendMode.clear : BlendMode.srcOver
        ..strokeWidth = stroke.width
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      final points = stroke.points;
      if (points.length == 1) {
        canvas.drawCircle(points.first, stroke.width / 2, paint);
        continue;
      }
      final path = Path()..moveTo(points.first.dx, points.first.dy);
      for (final point in points.skip(1)) {
        path.lineTo(point.dx, point.dy);
      }
      canvas.drawPath(path, paint..style = PaintingStyle.stroke);
    }
    canvas.restore();
  }

  void undo() {
    if (strokes.isEmpty) return;
    strokes.removeLast();
    notifyListeners();
  }

  void clear() {
    strokes.clear();
    notifyListeners();
  }
}

/// A surface to draw on. Follows one finger, so a resting palm adds nothing.
class DrawingBoard extends StatefulWidget {
  const DrawingBoard({
    super.key,
    required this.controller,
    required this.color,
    required this.strokeWidth,
    this.letter,
    this.onStart,
    this.onMove,
    this.onEnd,
  });

  final DrawingController controller;
  final Color? color;
  final double strokeWidth;

  /// Draws the board instead: a letter to fill. Its paper is clear.
  final CustomPainter? letter;
  final ValueChanged<Offset>? onStart;
  final ValueChanged<Offset>? onMove;
  final VoidCallback? onEnd;

  @override
  State<DrawingBoard> createState() => _DrawingBoardState();
}

class _DrawingBoardState extends State<DrawingBoard> {
  int? _finger;

  void _lift(PointerEvent event) {
    if (event.pointer != _finger) return;
    _finger = null;
    widget.onEnd?.call();
  }

  @override
  Widget build(BuildContext context) => Listener(
    behavior: HitTestBehavior.opaque,
    onPointerDown: (event) {
      if (_finger != null) return;
      _finger = event.pointer;
      widget.controller.begin(
        widget.color,
        widget.strokeWidth,
        event.localPosition,
        context.size!,
      );
      widget.onStart?.call(event.localPosition);
    },
    onPointerMove: (event) {
      // The strokes can be cleared while a finger is still down.
      if (event.pointer != _finger || widget.controller.strokes.isEmpty) return;
      widget.controller.extend(event.localPosition, context.size!);
      widget.onMove?.call(event.localPosition);
    },
    onPointerUp: _lift,
    onPointerCancel: _lift,
    child: ClipRRect(
      borderRadius: BorderRadius.circular(28),
      child: ColoredBox(
        color: widget.letter == null ? Colors.white : Colors.transparent,
        child: RepaintBoundary(
          child: CustomPaint(
            painter: widget.letter ?? _StrokesPainter(widget.controller),
            child: const SizedBox.expand(),
          ),
        ),
      ),
    ),
  );
}

class _StrokesPainter extends CustomPainter {
  _StrokesPainter(this.controller) : super(repaint: controller);

  final DrawingController controller;

  @override
  void paint(Canvas canvas, Size size) {
    // A layer of its own lets the eraser remove strokes but not the paper.
    canvas.saveLayer(Offset.zero & size, Paint());
    controller.paint(canvas, size);
    canvas.restore();
  }

  @override
  bool shouldRepaint(_StrokesPainter old) => old.controller != controller;
}
