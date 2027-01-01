import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/clock.dart';
import '../../content/data/catalog.dart';
import '../../content/domain/learning_level.dart';
import '../../profile/presentation/profile_notifier.dart';
import '../domain/activity.dart';
import '../domain/progress_report.dart';
import 'progress_notifier.dart';

final activitiesProvider = Provider<List<Activity>>(
  (ref) => buildActivities(Catalog.sets),
);

/// Recalculated each time the parent area opens, so "today" is up to date.
final progressReportProvider = Provider.autoDispose<ProgressReport>(
  (ref) => ProgressReport(
    progress: ref.watch(progressProvider),
    activities: ref.watch(activitiesProvider),
    level: ref.watch(profileProvider)?.level ?? LearningLevel.nursery,
    now: ref.watch(clockProvider)(),
  ),
);
