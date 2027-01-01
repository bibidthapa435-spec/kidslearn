enum LearningLevel {
  nursery,
  lkg,
  ukg;

  /// Older children also see everything from the levels below.
  bool includes(LearningLevel other) => index >= other.index;
}
