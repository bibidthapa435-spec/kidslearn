import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/l10n/strings.dart';
import '../../../core/l10n/strings_provider.dart';
import '../../../core/services/audio_output.dart';
import '../../activities/domain/montessori_activity.dart';
import '../../content/data/number_names.dart';
import '../../content/domain/learning_item.dart';
import '../../progress/domain/activity.dart';
import '../../settings/domain/app_settings.dart';
import '../../tracing/presentation/glyph.dart';

final parentStringsProvider = Provider<ParentStrings>(
  (ref) => ParentStrings(ref.watch(stringsProvider)),
);

/// Wording for the parent area. Written to adults, so it is polite and fuller
/// than the children's [Strings], which it reuses for shared names.
class ParentStrings {
  const ParentStrings(this.child);

  final Strings child;

  bool get _nepali => child.language == AppLanguage.nepali;
  String _pick(String nepali, String english) => _nepali ? nepali : english;

  String number(int n) => _nepali ? nepaliDigits(n) : '$n';

  String get title => _pick('अभिभावक कक्ष', 'Parent area');
  String get gateIntro => _pick(
    'यो भाग अभिभावकका लागि हो। उत्तर लेख्नुहोस्।',
    'This part is for parents. Type the answer.',
  );
  String get gateWrong => _pick('मिलेन। नयाँ प्रश्न:', 'Not quite. Try this:');
  String get deleteDigit => _pick('मेटाउनुहोस्', 'Delete');

  String get noName => _pick('तपाईंको बच्चा', 'Your child');
  String get stars => _pick('तारा', 'Stars');
  String get completed => _pick('सकिएका गतिविधि', 'Activities done');
  String get activeDays => _pick('सिकेका दिन', 'Learning days');
  String get today => _pick('आजको लक्ष्य', "Today's goal");
  String get thisWeek => _pick('पछिल्लो ७ दिन', 'Last 7 days');
  String get bySubject => _pick('विषय अनुसार प्रगति', 'Progress by subject');
  String get byClass => _pick('कक्षा अनुसार प्रगति', 'Progress by class');
  String get byClassHint =>
      _pick('हरेक कक्षामा थपिने गतिविधि', 'Activities each class adds');
  String get recent => _pick('भर्खरका गतिविधि', 'Recent activities');
  String get seeAll => _pick('सबै हेर्नुहोस्', 'See all');
  String get history => _pick('गतिविधि इतिहास', 'Activity history');
  String get nothingYet => _pick(
    'अहिलेसम्म कुनै गतिविधि सकिएको छैन।',
    'No activities finished yet.',
  );
  String get earlier => _pick('पहिलेका', 'Earlier');
  String get noDate => _pick('मिति राखिएको छैन', 'Date not recorded');
  String get done => _pick('सकियो', 'Completed');
  String get notYet => _pick('बाँकी', 'Not yet');

  String get settings => _pick('सेटिङ', 'Settings');
  String get languageLabel => _pick('भाषा', 'Language');
  String get sound => _pick('आवाज', 'Sound');
  String get soundHint =>
      _pick('बोली, ध्वनि प्रभाव र सङ्गीत', 'Voice, sound effects and music');
  String get masterVolume => _pick('मुख्य आवाज', 'Main volume');
  String get effects => _pick('ध्वनि प्रभाव', 'Sound effects');
  String get effectsHint => _pick(
    'बटन, सही उत्तर र ताराका आवाज',
    'Sounds for buttons, answers and stars',
  );
  String get voice => _pick('बोली', 'Voice');
  String get voiceHint =>
      _pick('अक्षर र शब्द पढेर सुनाउँछ', 'Reads letters and words aloud');
  String get voiceVolume => _pick('बोलीको आवाज', 'Voice volume');
  String get slowVoice => _pick('बिस्तारै बोल्ने', 'Speak slowly');
  String get effectsVolume => _pick('ध्वनि प्रभावको आवाज', 'Effects volume');
  String get music => _pick('पृष्ठभूमि सङ्गीत', 'Background music');
  String get musicHint =>
      _pick('बोल्दा आफैँ रोकिन्छ', 'Pauses while the voice speaks');
  String get musicVolume => _pick('सङ्गीतको आवाज', 'Music volume');
  String get hearVoice => _pick('सुन्नुहोस्', 'Listen');

  String languageName(AppLanguage language) =>
      language == AppLanguage.nepali ? 'नेपाली' : 'English';

  /// Spoken, so it is in the language being tested.
  String voiceSample(AppLanguage language) => Strings(language).voiceSample;

  String voiceStatus(VoiceMatch match, AppLanguage language) => switch (match) {
    VoiceMatch.own => _pick('यो फोनमा तयार छ', 'Ready on this phone'),
    VoiceMatch.similar => _pick(
      'हिन्दी आवाजले पढ्छ। राम्रो उच्चारणका लागि फोनको Text-to-speech सेटिङमा नेपाली आवाज राख्नुहोस्।',
      'Read by a Hindi voice. For better pronunciation, add Nepali in the phone\'s Text-to-speech settings.',
    ),
    VoiceMatch.none => _pick(
      'आवाज छैन। फोनको Text-to-speech सेटिङमा थप्नुहोस्।',
      'No voice. Add one in the phone\'s Text-to-speech settings.',
    ),
  };
  String get profile => _pick('बच्चाको विवरण', 'Child profile');
  String get nickname => _pick('बोलाउने नाम', 'Nickname');
  String get friend => _pick('साथी', 'Friend');
  String get save => _pick('सेभ गर्नुहोस्', 'Save');
  String get preferences => _pick('सिकाइ प्राथमिकता', 'Learning preferences');
  String get classLabel => _pick('कक्षा', 'Class');
  String get dailyGoal => _pick('दैनिक लक्ष्य', 'Daily goal');
  String get breakReminder => _pick('विश्रामको सम्झना', 'Break reminder');
  String get breakHint => _pick(
    'यति समय खेलेपछि एप रोकिन्छ।',
    'The app pauses after this much play.',
  );
  String get off => _pick('बन्द', 'Off');
  String minutes(int n) => _pick('${number(n)} मिनेट', '$n min');
  String goal(int n) =>
      _pick('${number(n)} गतिविधि', n == 1 ? '1 activity' : '$n activities');

  String get reset => _pick('प्रगति मेटाउनुहोस्', 'Reset progress');
  String get resetTitle => _pick('सबै प्रगति मेटाउने?', 'Reset all progress?');
  String get resetBody => _pick(
    'सबै तारा र गतिविधि इतिहास सधैँका लागि मेटिन्छ। '
        'बच्चाको विवरण र सेटिङ रहन्छ।',
    'All stars and activity history will be deleted for good. '
        'The child profile and settings stay.',
  );
  String get cancel => _pick('रद्द गर्नुहोस्', 'Cancel');
  String get resetDone => _pick('प्रगति मेटियो', 'Progress was reset');

  String outOf((int, int) share) => '${number(share.$1)} / ${number(share.$2)}';

  String area(ActivityArea area) => switch (area) {
    ActivityArea.alphabet => _pick('वर्णमाला', 'Alphabet'),
    ActivityArea.numbers => child.category(LearningCategory.numbers),
    ActivityArea.phonics => child.phonics,
    ActivityArea.shapesColors => child.shapesAndColors,
    ActivityArea.animalsBirds => child.animalsAndBirds,
    ActivityArea.fruitsVegetables => child.fruitsAndVegetables,
    ActivityArea.world => child.myWorld,
    ActivityArea.tracing => _pick('लेखन अभ्यास', 'Tracing'),
    ActivityArea.games => child.games,
    ActivityArea.sorting => child.group(ActivityGroup.sorting),
    ActivityArea.matching => child.group(ActivityGroup.matching),
    ActivityArea.patterns => child.group(ActivityGroup.patterns),
    ActivityArea.puzzles => child.group(ActivityGroup.puzzles),
    ActivityArea.maths => child.group(ActivityGroup.maths),
  };

  /// Such as "ABC: A–J", "Numbers: 1–10" or "Animals: Cat, Dog…".
  String activity(Activity activity) => switch (activity) {
    CardsActivity(:final set) =>
      '${child.category(set.category)}: ${_contents(set)}',
    TraceActivity(:final item) =>
      '${_pick('लेखन', 'Trace')}: ${glyphOf(item, child.language)}',
    ListenActivity(:final category) =>
      '${child.listen} ${child.category(category)}',
    GameActivity(:final id) => switch (id) {
      ActivityIds.findIt => child.findIt,
      ActivityIds.balloons => child.balloons,
      ActivityIds.music => child.xylophone,
      ActivityIds.spellEnglish => '${child.buildWord}: ABC',
      ActivityIds.spellNepali => '${child.buildWord}: कखग',
      _ => child.memoryMatch,
    },
    MontessoriStep(:final activity, :final minLevel) =>
      '${child.group(activity.group)}: ${child.montessori(activity)} '
          '(${child.level(minLevel)})',
  };

  String _contents(LearningSet set) {
    String name(LearningItem item) => switch (item.visual) {
      LetterVisual() || NumberVisual() => glyphOf(item, child.language),
      _ => _nepali ? item.nepali : item.english,
    };
    return switch (set.items.first.visual) {
      LetterVisual() ||
      NumberVisual() => '${name(set.items.first)}–${name(set.items.last)}',
      _ => '${set.items.take(2).map(name).join(', ')}…',
    };
  }

  static const _monthsNepali = [
    'जनवरी', 'फेब्रुअरी', 'मार्च', 'अप्रिल', 'मे', 'जुन', //
    'जुलाई', 'अगस्ट', 'सेप्टेम्बर', 'अक्टोबर', 'नोभेम्बर', 'डिसेम्बर', //
  ];
  static const _monthsEnglish = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec', //
  ];
  static const _daysNepali = [
    'सोम', 'मङ्गल', 'बुध', 'बिही', 'शुक्र', 'शनि', 'आइत', //
  ];
  static const _daysEnglish = [
    'Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun', //
  ];

  String weekday(DateTime day) =>
      (_nepali ? _daysNepali : _daysEnglish)[day.weekday - 1];

  String date(DateTime at) {
    final month = (_nepali ? _monthsNepali : _monthsEnglish)[at.month - 1];
    return '${number(at.day)} $month ${number(at.year)}';
  }

  String dateTime(DateTime at) {
    String two(int n) => number(n).padLeft(2, _nepali ? '०' : '0');
    return '${date(at)}, ${two(at.hour)}:${two(at.minute)}';
  }
}
