import '../../settings/domain/app_settings.dart';

/// One sung syllable: its xylophone bar from 0, and how many beats it lasts.
class Syllable {
  const Syllable(this.text, this.bar, this.beats, {required this.endsWord});

  final String text;
  final int bar;
  final double beats;
  final bool endsWord;
}

/// A song to sing along to. Each line is written as `text:bar` or
/// `text:bar:beats`, and a text ending in `-` is joined to the next one.
class Song {
  const Song(this.id, this.title, this.picture, this.language, this._lines);

  final String id;
  final String title;
  final String picture;
  final AppLanguage language;
  final List<String> _lines;

  static const beat = Duration(milliseconds: 520);

  List<List<Syllable>> get lines => [
    for (final line in _lines)
      [for (final part in line.split(' ')) _read(part)],
  ];

  /// The words of a line, as they are read aloud.
  static String words(List<Syllable> line) =>
      [for (final s in line) s.endsWord ? '${s.text} ' : s.text].join().trim();

  static Syllable _read(String part) {
    final [text, bar, ...beats] = part.split(':');
    final joined = text.endsWith('-');
    return Syllable(
      joined ? text.substring(0, text.length - 1) : text,
      int.parse(bar),
      beats.isEmpty ? 1 : double.parse(beats.first),
      endsWord: !joined,
    );
  }
}

/// The English songs are old ones that belong to everyone. The Nepali words
/// were written for this app, to some of the same tunes.
const songs = [
  Song('abc', 'ABC Song', '🔤', AppLanguage.english, [
    'A:0 B:0 C:4 D:4 E:5 F:5 G:4:2',
    'H:3 I:3 J:2 K:2 L:1:0.5 M:1:0.5 N:1:0.5 O:1:0.5 P:0:2',
    'Q:4 R:4 S:3 T:2 U:2 V:1:2',
    'W:4 X:4 Y:3 and:2 Z:1:2',
    'Now:0 I:0 know:4 my:4 A:5 B:5 C:4:2',
    'Next:3 time:3 won’t:2 you:2 sing:1 with:1 me:0:2',
  ]),
  Song('star', 'Twinkle, Twinkle', '⭐', AppLanguage.english, [
    'Twin-:0 kle,:0 twin-:4 kle,:4 lit-:5 tle:5 star,:4:2',
    'How:3 I:3 won-:2 der:2 what:1 you:1 are!:0:2',
    'Up:4 a-:4 bove:3 the:3 world:2 so:2 high,:1:2',
    'Like:4 a:4 dia-:3 mond:3 in:2 the:2 sky.:1:2',
    'Twin-:0 kle,:0 twin-:4 kle,:4 lit-:5 tle:5 star,:4:2',
    'How:3 I:3 won-:2 der:2 what:1 you:1 are!:0:2',
  ]),
  Song('lamb', 'Mary Had a Little Lamb', '🐑', AppLanguage.english, [
    'Ma-:2 ry:1 had:0 a:1 lit-:2 tle:2 lamb,:2:2',
    'lit-:1 tle:1 lamb,:1:2 lit-:2 tle:4 lamb.:4:2',
    'Ma-:2 ry:1 had:0 a:1 lit-:2 tle:2 lamb,:2 its:2',
    'fleece:1 was:1 white:2 as:1 snow.:0:3',
  ]),
  Song('boat', 'Row Your Boat', '🚣', AppLanguage.english, [
    'Row,:0:1.5 row,:0:1.5 row:0 your:1:0.5 boat,:2:1.5',
    'Gent-:2 ly:1:0.5 down:2 the:3:0.5 stream.:4:3',
    'Mer-:7:0.5 ri-:7:0.5 ly,:7:0.5 mer-:4:0.5 ri-:4:0.5 ly,:4:0.5',
    'mer-:2:0.5 ri-:2:0.5 ly,:2:0.5 mer-:0:0.5 ri-:0:0.5 ly,:0:0.5',
    'Life:4 is:3:0.5 but:2 a:1:0.5 dream.:0:3',
  ]),
  Song('farm', 'Old MacDonald', '🐄', AppLanguage.english, [
    'Old:3 Mac-:3 Don-:3 ald:0 had:1 a:1 farm,:0:2',
    'E:5 I:5 E:4 I:4 O!:3:3',
    'And:0 on:3 that:3 farm:3 he:0 had:1 a:1 cow,:0:2',
    'E:5 I:5 E:4 I:4 O!:3:3',
  ]),
  Song('friend', 'सानो साथी', '🤝', AppLanguage.nepali, [
    'सा-:0 नो:0 सा-:4 थी:4 आ-:5 ऊ:5 न,:4:2',
    'सँ-:3 गै:3 खे-:2 लौँ:2 हिँ-:1 ड:1 न।:0:2',
    'गी-:4 त:4 गा-:3 ऊँ,:3 ता-:2 ली:2 मार,:1:2',
    'हाँस्-:4 दै:4 नाच्-:3 दै:3 र-:2 मा-:2 ऊँ।:1:2',
  ]),
  Song('kakha', 'क ख ग गीत', '📖', AppLanguage.nepali, [
    'क:0 ख:0 ग:4 घ:4 ङ:5 च:5 छ:4:2',
    'ज:3 झ:3 ञ:2 ट:2 ठ:1 ड:1 ढ:0:2',
    'ण:0 त:0 थ:4 द:4 ध:5 न:5 प:4:2',
    'फ:3 ब:3 भ:2 म:2 य:1 र:1 ल:0:2',
    'व:4 श:4 ष:3 स:3 ह:2 क्ष:2 त्र:1:2',
    'अ-:3 नि:3 आ-:2 यो:2 अन्त-:1 मा:1 ज्ञ।:0:2',
  ]),
  Song('count', 'एक दुई तीन', '🔢', AppLanguage.nepali, [
    'ए-:2 क,:1 दु-:0 ई,:1 ती-:2 न,:2 चार,:2:2',
    'पाँच,:1 छ,:1 सात,:1:2',
    'आठ,:2 नौ,:4 दश!:4:2',
    'हा-:2 मी:1 सँ-:0 गै:1 ग-:2 नौँ:2 अ-:2 ब,:2',
    'क-:1 ति:1 रा-:2 म्रो:1 खेल!:0:3',
  ]),
];
