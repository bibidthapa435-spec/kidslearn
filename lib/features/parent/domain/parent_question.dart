import 'dart:math';

/// A sum that an adult answers at a glance and a small child cannot.
class ParentQuestion {
  const ParentQuestion(this.left, this.right);

  factory ParentQuestion.random(Random random) =>
      ParentQuestion(6 + random.nextInt(4), 3 + random.nextInt(7));

  final int left;
  final int right;

  String get answer => '${left * right}';
}
