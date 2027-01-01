import '../../features/content/domain/learning_item.dart';
import '../../features/content/domain/learning_level.dart';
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
  String get card => _pick('पत्ती', 'Card');
  String get start => _pick('सुरु गरौँ', 'Start');
  String get next => _pick('अर्को', 'Next');
  String get back => _pick('पछाडि', 'Back');
  String get chooseFriend => _pick('साथी छान', 'Pick a friend');
  String get nickname =>
      _pick('बोलाउने नाम (नराखे पनि हुन्छ)', 'Nickname (optional)');
  String get chooseLevel => _pick('कक्षा छान', 'Pick a class');
  String get years => _pick('वर्ष', 'years');
  String get hello => _pick('नमस्ते', 'Hello');
  String get stars => _pick('तारा', 'stars');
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
  };
}
