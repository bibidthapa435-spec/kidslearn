import 'package:hive_ce/hive.dart';

import '../domain/garden.dart';

class HiveGardenRepository implements GardenRepository {
  HiveGardenRepository(this._box);

  static const _key = 'toys';
  final Box<dynamic> _box;

  @override
  Garden load() {
    final value = _box.get(_key);
    return value is Map ? Garden.fromMap(value) : const Garden();
  }

  @override
  Future<void> save(Garden garden) => _box.put(_key, garden.toMap());
}
