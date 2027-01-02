import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/clock.dart';
import '../../../core/services/sound_effect.dart';
import '../../garden/presentation/garden_notifier.dart';
import '../../settings/presentation/settings_notifier.dart';
import 'progress_notifier.dart';

/// What the newest star brought with it, in the order it is heard. Read it just
/// after an activity is saved.
final rewardSoundsProvider = Provider.autoDispose<List<SoundEffect>>((ref) {
  final progress = ref.watch(progressProvider);
  final today = ref.watch(clockProvider)();
  final done = progress.doneOn(today);
  final goal = ref.watch(settingsProvider.select((s) => s.dailyGoal));
  return [
    ref.watch(newBadgeProvider) == null ? SoundEffect.star : SoundEffect.badge,
    if (ref.watch(newToyProvider) != null) SoundEffect.unlock,
    // The first star of a day that follows another.
    if (done == 1 && progress.streakOn(today) > 1) SoundEffect.streak,
    if (done == goal) SoundEffect.goal,
  ];
});
