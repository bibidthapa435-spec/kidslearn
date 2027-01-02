/// One finished activity. Each earns one star.
class CompletionRecord {
  const CompletionRecord(this.activityId, this.at);

  final String activityId;
  final DateTime at;
}

class LearningProgress {
  const LearningProgress({
    this.stars = 0,
    this.completions = const {},
    this.activeDays = const {},
    this.history = const [],
  });

  /// Enough for months of use without the saved record growing for ever.
  static const maxHistory = 500;

  final int stars;

  /// Activity id to the number of times it was finished.
  final Map<String, int> completions;

  /// Days with at least one finished activity, as `yyyy-mm-dd`.
  final Set<String> activeDays;

  /// Oldest first.
  final List<CompletionRecord> history;

  bool isCompleted(String setId) => (completions[setId] ?? 0) > 0;

  /// How many activities were finished on [day].
  int doneOn(DateTime day) =>
      history.where((record) => dayKey(record.at) == dayKey(day)).length;

  /// How many days in a row had a finished activity, up to and with [day].
  int streakOn(DateTime day) {
    var days = 0;
    // Calendar days, not 24-hour steps, so clock changes do not matter.
    while (activeDays.contains(
      dayKey(DateTime(day.year, day.month, day.day - days)),
    )) {
      days++;
    }
    return days;
  }

  /// Completions with no record in [history]: made before dates were kept, or
  /// older than the newest [maxHistory].
  Map<String, int> get undated {
    final left = {...completions};
    for (final record in history) {
      left.update(record.activityId, (n) => n - 1, ifAbsent: () => 0);
    }
    return left..removeWhere((_, count) => count <= 0);
  }

  LearningProgress withCompleted(String setId, DateTime now) {
    final all = [...history, CompletionRecord(setId, now)];
    return LearningProgress(
      stars: stars + 1,
      completions: {...completions, setId: (completions[setId] ?? 0) + 1},
      activeDays: {...activeDays, dayKey(now)},
      history: all.length > maxHistory
          ? all.sublist(all.length - maxHistory)
          : all,
    );
  }

  static String dayKey(DateTime day) =>
      '${day.year}-${'${day.month}'.padLeft(2, '0')}-'
      '${'${day.day}'.padLeft(2, '0')}';

  Map<String, Object> toMap() => {
    'stars': stars,
    'completions': completions,
    'activeDays': activeDays.toList(),
    'history': [
      for (final record in history)
        {'id': record.activityId, 'at': record.at.millisecondsSinceEpoch},
    ],
  };

  factory LearningProgress.fromMap(Map<dynamic, dynamic> map) {
    final stars = map['stars'];
    final completions = map['completions'];
    final days = map['activeDays'];
    final history = map['history'];
    return LearningProgress(
      stars: stars is int && stars > 0 ? stars : 0,
      completions: {
        if (completions is Map)
          for (final entry in completions.entries)
            if (entry.key is String && entry.value is int)
              entry.key as String: entry.value as int,
      },
      activeDays: days is List ? days.whereType<String>().toSet() : const {},
      history: [
        if (history is List)
          for (final record in history)
            if (record case {'id': final String id, 'at': final int at})
              CompletionRecord(id, DateTime.fromMillisecondsSinceEpoch(at)),
      ],
    );
  }
}

abstract interface class ProgressRepository {
  LearningProgress load();
  Future<void> save(LearningProgress progress);
}
