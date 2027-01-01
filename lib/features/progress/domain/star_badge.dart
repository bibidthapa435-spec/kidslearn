/// A small surprise for collecting stars. It is worked out from the star count,
/// so nothing extra is saved and stars earned earlier count too.
enum StarBadge {
  sprout(5, '🌱'),
  flower(15, '🌸'),
  butterfly(30, '🦋'),
  rocket(60, '🚀'),
  rainbow(100, '🌈'),
  crown(200, '👑');

  const StarBadge(this.stars, this.picture);

  final int stars;
  final String picture;

  static List<StarBadge> earnedWith(int stars) => [
    for (final badge in values)
      if (stars >= badge.stars) badge,
  ];

  /// The badge that star number [stars] completes, if any.
  static StarBadge? unlockedAt(int stars) =>
      values.where((badge) => badge.stars == stars).firstOrNull;
}
