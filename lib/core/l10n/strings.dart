import '../../features/activities/domain/montessori_activity.dart';
import '../../features/content/domain/learning_item.dart';
import '../../features/content/domain/learning_level.dart';
import '../../features/games/domain/tunes.dart';
import '../../features/settings/domain/app_settings.dart';

/// The few interface strings. Children's screens lean on pictures instead.
class Strings {
  const Strings(this.language);

  final AppLanguage language;

  String _pick(String nepali, String english) =>
      language == AppLanguage.nepali ? nepali : english;

  String get appName => _pick('सानो साथी', 'Sano Sathi');
  String get shapesAndColors => _pick('आकार र रङ', 'Shapes & Colours');
  String get animalsAndBirds => _pick('जनावर र चरा', 'Animals & Birds');
  String get fruitsAndVegetables => _pick('फलफूल र तरकारी', 'Fruits & Veg');
  String get myWorld => _pick('मेरो संसार', 'My World');
  String get phonics => _pick('उच्चारण', 'Phonics');
  String get listen => _pick('सुन', 'Listen');
  String get tryAgain => _pick('फेरि प्रयास गर!', 'Try again!');
  String get drawing => _pick('चित्र र लेखाइ', 'Draw & Trace');
  String get freeDrawing => _pick('चित्र बनाऊ', 'Draw');
  String get eraser => _pick('मेटाउने', 'Eraser');
  String get undo => _pick('एक पटक पछाडि', 'Undo');
  String get clear => _pick('सबै मेटाऊ', 'Clear');
  String get previous => _pick('अघिल्लो', 'Previous');
  String get games => _pick('खेल', 'Games');
  String get findIt => _pick('खोज', 'Find It');
  String get memoryMatch => _pick('जोडी मिलाऊ', 'Memory Match');
  String get balloons => _pick('बेलुन फुटाऊ', 'Balloon Pop');
  String get buildWord => _pick('शब्द बनाऊ', 'Build a Word');
  String get xylophone => _pick('बाजा बजाऊ', 'Xylophone');
  String get garden => _pick('मेरो बगैँचा', 'My Garden');
  String get newToy => _pick('नयाँ खेलौना!', 'New toy!');

  /// The bars of the xylophone, from the lowest.
  List<String> get noteNames => language == AppLanguage.nepali
      ? const ['सा', 'रे', 'ग', 'म', 'प', 'ध', 'नि', 'सा']
      : const ['Do', 'Re', 'Mi', 'Fa', 'So', 'La', 'Ti', 'Do'];

  /// Null is free play.
  String tune(Tune? tune) => switch (tune) {
    null => _pick('आफैँ बजाऊ', 'Free play'),
    Tune.twinkle => 'Twinkle, Twinkle, Little Star',
    Tune.lamb => 'Mary Had a Little Lamb',
    Tune.joy => 'Ode to Joy',
  };
  String get card => _pick('पत्ती', 'Card');
  String get start => _pick('सुरु गरौँ', 'Start');
  String get next => _pick('अर्को', 'Next');
  String get back => _pick('पछाडि', 'Back');
  String get myProgress => _pick('मेरो प्रगति', 'My Progress');
  String get rewards => _pick('पुरस्कार', 'Rewards');
  String get settings => _pick('सेटिङ', 'Settings');
  String get parentZone => _pick('अभिभावक', 'Parent Zone');
  String get viewAll => _pick('सबै हेर', 'View All');
  String get letsLearn =>
      _pick('आज केही नयाँ सिकौँ!', 'Let’s learn something new today!');
  String get today => _pick('आज', 'today');
  String get daysInARow => _pick('दिन लगातार', 'days in a row');
  String get songs => _pick('गीत', 'Songs');
  String get sing => _pick('गाऔँ', 'Sing');
  String get home => _pick('होम', 'Home');

  /// The heading of a lesson.
  String learnCategory(LearningCategory category) => switch (category) {
    LearningCategory.englishLetters => _pick(
      'अंग्रेजी वर्णमाला सिकौँ',
      'Learn English Alphabet',
    ),
    LearningCategory.nepaliLetters => _pick(
      'नेपाली वर्णमाला सिकौँ',
      'Learn Nepali Alphabet',
    ),
    _ => _pick(
      '${this.category(category)} सिकौँ',
      'Learn ${this.category(category)}',
    ),
  };
  String get chooseFriend => _pick('साथी छान', 'Pick a friend');
  String get nickname =>
      _pick('बोलाउने नाम (नराखे पनि हुन्छ)', 'Nickname (optional)');
  String get chooseLevel => _pick('कक्षा छान', 'Pick a class');
  String get years => _pick('वर्ष', 'years');
  String get hello => _pick('नमस्ते', 'Hello');
  String get stars => _pick('तारा', 'stars');

  /// Said aloud when something is finished, a different one each time.
  List<String> get praises => language == AppLanguage.nepali
      ? const [
          'स्याबास! एकदम राम्रो!',
          'वाह! कति राम्रो!',
          'क्या राम्रो! स्याबास!',
        ]
      : const ['Yay! Great job!', 'Wow! You did it!', 'Hooray! Well done!'];

  /// Lets a parent hear the voice.
  String get voiceSample =>
      _pick('नमस्ते! स्याउ, केरा, आँप।', 'Hello! Apple, banana, mango.');
  String get playNext => _pick('अब यो खेलौँ!', 'Play next!');
  String get todaysStars => _pick('आजका तारा', "Today's stars");
  String get playAll => _pick('सबै सुन', 'Listen to all');
  String get stopPlaying => _pick('रोक', 'Stop');
  String get learnHeading => _pick('सिकौँ', 'Learn');
  String get playHeading => _pick('खेलौँ', 'Play');
  String get newBadge => _pick('नयाँ ब्याज!', 'New badge!');
  String get badges => _pick('ब्याज', 'badges');
  String get greatJob => _pick('एकदम राम्रो!', 'Great job!');
  String get again => _pick('फेरि', 'Again');
  String get done => _pick('सकियो', 'Done');
  String get muteSound => _pick('आवाज बन्द', 'Turn sound off');
  String get unmuteSound => _pick('आवाज खोल', 'Turn sound on');
  String get soundIsOff =>
      _pick('आवाज बन्द छ। माथि थिच।', 'Sound is off. Tap above.');
  String noVoice(AppLanguage voice) => voice == AppLanguage.nepali
      ? _pick('यो फोनमा नेपाली आवाज छैन', 'This phone has no Nepali voice')
      : _pick('यो फोनमा अंग्रेजी आवाज छैन', 'This phone has no English voice');
  String get parentArea => _pick('अभिभावक', 'Parents');
  String get breakTime =>
      _pick('अब एकछिन आराम गरौँ!', 'Time for a little rest!');
  String get holdToContinue =>
      _pick('अभिभावक: ३ सेकेन्ड थिच्नुहोस्', 'Parents: hold for 3 seconds');
  String get switchLanguage => _pick('English', 'नेपाली');

  String level(LearningLevel level) => switch (level) {
    LearningLevel.nursery => _pick('नर्सरी', 'Nursery'),
    LearningLevel.lkg => _pick('एलकेजी', 'LKG'),
    LearningLevel.ukg => _pick('युकेजी', 'UKG'),
  };

  String ages(LearningLevel level) => switch (level) {
    LearningLevel.nursery => '${_pick('२–४', '2–4')} $years',
    LearningLevel.lkg => '${_pick('४–५', '4–5')} $years',
    LearningLevel.ukg => '${_pick('५–६', '5–6')} $years',
  };

  String category(LearningCategory category) => switch (category) {
    LearningCategory.englishLetters => 'ABC',
    LearningCategory.nepaliLetters => 'कखग',
    LearningCategory.numbers => _pick('अङ्क', 'Numbers'),
    LearningCategory.colors => _pick('रङ', 'Colours'),
    LearningCategory.shapes => _pick('आकार', 'Shapes'),
    LearningCategory.animals => _pick('जनावर', 'Animals'),
    LearningCategory.birds => _pick('चरा', 'Birds'),
    LearningCategory.fruits => _pick('फलफूल', 'Fruits'),
    LearningCategory.vegetables => _pick('तरकारी', 'Vegetables'),
    LearningCategory.words => _pick('शब्द', 'Words'),
    LearningCategory.vehicles => _pick('सवारी साधन', 'Vehicles'),
    LearningCategory.body => _pick('मेरो शरीर', 'My Body'),
    LearningCategory.nature => _pick('प्रकृति', 'Nature'),
  };

  String group(ActivityGroup group) => switch (group) {
    ActivityGroup.sorting => _pick('छुट्याऊ', 'Sorting'),
    ActivityGroup.matching => _pick('मिलाऊ', 'Matching'),
    ActivityGroup.patterns => _pick('ढाँचा', 'Patterns'),
    ActivityGroup.puzzles => _pick('पजल', 'Puzzles'),
    ActivityGroup.maths => _pick('गणित', 'Maths'),
  };

  String montessori(MontessoriActivity activity) => switch (activity) {
    MontessoriActivity.sortColor ||
    MontessoriActivity.patternColor => category(LearningCategory.colors),
    MontessoriActivity.sortShape ||
    MontessoriActivity.patternShape ||
    MontessoriActivity.puzzleShape => category(LearningCategory.shapes),
    MontessoriActivity.sortSize => _pick('ठूलो र सानो', 'Big & Small'),
    MontessoriActivity.sortKind => _pick('समूह', 'Groups'),
    MontessoriActivity.matchSame => _pick('उस्तै', 'Same'),
    MontessoriActivity.matchShadow => _pick('छाया', 'Shadows'),
    MontessoriActivity.matchHome => _pick('जनावरको घर', 'Animal Homes'),
    MontessoriActivity.matchEnglish => category(
      LearningCategory.englishLetters,
    ),
    MontessoriActivity.matchNepali => category(LearningCategory.nepaliLetters),
    MontessoriActivity.matchQuantity => _pick('कति वटा', 'How Many'),
    MontessoriActivity.patternObject => category(LearningCategory.fruits),
    MontessoriActivity.puzzlePicture => _pick('चित्र', 'Pictures'),
    MontessoriActivity.puzzleAnimal => category(LearningCategory.animals),
    MontessoriActivity.mathsCount => _pick('गन', 'Counting'),
    MontessoriActivity.mathsNumber => _pick('अङ्क खोज', 'Find Numbers'),
    MontessoriActivity.mathsAdd => _pick('जोड', 'Adding'),
    MontessoriActivity.mathsSubtract => _pick('घटाऊ', 'Taking Away'),
    MontessoriActivity.mathsCompare => _pick('बढी र कम', 'More or Less'),
  };
}
