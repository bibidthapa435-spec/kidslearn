/// A tune for eight bars, as steps of the scale from 0. All are old enough to
/// belong to everyone.
enum Tune {
  twinkle('⭐', [0, 0, 4, 4, 5, 5, 4, 3, 3, 2, 2, 1, 1, 0]),
  lamb('🐑', [2, 1, 0, 1, 2, 2, 2, 1, 1, 1, 2, 4, 4]),
  joy('☀️', [2, 2, 3, 4, 4, 3, 2, 1, 0, 0, 1, 2, 2, 1, 1]);

  const Tune(this.picture, this.steps);

  final String picture;
  final List<int> steps;
}
