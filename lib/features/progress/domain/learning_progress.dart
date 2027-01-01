class LearningProgress {
  const LearningProgress({
    this.stars = 0,
    this.completions = const {},
    this.activeDays = const {},
  });

  final int stars;

  /// Set id to the number of times it was finished.
  final Map<String, int> completions;

  /// Days with at least one finished set, as `yyyy-mm-dd`.
  final Set<String> activeDays;

  bool isCompleted(String setId) => (completions[setId] ?? 0) > 0;

  LearningProgress withCompleted(String setId, DateTime now) =>
      LearningProgress(
        stars: stars + 1,
        completions: {...completions, setId: (completions[setId] ?? 0) + 1},
        activeDays: {...activeDays, dayKey(now)},
      );

  static String dayKey(DateTime day) =>
      '${day.year}-${'${day.month}'.padLeft(2, '0')}-'
      '${'${day.day}'.padLeft(2, '0')}';

  Map<String, Object> toMap() => {
    'stars': stars,
    'completions': completions,
    'activeDays': activeDays.toList(),
  };

  factory LearningProgress.fromMap(Map<dynamic, dynamic> map) {
    final stars = map['stars'];
    final completions = map['completions'];
    final days = map['activeDays'];
    return LearningProgress(
      stars: stars is int && stars > 0 ? stars : 0,
      completions: {
        if (completions is Map)
          for (final entry in completions.entries)
            if (entry.key is String && entry.value is int)
              entry.key as String: entry.value as int,
      },
      activeDays: days is List ? days.whereType<String>().toSet() : const {},
    );
  }
}

abstract interface class ProgressRepository {
  LearningProgress load();
  Future<void> save(LearningProgress progress);
}
