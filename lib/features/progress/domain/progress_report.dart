import '../../content/domain/learning_level.dart';
import 'activity.dart';
import 'learning_progress.dart';

/// How many different activities are finished, out of those on offer.
class Share {
  const Share(this.done, this.total);

  final int done;
  final int total;

  double get fraction => total == 0 ? 0 : done / total;
}

/// What the parent dashboard shows, worked out from saved progress.
class ProgressReport {
  ProgressReport._({
    required this.stars,
    required this.completed,
    required this.activeDays,
    required this.today,
    required this.week,
    required this.areas,
    required this.levels,
    required this.history,
  });

  factory ProgressReport({
    required LearningProgress progress,
    required List<Activity> activities,
    required LearningLevel level,
    required DateTime now,
  }) {
    Share share(Iterable<Activity> some) => Share(
      some.where((a) => progress.isCompleted(a.id)).length,
      some.length,
    );
    final perDay = <String, int>{};
    for (final record in progress.history) {
      final day = LearningProgress.dayKey(record.at);
      perDay[day] = (perDay[day] ?? 0) + 1;
    }
    int countOn(DateTime day) => perDay[LearningProgress.dayKey(day)] ?? 0;
    return ProgressReport._(
      stars: progress.stars,
      completed: progress.completions.values.fold(0, (sum, n) => sum + n),
      activeDays: progress.activeDays.length,
      today: countOn(now),
      week: [
        for (var ago = 6; ago >= 0; ago--)
          // Calendar days, not 24-hour steps, so clock changes do not matter.
          if (DateTime(now.year, now.month, now.day - ago) case final day)
            (day: day, count: countOn(day)),
      ],
      areas: {
        for (final area in ActivityArea.values)
          // A class may not offer a subject yet, such as patterns.
          if (share(
                activities.where(
                  (a) => a.area == area && level.includes(a.minLevel),
                ),
              )
              case final share when share.total > 0)
            area: share,
      },
      levels: {
        for (final each in LearningLevel.values)
          each: share(activities.where((a) => a.minLevel == each)),
      },
      history: progress.history.reversed.toList(),
    );
  }

  final int stars;

  /// Every finish counts, including repeats.
  final int completed;
  final int activeDays;
  final int today;

  /// The last seven days, ending today.
  final List<({DateTime day, int count})> week;

  /// What the child's class offers, by subject.
  final Map<ActivityArea, Share> areas;

  /// What each class adds to the ones below it.
  final Map<LearningLevel, Share> levels;

  /// Newest first.
  final List<CompletionRecord> history;
}
