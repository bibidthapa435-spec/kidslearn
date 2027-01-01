import 'dart:math';

/// Side of the square that glyphs and strokes are measured in.
const traceBox = 200.0;

/// Judges a tracing by how much of the letter is covered. Forgiving on
/// purpose: stroke order is not checked, and small slips do not matter.
class TraceScorer {
  TraceScorer(this._targets, {this.tolerance = 16});

  /// Points that lie inside the letter.
  final List<Point<double>> _targets;
  final double tolerance;

  final _covered = <int>{};
  int _touches = 0;
  int _onLetter = 0;
  Point<double>? _last;

  double get coverage =>
      _targets.isEmpty ? 0 : _covered.length / _targets.length;

  /// Share of the drawing that is on the letter, so scribbling over the whole
  /// square does not count.
  double get accuracy => _touches == 0 ? 0 : _onLetter / _touches;

  bool get isComplete => coverage >= 0.8 && accuracy >= 0.6;

  void begin(Point<double> point) {
    _last = null;
    add(point);
  }

  /// Fills the gap since the last point, because fast fingers report few.
  void add(Point<double> point) {
    final from = _last ?? point;
    final steps = max(1, (from.distanceTo(point) / 4).ceil());
    for (var i = 1; i <= steps; i++) {
      _touch(from + (point - from) * (i / steps));
    }
    _last = point;
  }

  void clear() {
    _covered.clear();
    _touches = 0;
    _onLetter = 0;
    _last = null;
  }

  void _touch(Point<double> point) {
    final reach = tolerance * tolerance;
    var near = false;
    for (var i = 0; i < _targets.length; i++) {
      if (_targets[i].squaredDistanceTo(point) <= reach) {
        _covered.add(i);
        near = true;
      }
    }
    _touches++;
    if (near) _onLetter++;
  }
}
