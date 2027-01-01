import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/child_widgets.dart';
import '../../../core/widgets/menu_widgets.dart';
import '../../content/domain/learning_level.dart';
import '../../profile/presentation/profile_notifier.dart';
import '../../progress/presentation/progress_notifier.dart';
import '../../progress/presentation/progress_report_provider.dart';
import '../../settings/presentation/settings_notifier.dart';
import 'activity_screens.dart';
import 'parent_settings_screen.dart';
import 'parent_strings.dart';
import 'parent_widgets.dart';

class ParentDashboardScreen extends ConsumerStatefulWidget {
  const ParentDashboardScreen({super.key});

  @override
  ConsumerState<ParentDashboardScreen> createState() =>
      _ParentDashboardScreenState();
}

class _ParentDashboardScreenState extends ConsumerState<ParentDashboardScreen> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    // The phone may be handed back to the child, so the next visit asks again.
    _lifecycle = AppLifecycleListener(
      onHide: () => Navigator.of(context).popUntil((route) => route.isFirst),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(parentStringsProvider);
    final report = ref.watch(progressReportProvider);
    final undated = ref.watch(progressProvider).undated;
    final profile = ref.watch(profileProvider);
    final goal = ref.watch(settingsProvider.select((s) => s.dailyGoal));
    if (profile == null) return const SizedBox();
    final text = parentTheme.textTheme;
    return ParentPage(
      title: strings.title,
      actions: [
        IconButton(
          tooltip: strings.settings,
          onPressed: () =>
              openScreen(context, (_) => const ParentSettingsScreen()),
          icon: const Icon(Icons.settings_rounded),
        ),
      ],
      children: [
        ParentCard(
          child: Row(
            children: [
              EmojiPicture(profile.avatar, size: 64),
              const SizedBox(width: 16),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      profile.nickname.isEmpty
                          ? strings.noName
                          : profile.nickname,
                      style: text.titleLarge,
                    ),
                    Text(
                      '${strings.child.level(profile.level)} · '
                      '${strings.child.ages(profile.level)}',
                    ),
                  ],
                ),
              ),
              IconButton(
                tooltip: strings.profile,
                onPressed: () =>
                    openScreen(context, (_) => const EditProfileScreen()),
                icon: const Icon(Icons.edit_rounded),
              ),
            ],
          ),
        ),
        _Totals([
          (Icons.star_rounded, strings.stars, strings.number(report.stars)),
          (
            Icons.check_circle_rounded,
            strings.completed,
            strings.number(report.completed),
          ),
          (
            Icons.calendar_month_rounded,
            strings.activeDays,
            strings.number(report.activeDays),
          ),
          (
            report.today >= goal
                ? Icons.emoji_events_rounded
                : Icons.flag_rounded,
            strings.today,
            strings.outOf((report.today, goal)),
          ),
        ]),
        ParentCard(
          title: strings.thisWeek,
          child: _WeekChart(report.week, strings),
        ),
        ParentCard(
          title: strings.bySubject,
          child: Column(
            children: [
              for (final MapEntry(key: area, value: share)
                  in report.areas.entries)
                ProgressRow(
                  key: ValueKey(area),
                  picture: areaPicture(area),
                  label: strings.area(area),
                  count: strings.outOf((share.done, share.total)),
                  fraction: share.fraction,
                  color: areaColor(area),
                  onTap: () =>
                      openScreen(context, (_) => AreaScreen(area: area)),
                ),
            ],
          ),
        ),
        ParentCard(
          title: strings.byClass,
          subtitle: strings.byClassHint,
          child: Column(
            children: [
              for (final MapEntry(key: level, value: share)
                  in report.levels.entries)
                ProgressRow(
                  key: ValueKey(level),
                  picture: const {
                    LearningLevel.nursery: '🌱',
                    LearningLevel.lkg: '🌿',
                    LearningLevel.ukg: '🌳',
                  }[level]!,
                  label: strings.child.level(level),
                  count: strings.outOf((share.done, share.total)),
                  fraction: share.fraction,
                  color: ParentColors.primary,
                ),
            ],
          ),
        ),
        ParentCard(
          title: strings.recent,
          trailing: TextButton(
            key: const ValueKey('history'),
            onPressed: () =>
                openScreen(context, (_) => const ActivityHistoryScreen()),
            child: Text(strings.seeAll),
          ),
          child: report.completed == 0
              ? Text(strings.nothingYet)
              : Column(
                  children: [
                    for (final record in report.history.take(5))
                      CompletionTile(
                        activityId: record.activityId,
                        when: strings.dateTime(record.at),
                      ),
                    // Finished before dates were kept.
                    if (report.history.isEmpty)
                      for (final MapEntry(key: id, value: count)
                          in undated.entries.take(5))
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

/// Two totals in a row on phones, four on wider screens.
class _Totals extends StatelessWidget {
  const _Totals(this.totals);

  final List<(IconData, String, String)> totals;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      final columns = box.maxWidth > 560 ? 4 : 2;
      const gap = 12.0;
      final width = (box.maxWidth - gap * (columns - 1)) / columns;
      return Wrap(
        spacing: gap,
        runSpacing: gap,
        children: [
          for (final (icon, label, value) in totals)
            SizedBox(
              width: width,
              child: MergeSemantics(
                child: ParentCard(
                  child: Column(
                    children: [
                      Icon(icon, color: AppColors.star, size: 32),
                      FittedBox(
                        child: Text(
                          value,
                          style: const TextStyle(
                            fontSize: 28,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      FittedBox(child: Text(label)),
                    ],
                  ),
                ),
              ),
            ),
        ],
      );
    },
  );
}

class _WeekChart extends StatelessWidget {
  const _WeekChart(this.week, this.strings);

  final List<({DateTime day, int count})> week;
  final ParentStrings strings;

  @override
  Widget build(BuildContext context) {
    final most = max(1, week.map((d) => d.count).reduce(max));
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        for (final (:day, :count) in week)
          Expanded(
            child: Semantics(
              label: '${strings.weekday(day)}: ${strings.number(count)}',
              excludeSemantics: true,
              child: Column(
                children: [
                  FittedBox(child: Text(strings.number(count))),
                  const SizedBox(height: 4),
                  Container(
                    width: 22,
                    height: 6 + 84 * count / most,
                    decoration: BoxDecoration(
                      color: count == 0
                          ? ParentColors.background
                          : ParentColors.primary,
                      borderRadius: BorderRadius.circular(6),
                    ),
                  ),
                  const SizedBox(height: 4),
                  FittedBox(child: Text(strings.weekday(day))),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
