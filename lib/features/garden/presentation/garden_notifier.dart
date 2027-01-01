import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/storage/save_safely.dart';
import '../../progress/presentation/progress_notifier.dart';
import '../domain/garden.dart';

final gardenRepositoryProvider = Provider<GardenRepository>(
  (ref) => throw UnimplementedError('Overridden at start-up'),
);

final gardenProvider = NotifierProvider<GardenNotifier, Garden>(
  GardenNotifier.new,
);

class GardenNotifier extends Notifier<Garden> {
  @override
  Garden build() => ref.watch(gardenRepositoryProvider).load();

  Future<void> put(GardenToy toy, Spot spot) =>
      _update(state.withToy(toy, spot));

  Future<void> takeBack(GardenToy toy) => _update(state.without(toy));

  Future<void> _update(Garden next) {
    state = next;
    return saveSafely(() => ref.read(gardenRepositoryProvider).save(next));
  }
}

/// The toy that the newest star brought, if it did.
final newToyProvider = Provider<GardenToy?>(
  (ref) =>
      GardenToy.arrivingAt(ref.watch(progressProvider.select((p) => p.stars))),
);
