/// Something to play with in the child's garden, bought with nothing but
/// learning: each arrives at a number of stars. Saved by name, so a name must
/// never change.
enum GardenToy {
  sunflower(1, '🌻'),
  butterfly(2, '🦋'),
  ball(4, '⚽'),
  balloon(6, '🎈'),
  rabbit(8, '🐇'),
  tree(10, '🌳'),
  hen(13, '🐔'),
  bicycle(16, '🚲'),
  parrot(19, '🦜'),
  mushroom(22, '🍄'),
  goat(26, '🐐'),
  present(30, '🎁'),
  cow(34, '🐄'),
  tent(38, '⛺'),
  peacock(43, '🦚'),
  train(48, '🚂'),
  elephant(54, '🐘'),
  rainbow(60, '🌈'),
  horse(67, '🐎'),
  house(74, '🏡'),
  rocket(82, '🚀'),
  unicorn(90, '🦄'),
  castle(100, '🏰'),
  crown(120, '👑');

  const GardenToy(this.stars, this.picture);

  final int stars;
  final String picture;

  static List<GardenToy> ownedWith(int stars) => [
    for (final toy in values)
      if (stars >= toy.stars) toy,
  ];

  /// The toy that star number [stars] brings, if any.
  static GardenToy? arrivingAt(int stars) =>
      values.where((toy) => toy.stars == stars).firstOrNull;

  /// What to look forward to, or null when every toy has arrived.
  static GardenToy? nextAfter(int stars) =>
      values.where((toy) => toy.stars > stars).firstOrNull;
}

/// Where a toy stands, as parts of the garden's width and height, so that it
/// keeps its place on a screen of another shape.
typedef Spot = ({double x, double y});

class Garden {
  const Garden([this.placed = const {}]);

  /// In the order they were put down; the last is in front.
  final Map<GardenToy, Spot> placed;

  Garden withToy(GardenToy toy, Spot spot) => Garden({
    for (final MapEntry(:key, :value) in placed.entries)
      if (key != toy) key: value,
    toy: (x: spot.x.clamp(0.06, 0.94), y: spot.y.clamp(0.08, 0.92)),
  });

  Garden without(GardenToy toy) => Garden({...placed}..remove(toy));

  Map<String, List<double>> toMap() => {
    for (final MapEntry(:key, :value) in placed.entries)
      key.name: [value.x, value.y],
  };

  /// Anything damaged is left out, and the rest still loads.
  factory Garden.fromMap(Map<dynamic, dynamic> map) {
    final names = GardenToy.values.asNameMap();
    return Garden({
      for (final MapEntry(:key, :value) in map.entries)
        if ((names[key], value) case (final toy?, [final num x, final num y])
            when x >= 0 && x <= 1 && y >= 0 && y <= 1)
          toy: (x: x.toDouble(), y: y.toDouble()),
    });
  }
}

abstract interface class GardenRepository {
  Garden load();
  Future<void> save(Garden garden);
}
