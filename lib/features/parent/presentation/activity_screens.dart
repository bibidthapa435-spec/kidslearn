import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../content/domain/learning_level.dart';
import '../../profile/presentation/profile_notifier.dart';
import '../../progress/domain/activity.dart';
import '../../progress/domain/progress_report.dart';
import '../../progress/presentation/progress_notifier.dart';
import '../../progress/presentation/progress_report_provider.dart';
import 'parent_strings.dart';
import 'parent_widgets.dart';

/// One finished activity: what it was, its subject, when, and its stars.
class CompletionTile extends ConsumerWidget {
  const CompletionTile({
    super.key,
    required this.activityId,
    required this.when,
    this.stars = 1,
  });

  final String activityId;
  final String when;
  final int stars;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(parentStringsProvider);
    final activity = ref
        .watch(activitiesProvider)
        .where((a) => a.id == activityId)
        .firstOrNull;
    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: SizedBox.square(
        dimension: 36,
        child: FittedBox(
          child: activity == null
              ? const Icon(Icons.extension_rounded)
              : Text(
                  areaPicture(activity.area),
                  style: TextStyle(
                    color: areaColor(activity.area),
                    fontWeight: FontWeight.w700,
                  ),
                ),
        ),
      ),
      // An activity removed by an update still has a place in the history.
      title: Text(activity == null ? activityId : strings.activity(activity)),
      subtitle: Text(
        [
          if (activity != null) strings.area(activity.area),
          when,
          strings.done,
        ].join(' · '),
      ),
      trailing: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(strings.number(stars)),
          Icon(
            Icons.star_rounded,
            color: AppColors.star,
            semanticLabel: strings.stars,
          ),
        ],
      ),
    );
  }
}

class ActivityHistoryScreen extends ConsumerWidget {
  const ActivityHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(parentStringsProvider);
    final history = ref.watch(progressReportProvider).history;
    final undated = ref.watch(progressProvider).undated;
    return ParentPage(
      title: strings.history,
      children: [
        if (history.isEmpty && undated.isEmpty)
          ParentCard(child: Text(strings.nothingYet)),
        for (final record in history)
          ParentCard(
            child: CompletionTile(
              activityId: record.activityId,
              when: strings.dateTime(record.at),
            ),
          ),
        if (undated.isNotEmpty)
          ParentCard(
            title: strings.earlier,
            child: Column(
              children: [
                for (final MapEntry(key: id, value: count) in undated.entries)
                  CompletionTile(
                    activityId: id,
                    when: strings.noDate,
                    stars: count,
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

/// Every activity the child's class offers in one subject, done or not.
class AreaScreen extends ConsumerWidget {
  const AreaScreen({super.key, required this.area});

  final ActivityArea area;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(parentStringsProvider);
    final progress = ref.watch(progressProvider);
    final level = ref.watch(profileProvider)?.level ?? LearningLevel.nursery;
    final share =
        ref.watch(progressReportProvider).areas[area] ?? const Share(0, 0);
    final activities = [
      for (final activity in ref.watch(activitiesProvider))
        if (activity.area == area && level.includes(activity.minLevel))
          activity,
    ];
    return ParentPage(
      title: strings.area(area),
      children: [
        ParentCard(
          child: ProgressRow(
            picture: areaPicture(area),
            label: strings.child.level(level),
            count: strings.outOf((share.done, share.total)),
            fraction: share.fraction,
            color: areaColor(area),
          ),
        ),
        for (final activity in activities)
          ParentCard(
            key: ValueKey(activity.id),
            child: Row(
              children: [
                Icon(
                  progress.isCompleted(activity.id)
                      ? Icons.check_circle_rounded
                      : Icons.circle_outlined,
                  color: areaColor(area),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Wrap(
                    alignment: WrapAlignment.spaceBetween,
                    spacing: 12,
                    children: [
                      Text(strings.activity(activity)),
                      Text(
                        progress.isCompleted(activity.id)
                            ? '${strings.done} × '
                                  '${strings.number(progress.completions[activity.id]!)}'
                            : strings.notYet,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}
