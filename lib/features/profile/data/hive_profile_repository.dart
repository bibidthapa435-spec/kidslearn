import 'package:hive_ce/hive.dart';

import '../domain/child_profile.dart';

class HiveProfileRepository implements ProfileRepository {
  HiveProfileRepository(this._box);

  static const _key = 'child';
  final Box<dynamic> _box;

  @override
  ChildProfile? load() {
    final value = _box.get(_key);
    return value is Map ? ChildProfile.fromMap(value) : null;
  }

  @override
  Future<void> save(ChildProfile profile) => _box.put(_key, profile.toMap());
}
