import '../../content/domain/learning_level.dart';
import 'activity.dart';
import 'learning_progress.dart';

/// What a child could enjoy next: something new from their own class if there is
/// any, and a different subject from the last few.
Activity nextActivity(
  List<Activity> activities,
  LearningProgress progress,
  LearningLevel level,
) {
  final offered = activities.where((a) => level.includes(a.minLevel));
  int timesDone(Activity a) => progress.completions[a.id] ?? 0;
  final fewest = offered.map(timesDone).reduce((a, b) => a < b ? a : b);
  final fresh = offered.where((a) => timesDone(a) == fewest);
  final own = fresh.where((a) => a.minLevel == level);
  final choices = own.isEmpty ? fresh : own;

  final areaOf = {for (final a in activities) a.id: a.area};
  final lastPlayed = {
    for (final (i, record) in progress.history.indexed)
      areaOf[record.activityId]: i,
  };
  int seen(Activity a) => lastPlayed[a.area] ?? -1;
  return choices.reduce(
    (best, a) =>
        seen(a) < seen(best) ||
            seen(a) == seen(best) && a.area.index < best.area.index
        ? a
        : best,
  );
}
