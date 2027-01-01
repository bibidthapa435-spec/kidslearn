import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/save_safely.dart';
import '../domain/learning_progress.dart';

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
    final next = state.withCompleted(setId, DateTime.now());
    state = next;
    return saveSafely(() => ref.read(progressRepositoryProvider).save(next));
  }
}
