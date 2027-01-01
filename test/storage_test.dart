import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:sano_sathi/core/storage/app_storage.dart';
import 'package:sano_sathi/features/content/domain/learning_level.dart';
import 'package:sano_sathi/features/profile/data/hive_profile_repository.dart';
import 'package:sano_sathi/features/profile/domain/child_profile.dart';
import 'package:sano_sathi/features/progress/data/hive_progress_repository.dart';
import 'package:sano_sathi/features/progress/domain/learning_progress.dart';

void main() {
  late Directory folder;

  setUp(() async {
    folder = await Directory.systemTemp.createTemp('sano_sathi_test');
    Hive.init(folder.path);
  });

  tearDown(() async {
    await Hive.close();
    await folder.delete(recursive: true);
  });

  test('profile and progress survive a restart', () async {
    var profiles = HiveProfileRepository(await Hive.openBox('profile'));
    var progress = HiveProgressRepository(await Hive.openBox('progress'));
    expect(profiles.load(), isNull);
    expect(progress.load().stars, 0);

    await profiles.save(
      const ChildProfile(
        nickname: 'Anu',
        avatar: '🐯',
        level: LearningLevel.ukg,
      ),
    );
    final day = DateTime(2027, 1, 5);
    await progress.save(
      const LearningProgress()
          .withCompleted('numbers_1', day)
          .withCompleted('numbers_1', day),
    );
    await Hive.close();

    profiles = HiveProfileRepository(await Hive.openBox('profile'));
    progress = HiveProgressRepository(await Hive.openBox('progress'));
    final profile = profiles.load()!;
    expect(
      (profile.nickname, profile.avatar, profile.level),
      ('Anu', '🐯', LearningLevel.ukg),
    );
    final saved = progress.load();
    expect(saved.stars, 2);
    expect(saved.completions, {'numbers_1': 2});
    expect(saved.activeDays, {'2027-01-05'});
  });

  test('one store that fails to open does not affect the others', () async {
    final storage = await AppStorage.openEach(
      settings: () async => throw StateError('settings'),
      profile: () async =>
          HiveProfileRepository(await Hive.openBox<dynamic>('profile')),
      progress: () async => throw StateError('progress'),
      garden: () async => throw StateError('garden'),
    );
    expect(storage.garden.load().placed, isEmpty);
    expect(storage.settings.load().soundOn, isTrue);
    expect(storage.progress.load().stars, 0);
    expect(storage.profile, isA<HiveProfileRepository>());
  });

  test('damaged records fall back to safe values', () {
    final profile = ChildProfile.fromMap({'nickname': 4, 'level': 'college'});
    expect(profile.nickname, '');
    expect(profile.avatar, ChildProfile.avatars.first);
    expect(profile.level, LearningLevel.nursery);

    final progress = LearningProgress.fromMap({
      'stars': -3,
      'completions': {'a': 'x', 'b': 2},
      'activeDays': 'today',
    });
    expect(progress.stars, 0);
    expect(progress.completions, {'b': 2});
    expect(progress.activeDays, isEmpty);
  });
}
