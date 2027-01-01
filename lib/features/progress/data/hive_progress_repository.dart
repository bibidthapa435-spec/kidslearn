import 'package:hive_ce/hive.dart';

import '../domain/learning_progress.dart';

class HiveProgressRepository implements ProgressRepository {
  HiveProgressRepository(this._box);

  static const _key = 'progress';
  final Box<dynamic> _box;

  @override
  LearningProgress load() {
    final value = _box.get(_key);
    return value is Map
        ? LearningProgress.fromMap(value)
        : const LearningProgress();
  }

  @override
  Future<void> save(LearningProgress progress) =>
      _box.put(_key, progress.toMap());
}
