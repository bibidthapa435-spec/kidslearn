import '../domain/learning_item.dart';
import '../domain/learning_level.dart';
import 'number_names.dart';

/// All learning content. It is compiled into the app, so it works offline.
abstract final class Catalog {
  static final List<LearningSet> sets = [
    _english('a', LearningLevel.nursery, const [
      ('A', 'Apple', 'स्याउ', '🍎'),
      ('B', 'Ball', 'बल', '⚽'),
      ('C', 'Cat', 'बिरालो', '🐈'),
      ('D', 'Dog', 'कुकुर', '🐕'),
      ('E', 'Elephant', 'हात्ती', '🐘'),
      ('F', 'Fish', 'माछा', '🐟'),
      ('G', 'Grapes', 'अङ्गुर', '🍇'),
      ('H', 'House', 'घर', '🏠'),
      ('I', 'Ice cream', 'आइसक्रिम', '🍦'),
      ('J', 'Jacket', 'ज्याकेट', '🧥'),
    ]),
    _english('k', LearningLevel.lkg, const [
      ('K', 'Key', 'साँचो', '🔑'),
      ('L', 'Lion', 'सिंह', '🦁'),
      ('M', 'Monkey', 'बाँदर', '🐒'),
      ('N', 'Nose', 'नाक', '👃'),
      ('O', 'Orange', 'सुन्तला', '🍊'),
      ('P', 'Parrot', 'सुगा', '🦜'),
      ('Q', 'Queen', 'रानी', '👸'),
      ('R', 'Rabbit', 'खरायो', '🐇'),
    ]),
    _english('s', LearningLevel.lkg, const [
      ('S', 'Sun', 'सूर्य', '☀️'),
      ('T', 'Tree', 'रूख', '🌳'),
      ('U', 'Umbrella', 'छाता', '☂️'),
      ('V', 'Van', 'भ्यान', '🚐'),
      ('W', 'Watch', 'घडी', '⌚'),
      ('X', 'Box', 'बाकस', '📦'),
      ('Y', 'Yarn', 'ऊन', '🧶'),
      ('Z', 'Zebra', 'जेब्रा', '🦓'),
    ]),
    _nepali('vowels', LearningLevel.nursery, const [
      ('अ', 'अण्डा', 'Egg', '🥚'),
      ('आ', 'आँप', 'Mango', '🥭'),
      ('इ', 'इँटा', 'Brick', '🧱'),
      ('ई', 'ईश्वर', 'God', '🙏'),
      ('उ', 'उपहार', 'Gift', '🎁'),
      ('ऊ', 'ऊन', 'Wool', '🧶'),
      ('ऋ', 'ऋषि', 'Sage', '🧘'),
      ('ए', 'एक', 'One', '☝️'),
      ('ऐ', 'ऐना', 'Mirror', null),
      ('ओ', 'ओठ', 'Lips', '👄'),
      ('औ', 'औँठी', 'Ring', '💍'),
      ('अं', 'अंगुर', 'Grapes', '🍇'),
      ('अः', null, null, null),
    ]),
    _nepali('ka', LearningLevel.lkg, const [
      ('क', 'कलम', 'Pen', '🖊️'),
      ('ख', 'खरायो', 'Rabbit', '🐇'),
      ('ग', 'गमला', 'Flower pot', '🪴'),
      ('घ', 'घर', 'House', '🏠'),
      ('ङ', null, null, null),
      ('च', 'चरा', 'Bird', '🐦'),
      ('छ', 'छाता', 'Umbrella', '☂️'),
      ('ज', 'जहाज', 'Ship', '🚢'),
      ('झ', 'झोला', 'Bag', '🎒'),
      ('ञ', null, null, null),
    ]),
    _nepali('ta', LearningLevel.lkg, const [
      ('ट', 'टोपी', 'Cap', '🧢'),
      ('ठ', 'ठेला', 'Cart', '🛒'),
      ('ड', 'डाँडा', 'Hill', '⛰️'),
      ('ढ', 'ढोल', 'Drum', '🥁'),
      ('ण', null, null, null),
      ('त', 'तारा', 'Star', '⭐'),
      ('थ', 'थैली', 'Pouch', '👝'),
      ('द', 'दूध', 'Milk', '🥛'),
      ('ध', 'धारा', 'Water tap', '🚰'),
      ('न', 'नाक', 'Nose', '👃'),
    ]),
    _nepali('pa', LearningLevel.lkg, const [
      ('प', 'पुतली', 'Butterfly', '🦋'),
      ('फ', 'फूल', 'Flower', '🌸'),
      ('ब', 'बिरालो', 'Cat', '🐈'),
      ('भ', 'भालु', 'Bear', '🐻'),
      ('म', 'माछा', 'Fish', '🐟'),
      ('य', 'यन्त्र', 'Machine', '⚙️'),
      ('र', 'रूख', 'Tree', '🌳'),
      ('ल', 'लुगा', 'Clothes', '👕'),
      ('व', 'वन', 'Forest', '🌲'),
    ]),
    _nepali('sha', LearningLevel.lkg, const [
      ('श', 'शङ्ख', 'Conch shell', '🐚'),
      ('ष', null, null, null),
      ('स', 'सूर्य', 'Sun', '☀️'),
      ('ह', 'हात्ती', 'Elephant', '🐘'),
      ('क्ष', null, null, null),
      ('त्र', 'त्रिशूल', 'Trident', '🔱'),
      ('ज्ञ', 'ज्ञान', 'Knowledge', '📖'),
    ]),
    for (var start = 1; start <= 91; start += 10)
      LearningSet(
        id: 'numbers_$start',
        category: LearningCategory.numbers,
        minLevel: start <= 1
            ? LearningLevel.nursery
            : start <= 41
            ? LearningLevel.lkg
            : LearningLevel.ukg,
        items: [
          for (var n = start; n < start + 10; n++)
            LearningItem(
              id: 'number_$n',
              english: englishNumberName(n),
              nepali: nepaliNumberNames[n - 1],
              visual: NumberVisual(n),
              clip: 'number_$n',
            ),
        ],
      ),
    _colors('basic', LearningLevel.nursery, const [
      ('Red', 'रातो', 0xFFE53935),
      ('Blue', 'निलो', 0xFF1E73E8),
      ('Yellow', 'पहेँलो', 0xFFFFD600),
      ('Green', 'हरियो', 0xFF2EA043),
      ('Orange', 'सुन्तला रङ', 0xFFFF8A00),
      ('Pink', 'गुलाबी', 0xFFFF6FAE),
    ]),
    _colors('more', LearningLevel.lkg, const [
      ('Purple', 'बैजनी', 0xFF7B3FC4),
      ('Brown', 'खैरो', 0xFF7A4A21),
      ('Black', 'कालो', 0xFF1C1C1C),
      ('White', 'सेतो', 0xFFFFFFFF),
    ]),
    _shapes('basic', LearningLevel.nursery, const [
      ('Circle', 'गोलो', ShapeKind.circle),
      ('Square', 'वर्ग', ShapeKind.square),
      ('Triangle', 'त्रिभुज', ShapeKind.triangle),
      ('Rectangle', 'आयत', ShapeKind.rectangle),
      ('Star', 'तारा', ShapeKind.star),
      ('Heart', 'मुटु', ShapeKind.heart),
    ]),
    _shapes('more', LearningLevel.lkg, const [
      ('Oval', 'अण्डाकार', ShapeKind.oval),
      ('Diamond', 'समचतुर्भुज', ShapeKind.diamond),
      ('Pentagon', 'पञ्चभुज', ShapeKind.pentagon),
      ('Hexagon', 'षट्भुज', ShapeKind.hexagon),
    ]),
    _pictures(LearningCategory.animals, 'common', LearningLevel.nursery, const [
      ('Cat', 'बिरालो', '🐈'),
      ('Dog', 'कुकुर', '🐕'),
      ('Cow', 'गाई', '🐄'),
      ('Goat', 'बाख्रा', '🐐'),
      ('Elephant', 'हात्ती', '🐘'),
      ('Lion', 'सिंह', '🦁'),
      ('Tiger', 'बाघ', '🐅'),
      ('Monkey', 'बाँदर', '🐒'),
    ]),
    _pictures(LearningCategory.animals, 'more', LearningLevel.lkg, const [
      ('Horse', 'घोडा', '🐎'),
      ('Buffalo', 'भैँसी', '🐃'),
      ('Sheep', 'भेडा', '🐑'),
      ('Pig', 'सुँगुर', '🐖'),
      ('Rabbit', 'खरायो', '🐇'),
      ('Bear', 'भालु', '🐻'),
      ('Mouse', 'मुसो', '🐁'),
      ('Frog', 'भ्यागुतो', '🐸'),
      ('Deer', 'मृग', '🦌'),
      ('Snake', 'सर्प', '🐍'),
    ]),
    _pictures(LearningCategory.birds, 'common', LearningLevel.lkg, const [
      ('Hen', 'कुखुरा', '🐔'),
      ('Chick', 'चल्ला', '🐤'),
      ('Duck', 'हाँस', '🦆'),
      ('Parrot', 'सुगा', '🦜'),
      ('Peacock', 'मयूर', '🦚'),
      ('Pigeon', 'परेवा', '🕊️'),
      ('Owl', 'लाटोकोसेरो', '🦉'),
      ('Eagle', 'चिल', '🦅'),
    ]),
    _pictures(LearningCategory.fruits, 'common', LearningLevel.nursery, const [
      ('Apple', 'स्याउ', '🍎'),
      ('Banana', 'केरा', '🍌'),
      ('Mango', 'आँप', '🥭'),
      ('Orange', 'सुन्तला', '🍊'),
      ('Grapes', 'अङ्गुर', '🍇'),
      ('Watermelon', 'तरबुजा', '🍉'),
      ('Pineapple', 'भुइँकटहर', '🍍'),
    ]),
    _pictures(LearningCategory.fruits, 'more', LearningLevel.lkg, const [
      ('Pear', 'नासपाती', '🍐'),
      ('Peach', 'आरु', '🍑'),
      ('Lemon', 'कागती', '🍋'),
      ('Coconut', 'नरिवल', '🥥'),
      ('Strawberry', 'स्ट्रबेरी', '🍓'),
      ('Cherry', 'चेरी', '🍒'),
    ]),
    _pictures(LearningCategory.vegetables, 'common', LearningLevel.lkg, const [
      ('Potato', 'आलु', '🥔'),
      ('Tomato', 'गोलभेँडा', '🍅'),
      ('Carrot', 'गाजर', '🥕'),
      ('Corn', 'मकै', '🌽'),
      ('Cucumber', 'काँक्रो', '🥒'),
      ('Eggplant', 'भन्टा', '🍆'),
      ('Chilli', 'खुर्सानी', '🌶️'),
      ('Broccoli', 'ब्रोकाउली', '🥦'),
      ('Mushroom', 'च्याउ', '🍄'),
    ]),
    _pictures(LearningCategory.words, 'first', LearningLevel.lkg, const [
      ('House', 'घर', '🏠'),
      ('Tree', 'रूख', '🌳'),
      ('Flower', 'फूल', '🌸'),
      ('Sun', 'सूर्य', '☀️'),
      ('Moon', 'चन्द्रमा', '🌙'),
      ('Star', 'तारा', '⭐'),
      ('Book', 'किताब', '📕'),
      ('School', 'विद्यालय', '🏫'),
      ('Milk', 'दूध', '🥛'),
      ('Bus', 'बस', '🚌'),
    ]),
    _pictures(LearningCategory.words, 'more', LearningLevel.ukg, const [
      ('Mother', 'आमा', '👩'),
      ('Father', 'बुबा', '👨'),
      ('Hand', 'हात', '✋'),
      ('Eye', 'आँखा', '👁️'),
      ('Ear', 'कान', '👂'),
      ('Rain', 'वर्षा', '🌧️'),
      ('Mountain', 'हिमाल', '🏔️'),
      ('Rice', 'भात', '🍚'),
      ('Shoe', 'जुत्ता', '👟'),
    ]),
    _pictures(
      LearningCategory.vehicles,
      'common',
      LearningLevel.nursery,
      const [
        ('Car', 'कार', '🚗'),
        ('Bus', 'बस', '🚌'),
        ('Bicycle', 'साइकल', '🚲'),
        ('Train', 'रेल', '🚂'),
        ('Aeroplane', 'हवाईजहाज', '✈️'),
        ('Ship', 'पानीजहाज', '🚢'),
      ],
    ),
    _pictures(LearningCategory.vehicles, 'more', LearningLevel.lkg, const [
      ('Truck', 'ट्रक', '🚚'),
      ('Tractor', 'ट्र्याक्टर', '🚜'),
      ('Motorcycle', 'मोटरसाइकल', '🏍️'),
      ('Helicopter', 'हेलिकप्टर', '🚁'),
      ('Ambulance', 'एम्बुलेन्स', '🚑'),
      ('Fire engine', 'दमकल', '🚒'),
    ]),
    _pictures(LearningCategory.body, 'common', LearningLevel.nursery, const [
      ('Eye', 'आँखा', '👁️'),
      ('Ear', 'कान', '👂'),
      ('Nose', 'नाक', '👃'),
      ('Lips', 'ओठ', '👄'),
      ('Hand', 'हात', '✋'),
      ('Foot', 'खुट्टा', '🦶'),
      ('Tooth', 'दाँत', '🦷'),
      ('Tongue', 'जिब्रो', '👅'),
    ]),
    _pictures(LearningCategory.nature, 'common', LearningLevel.nursery, const [
      ('Sun', 'सूर्य', '☀️'),
      ('Moon', 'चन्द्रमा', '🌙'),
      ('Star', 'तारा', '⭐'),
      ('Cloud', 'बादल', '☁️'),
      ('Tree', 'रूख', '🌳'),
      ('Flower', 'फूल', '🌸'),
    ]),
    _pictures(LearningCategory.nature, 'more', LearningLevel.lkg, const [
      ('Rain', 'वर्षा', '🌧️'),
      ('Rainbow', 'इन्द्रेणी', '🌈'),
      ('Mountain', 'हिमाल', '🏔️'),
      ('Snow', 'हिउँ', '❄️'),
      ('Fire', 'आगो', '🔥'),
      ('Leaf', 'पात', '🍃'),
    ]),
  ];

  static List<LearningSet> setsFor(
    LearningCategory category,
    LearningLevel level,
  ) => [
    for (final set in sets)
      if (set.category == category && level.includes(set.minLevel)) set,
  ];

  static List<LearningCategory> categoriesFor(LearningLevel level) => [
    for (final category in LearningCategory.values)
      if (setsFor(category, level).isNotEmpty) category,
  ];

  static LearningSet _english(
    String id,
    LearningLevel level,
    List<(String, String, String, String)> rows,
  ) => LearningSet(
    id: 'english_$id',
    category: LearningCategory.englishLetters,
    minLevel: level,
    items: [
      for (final (letter, english, nepali, emoji) in rows)
        LearningItem(
          id: 'english_$letter',
          english: english,
          nepali: nepali,
          visual: LetterVisual(letter, EmojiVisual(emoji)),
          spokenEnglish: '$letter for $english',
          clip: 'english_${letter.toLowerCase()}',
        ),
    ],
  );

  /// Letters that start no common child's word show and say just themselves.
  static LearningSet _nepali(
    String id,
    LearningLevel level,
    List<(String, String?, String?, String?)> rows,
  ) => LearningSet(
    id: 'nepali_$id',
    category: LearningCategory.nepaliLetters,
    minLevel: level,
    items: [
      for (final (i, (letter, nepali, english, emoji)) in rows.indexed)
        LearningItem(
          id: 'nepali_$letter',
          english: english ?? '',
          nepali: nepali ?? letter,
          visual: LetterVisual(
            letter,
            emoji == null ? null : EmojiVisual(emoji),
          ),
          spokenNepali: nepali == null ? letter : '$letter, बाट $nepali',
          // Files cannot be named in Nepali everywhere, so they are numbered.
          clip: 'nepali_${id}_${i + 1}',
        ),
    ],
  );

  static LearningSet _colors(
    String id,
    LearningLevel level,
    List<(String, String, int)> rows,
  ) => _simple(LearningCategory.colors, id, level, [
    for (final (english, nepali, argb) in rows)
      (english, nepali, ColorVisual(argb)),
  ]);

  static LearningSet _shapes(
    String id,
    LearningLevel level,
    List<(String, String, ShapeKind)> rows,
  ) => _simple(LearningCategory.shapes, id, level, [
    for (final (english, nepali, shape) in rows)
      (english, nepali, ShapeVisual(shape)),
  ]);

  static LearningSet _pictures(
    LearningCategory category,
    String id,
    LearningLevel level,
    List<(String, String, String)> rows,
  ) => _simple(category, id, level, [
    for (final (english, nepali, emoji) in rows)
      (english, nepali, EmojiVisual(emoji)),
  ]);

  static String _fileName(String english) =>
      english.toLowerCase().replaceAll(' ', '_');

  static LearningSet _simple(
    LearningCategory category,
    String id,
    LearningLevel level,
    List<(String, String, ItemVisual)> rows,
  ) => LearningSet(
    id: '${category.name}_$id',
    category: category,
    minLevel: level,
    items: [
      for (final (english, nepali, visual) in rows)
        LearningItem(
          id: '${category.name}_${english.toLowerCase()}',
          english: english,
          nepali: nepali,
          visual: visual,
          clip: '${category.name}_${_fileName(english)}',
          animal: switch (category) {
            LearningCategory.animals ||
            LearningCategory.birds => _fileName(english),
            _ => null,
          },
        ),
    ],
  );
}
