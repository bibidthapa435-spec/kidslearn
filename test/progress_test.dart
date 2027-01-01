import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:sano_sathi/features/content/data/catalog.dart';
import 'package:sano_sathi/features/content/domain/learning_level.dart';
import 'package:sano_sathi/features/games/presentation/game_options.dart';
import 'package:sano_sathi/features/progress/data/hive_progress_repository.dart';
import 'package:sano_sathi/features/progress/domain/activity.dart';
import 'package:sano_sathi/features/progress/domain/learning_progress.dart';
import 'package:sano_sathi/features/progress/domain/progress_report.dart';
import 'package:sano_sathi/features/quiz/presentation/phonics_options.dart';
import 'package:sano_sathi/features/settings/domain/app_settings.dart';
import 'package:sano_sathi/core/l10n/strings.dart';
import 'package:sano_sathi/features/tracing/domain/trace_items.dart';
import 'package:sano_sathi/features/tracing/presentation/drawing_options.dart';

final _activities = buildActivities(Catalog.sets);
final _now = DateTime(2027, 3, 3, 10);

ProgressReport _report(
  LearningProgress progress, [
  LearningLevel level = LearningLevel.nursery,
]) => ProgressReport(
  progress: progress,
  activities: _activities,
  level: level,
  now: _now,
);

void main() {
  test('the activity list matches what children can open', () {
    const strings = Strings(AppLanguage.english);
    final ids = _activities.map((a) => a.id);
    expect(ids.toSet(), hasLength(ids.length));
    for (final level in LearningLevel.values) {
      final offered = {
        for (final a in _activities)
          if (a is TraceActivity && level.includes(a.minLevel)) a.id,
      };
      final shown = {
        for (final category in traceCategories)
          for (final item in traceItems(category, level)) traceProgressId(item),
      };
      expect(offered, shown);
      expect(
        {
          for (final a in _activities)
            if (a is GameActivity && level.includes(a.minLevel)) ValueKey(a.id),
        },
        {for (final option in gameOptions(level, strings)) option.key},
      );
    }
    expect(phonicsOptions(LearningLevel.ukg, strings), hasLength(3));
  });

  test('a new child has empty, not broken, progress', () {
    final report = _report(const LearningProgress());
    expect((report.stars, report.completed, report.today), (0, 0, 0));
    expect(report.week, hasLength(7));
    for (final share in [...report.areas.values, ...report.levels.values]) {
      expect(share.fraction, 0);
      expect(share.total, greaterThan(0));
    }
  });

  test('repeats count as completions but not as further progress', () {
    final progress = const LearningProgress()
        .withCompleted('numbers_1', _now)
        .withCompleted('numbers_1', _now);
    final report = _report(progress);
    expect((report.stars, report.completed), (2, 2));
    final numbers = report.areas[ActivityArea.numbers]!;
    expect((numbers.done, numbers.total, numbers.fraction), (1, 1, 1));
  });

  test('subject progress follows the class, class progress does not', () {
    final progress = const LearningProgress()
        .withCompleted('numbers_1', _now)
        .withCompleted('numbers_11', _now)
        .withCompleted('trace_english_A', _now)
        .withCompleted('game_find', _now);
    Share numbers(LearningLevel l) =>
        _report(progress, l).areas[ActivityArea.numbers]!;
    expect(
      (
        numbers(LearningLevel.nursery).done,
        numbers(LearningLevel.nursery).total,
      ),
      (1, 1),
    );
    expect(
      (numbers(LearningLevel.lkg).done, numbers(LearningLevel.lkg).total),
      (2, 5),
    );
    expect(
      (numbers(LearningLevel.ukg).done, numbers(LearningLevel.ukg).total),
      (2, 10),
    );

    for (final level in LearningLevel.values) {
      final levels = _report(progress, level).levels;
      expect(levels[LearningLevel.nursery]!.done, 3);
      expect(levels[LearningLevel.lkg]!.done, 1);
      expect(levels[LearningLevel.ukg]!.done, 0);
    }
    final games = _report(progress).areas[ActivityArea.games]!;
    expect((games.done, games.total), (1, 4));
  });

  test('the week counts calendar days and ends today', () {
    final progress = const LearningProgress()
        .withCompleted('a', DateTime(2027, 2, 24, 23, 59)) // 7 days ago
        .withCompleted('a', DateTime(2027, 2, 25, 0, 1))
        .withCompleted('a', DateTime(2027, 3, 2, 23, 59))
        .withCompleted('a', DateTime(2027, 3, 3, 0, 1))
        .withCompleted('a', _now);
    final report = _report(progress);
    expect(report.week.map((d) => d.count), [1, 0, 0, 0, 0, 1, 2]);
    expect(report.week.last.day, DateTime(2027, 3, 3));
    expect(report.today, 2);
    expect(report.history.first.at, _now);
  });

  test('progress saved by the earlier version keeps its stars', () {
    final old = LearningProgress.fromMap({
      'stars': 3,
      'completions': {'numbers_1': 2, 'game_find': 1},
      'activeDays': ['2027-01-01'],
    });
    expect(old.stars, 3);
    expect(old.history, isEmpty);
    expect(old.undated, {'numbers_1': 2, 'game_find': 1});

    final next = old.withCompleted('numbers_1', _now);
    expect(next.stars, 4);
    expect(next.undated, {'numbers_1': 2, 'game_find': 1});
  });

  test('history is limited, and older finishes still count', () {
    var progress = const LearningProgress();
    for (var i = 0; i < LearningProgress.maxHistory + 5; i++) {
      progress = progress.withCompleted('a', _now.add(Duration(minutes: i)));
    }
    expect(progress.history, hasLength(LearningProgress.maxHistory));
    expect(progress.stars, LearningProgress.maxHistory + 5);
    expect(progress.undated, {'a': 5});
  });

  test('history survives a restart, and damaged entries are skipped', () async {
    final folder = await Directory.systemTemp.createTemp('sano_sathi_history');
    Hive.init(folder.path);
    var box = await Hive.openBox<dynamic>('progress');
    await HiveProgressRepository(box)
        .save(const LearningProgress().withCompleted('numbers_1', _now));
    await Hive.close();
    box = await Hive.openBox<dynamic>('progress');
    final saved = HiveProgressRepository(box).load().history.single;
    expect((saved.activityId, saved.at), ('numbers_1', _now));
    await Hive.close();
    await folder.delete(recursive: true);

    final damaged = LearningProgress.fromMap({
      'history': [
        {'id': 'a'},
        'x',
        {'id': 'b', 'at': 5},
      ],
    });
    expect(damaged.history.single.activityId, 'b');
  });
}
