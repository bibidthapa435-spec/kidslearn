import '../../content/data/catalog.dart';
import '../../content/data/number_names.dart';
import '../domain/activity_content.dart';
import '../domain/face.dart';

/// Extra pictures for the Montessori activities. The rest comes from
/// [Catalog], so children meet words they already know.
final montessoriContent = ActivityContent(
  sets: Catalog.sets,
  coloredObjects: const {
    'colors_red': [
      (Say('स्याउ', 'Apple'), '🍎'),
      (Say('स्ट्रबेरी', 'Strawberry'), '🍓'),
      (Say('गोलभेँडा', 'Tomato'), '🍅'),
    ],
    'colors_blue': [
      (Say('पाइन्ट', 'Jeans'), '👖'),
      (Say('पानीको थोपा', 'Water drop'), '💧'),
      (Say('निलो मुटु', 'Blue heart'), '💙'),
    ],
    'colors_yellow': [
      (Say('केरा', 'Banana'), '🍌'),
      (Say('कागती', 'Lemon'), '🍋'),
      (Say('तारा', 'Star'), '⭐'),
    ],
    'colors_green': [
      (Say('काँक्रो', 'Cucumber'), '🥒'),
      (Say('ब्रोकाउली', 'Broccoli'), '🥦'),
      (Say('रूख', 'Tree'), '🌳'),
    ],
  },
  shadows: const [
    'animals_elephant',
    'animals_rabbit',
    'animals_snake',
    'animals_horse',
    'birds_duck',
    'birds_eagle',
    'fruits_banana',
    'fruits_pineapple',
    'fruits_cherry',
    'vegetables_carrot',
    'words_house',
    'words_star',
    'words_moon',
    'words_shoe',
  ],
  homes: const [
    AnimalHome(Say('चरा', 'Bird'), '🐦', Say('गुँड', 'Nest'), HomeKind.nest),
    AnimalHome(
      Say('कुकुर', 'Dog'),
      '🐕',
      Say('कुकुरको खोर', 'Kennel'),
      HomeKind.kennel,
    ),
    AnimalHome(
      Say('गाई', 'Cow'),
      '🐄',
      Say('गोठ', 'Cowshed'),
      HomeKind.cowshed,
    ),
    AnimalHome(Say('मौरी', 'Bee'), '🐝', Say('घार', 'Hive'), HomeKind.hive),
    AnimalHome(Say('सिंह', 'Lion'), '🦁', Say('गुफा', 'Den'), HomeKind.den),
    AnimalHome(Say('माछा', 'Fish'), '🐟', Say('पोखरी', 'Pond'), HomeKind.pond),
    AnimalHome(
      Say('माकुरो', 'Spider'),
      '🕷️',
      Say('जालो', 'Web'),
      HomeKind.web,
    ),
  ],
  scenes: const [
    'words_house',
    'words_tree',
    'words_flower',
    'words_bus',
    'words_school',
    'words_book',
  ],
  numberName: (n) => Say(nepaliNumberNames[n - 1], englishNumberName(n)),
);
