import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/strings.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/menu_widgets.dart';
import '../../activities/domain/montessori_activity.dart';
import '../../activities/presentation/montessori_options.dart';
import '../../content/data/catalog.dart';
import '../../content/domain/learning_item.dart';
import '../../content/domain/learning_level.dart';
import '../../games/presentation/game_options.dart';
import '../../garden/presentation/garden_screen.dart';
import '../../learning/presentation/category_screen.dart';
import '../../quiz/presentation/phonics_options.dart';
import '../../songs/domain/songs.dart';
import '../../songs/presentation/song_screen.dart';
import '../../tracing/presentation/drawing_options.dart';

/// The tiles on Home, in the order they appear.
enum HomeSection {
  englishLetters,
  nepaliLetters,
  numbers,
  shapesColors,
  animalsBirds,
  fruitsVegetables,
  myWorld,
  garden,
  phonics,
  songs,
  drawing,
  games,
  sorting,
  matching,
  patterns,
  puzzles,
  maths,
}

extension HomeSectionDetails on HomeSection {
  /// Picture cards come under "Learn", and everything to do under "Play".
  bool get isLearning => _categories.isNotEmpty;

  /// Set for the Montessori tiles.
  ActivityGroup? get _group => switch (this) {
    HomeSection.sorting => ActivityGroup.sorting,
    HomeSection.matching => ActivityGroup.matching,
    HomeSection.patterns => ActivityGroup.patterns,
    HomeSection.puzzles => ActivityGroup.puzzles,
    HomeSection.maths => ActivityGroup.maths,
    _ => null,
  };

  String label(Strings strings) => switch (this) {
    HomeSection.englishLetters => strings.category(
      LearningCategory.englishLetters,
    ),
    HomeSection.nepaliLetters => strings.category(
      LearningCategory.nepaliLetters,
    ),
    HomeSection.numbers => strings.category(LearningCategory.numbers),
    HomeSection.shapesColors => strings.shapesAndColors,
    HomeSection.animalsBirds => strings.animalsAndBirds,
    HomeSection.fruitsVegetables => strings.fruitsAndVegetables,
    HomeSection.myWorld => strings.myWorld,
    HomeSection.garden => strings.garden,
    HomeSection.phonics => strings.phonics,
    HomeSection.songs => strings.songs,
    HomeSection.drawing => strings.drawing,
    HomeSection.games => strings.games,
    HomeSection.sorting ||
    HomeSection.matching ||
    HomeSection.patterns ||
    HomeSection.puzzles ||
    HomeSection.maths => strings.group(_group!),
  };

  String get picture => switch (this) {
    HomeSection.englishLetters => '🔤',
    HomeSection.nepaliLetters => 'कख',
    HomeSection.numbers => '🔢',
    HomeSection.shapesColors => '🎨',
    HomeSection.animalsBirds => '🐘',
    HomeSection.fruitsVegetables => '🍎',
    HomeSection.myWorld => '🌍',
    HomeSection.garden => '🏡',
    HomeSection.phonics => '👂',
    HomeSection.songs => '🎵',
    HomeSection.drawing => '🖍️',
    HomeSection.games => '🧩',
    HomeSection.sorting => '🧺',
    HomeSection.matching => '🧦',
    HomeSection.patterns => '🔴🔵',
    HomeSection.puzzles => '🖼️',
    HomeSection.maths => '🧮',
  };

  Color get color => switch (this) {
    HomeSection.englishLetters => AppColors.category(
      LearningCategory.englishLetters,
    ),
    HomeSection.nepaliLetters => AppColors.category(
      LearningCategory.nepaliLetters,
    ),
    HomeSection.numbers => AppColors.category(LearningCategory.numbers),
    HomeSection.shapesColors => AppColors.category(LearningCategory.colors),
    HomeSection.animalsBirds => AppColors.category(LearningCategory.animals),
    HomeSection.fruitsVegetables => AppColors.category(
      LearningCategory.vegetables,
    ),
    HomeSection.myWorld => AppColors.category(LearningCategory.vehicles),
    HomeSection.garden => gardenColor,
    HomeSection.phonics => AppColors.category(LearningCategory.words),
    HomeSection.songs => const Color(0xFFB0348C),
    HomeSection.drawing => AppColors.category(LearningCategory.birds),
    HomeSection.games => AppColors.category(LearningCategory.fruits),
    HomeSection.sorting ||
    HomeSection.matching ||
    HomeSection.patterns ||
    HomeSection.puzzles ||
    HomeSection.maths => AppColors.group(_group!),
  };

  /// A brighter colour than inside the section, for the tiles on Home.
  Color get tileColor => switch (this) {
    HomeSection.englishLetters => const Color(0xFFF57C1F),
    HomeSection.nepaliLetters => const Color(0xFFEC3F8C),
    HomeSection.numbers => const Color(0xFF2F6FE8),
    HomeSection.shapesColors => const Color(0xFF8A4FE8),
    HomeSection.animalsBirds => const Color(0xFF6FA51F),
    HomeSection.fruitsVegetables => const Color(0xFFEA3F52),
    HomeSection.myWorld => const Color(0xFF0E93B8),
    HomeSection.maths => const Color(0xFF5BA51C),
    HomeSection.phonics => const Color(0xFF8A4FE8),
    HomeSection.songs => const Color(0xFFD43FA6),
    HomeSection.drawing => const Color(0xFF0E93B8),
    HomeSection.garden => const Color(0xFF2E9E5B),
    HomeSection.games => const Color(0xFFEA3F52),
    HomeSection.sorting => const Color(0xFF0E93B8),
    HomeSection.matching => const Color(0xFFEC3F8C),
    HomeSection.patterns => const Color(0xFF5B5BE0),
    HomeSection.puzzles => const Color(0xFF2F6FE8),
  };

  /// Its picture in `assets/images/home/`. Null where it is written instead:
  /// the Nepali letter and the numbers.
  String? get art => switch (this) {
    HomeSection.englishLetters => 'blocks',
    HomeSection.nepaliLetters => null,
    HomeSection.numbers => null,
    HomeSection.shapesColors => 'palette',
    HomeSection.animalsBirds => 'elephant',
    HomeSection.fruitsVegetables => 'apple',
    HomeSection.myWorld => 'globe',
    HomeSection.garden => 'garden',
    HomeSection.phonics => 'megaphone',
    HomeSection.songs => 'songs',
    HomeSection.drawing => 'pencil',
    HomeSection.games => 'games',
    HomeSection.sorting => 'sorting',
    HomeSection.matching => 'matching',
    HomeSection.patterns => 'patterns',
    HomeSection.puzzles => 'puzzles',
    HomeSection.maths => 'board',
  };

  /// Its place on Home: these three open the Play tiles.
  int get place => switch (this) {
    HomeSection.maths => -3,
    HomeSection.phonics => -2,
    HomeSection.drawing => -1,
    _ => index,
  };

  List<LearningCategory> get _categories => switch (this) {
    HomeSection.englishLetters => [LearningCategory.englishLetters],
    HomeSection.nepaliLetters => [LearningCategory.nepaliLetters],
    HomeSection.numbers => [LearningCategory.numbers],
    HomeSection.shapesColors => [
      LearningCategory.shapes,
      LearningCategory.colors,
    ],
    HomeSection.animalsBirds => [
      LearningCategory.animals,
      LearningCategory.birds,
    ],
    HomeSection.fruitsVegetables => [
      LearningCategory.fruits,
      LearningCategory.vegetables,
    ],
    HomeSection.myWorld => [
      LearningCategory.vehicles,
      LearningCategory.body,
      LearningCategory.nature,
    ],
    _ => const [],
  };

  /// What this section offers a child at [level]. Empty hides the tile.
  List<MenuOption> options(LearningLevel level, Strings strings) => [
    if (this == HomeSection.garden)
      MenuOption(
        key: const ValueKey('garden'),
        label: strings.garden,
        picture: picture,
        color: color,
        builder: (_) => const GardenScreen(),
      ),
    if (this == HomeSection.phonics) ...phonicsOptions(level, strings),
    if (this == HomeSection.songs)
      for (final song in songs)
        MenuOption(
          key: ValueKey('song_${song.id}'),
          label: song.title,
          picture: song.picture,
          color: color,
          builder: (_) => SongScreen(song: song, color: color),
        ),
    if (this == HomeSection.drawing) ...drawingOptions(level, strings),
    if (this == HomeSection.games) ...gameOptions(level, strings),
    if (_group case final group?) ...montessoriOptions(group, level, strings),
    for (final category in _categories)
      if (Catalog.setsFor(category, level).isNotEmpty)
        MenuOption(
          key: ValueKey(category),
          label: strings.category(category),
          picture: categoryPicture(category),
          color: AppColors.category(category),
          builder: (_) => categoryDestination(category, level),
        ),
  ];
}
