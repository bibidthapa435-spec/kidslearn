import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/clock.dart';
import '../../../core/storage/save_safely.dart';
import '../domain/learning_progress.dart';
import '../domain/star_badge.dart';

final progressRepositoryProvider = Provider<ProgressRepository>(
  (ref) => throw UnimplementedError('Overridden at start-up'),
);

final progressProvider = NotifierProvider<ProgressNotifier, LearningProgress>(
  ProgressNotifier.new,
);

class ProgressNotifier extends Notifier<LearningProgress> {
  @override
  LearningProgress build() => ref.watch(progressRepositoryProvider).load();

  Future<void> completeSet(String setId) {
    final next = state.withCompleted(setId, ref.read(clockProvider)());
    return _update(next);
  }

  /// Clears stars and history. The child's profile and settings stay.
  Future<void> reset() => _update(const LearningProgress());

  Future<void> _update(LearningProgress next) {
    state = next;
    return saveSafely(() => ref.read(progressRepositoryProvider).save(next));
  }
}

/// The badge that the newest star completed, if it did.
final newBadgeProvider = Provider<StarBadge?>(
  (ref) =>
      StarBadge.unlockedAt(ref.watch(progressProvider.select((p) => p.stars))),
);
