import 'nepali_strokes.dart';

/// How capital letters and numbers are written: each stroke in the order and
/// direction a teacher shows, on a square of 100. The commands are those of
/// SVG: M moves, L draws a line, C a curve.
const letterStrokes = <String, List<String>>{
  'A': ['M50 12 L18 88', 'M50 12 L82 88', 'M30 62 L70 62'],
  'B': [
    'M26 12 L26 88',
    'M26 12 L48 12 C78 12 78 48 48 48 L26 48',
    'M26 48 L52 48 C86 48 86 88 52 88 L26 88',
  ],
  'C': ['M80 28 C70 10 48 8 34 20 C14 36 14 64 34 80 C48 92 70 90 80 72'],
  'D': ['M24 12 L24 88', 'M24 12 L42 12 C92 12 92 88 42 88 L24 88'],
  'E': ['M28 12 L28 88', 'M28 12 L76 12', 'M28 50 L70 50', 'M28 88 L76 88'],
  'F': ['M28 12 L28 88', 'M28 12 L76 12', 'M28 50 L68 50'],
  'G': [
    'M80 28 C70 10 48 8 34 20 C14 36 14 64 34 80 C50 92 72 90 82 74 L82 54',
    'M58 54 L82 54',
  ],
  'H': ['M24 12 L24 88', 'M76 12 L76 88', 'M24 50 L76 50'],
  'I': ['M50 12 L50 88', 'M30 12 L70 12', 'M30 88 L70 88'],
  'J': ['M66 12 L66 62 C66 96 26 96 24 66'],
  'K': ['M26 12 L26 88', 'M74 12 L28 54', 'M42 42 L76 88'],
  'L': ['M30 12 L30 88 L76 88'],
  'M': ['M16 12 L16 88', 'M16 12 L50 62 L84 12', 'M84 12 L84 88'],
  'N': ['M24 12 L24 88', 'M24 12 L76 88', 'M76 12 L76 88'],
  'O': ['M50 12 C6 12 6 88 50 88 C94 88 94 12 50 12'],
  'P': ['M28 12 L28 88', 'M28 12 L50 12 C84 12 84 54 50 54 L28 54'],
  'Q': ['M50 12 C6 12 6 88 50 88 C94 88 94 12 50 12', 'M58 62 L84 90'],
  'R': [
    'M26 12 L26 88',
    'M26 12 L48 12 C82 12 82 50 48 50 L26 50',
    'M46 50 L76 88',
  ],
  'S': ['M76 26 C66 6 26 8 28 30 C30 52 76 44 76 70 C76 94 32 94 22 72'],
  'T': ['M50 12 L50 88', 'M18 12 L82 12'],
  'U': ['M24 12 L24 58 C24 98 76 98 76 58 L76 12'],
  'V': ['M18 12 L50 88 L82 12'],
  'W': ['M12 12 L31 88 L50 30 L69 88 L88 12'],
  'X': ['M20 12 L80 88', 'M80 12 L20 88'],
  'Y': ['M20 12 L50 50', 'M80 12 L50 50 L50 88'],
  'Z': ['M22 12 L78 12 L22 88 L78 88'],
  '0': ['M50 12 C14 12 14 88 50 88 C86 88 86 12 50 12'],
  '1': ['M32 28 L52 12 L52 88'],
  '2': ['M24 32 C26 4 78 4 74 36 C72 52 40 68 24 88 L78 88'],
  '3': [
    'M26 24 C36 4 76 8 74 30 C73 46 58 48 46 48 C62 48 80 52 78 70 C76 94 34 94 24 74',
  ],
  '4': ['M58 12 L20 62 L82 62', 'M62 36 L62 88'],
  '5': ['M32 12 L28 46 C44 36 78 38 76 66 C74 92 34 94 24 76', 'M32 12 L74 12'],
  '6': ['M68 14 C40 24 24 46 24 66 C24 96 76 96 76 66 C76 42 32 42 25 62'],
  '7': ['M22 12 L78 12 L42 88'],
  '8': [
    'M50 48 C22 42 22 12 50 12 C78 12 78 42 50 48 C16 54 16 88 50 88 C84 88 84 54 50 48',
  ],
  '9': ['M75 34 C73 60 26 60 26 35 C26 4 76 4 76 36 C76 56 70 76 56 88'],
};

/// The characters of [glyph], each of which has its own strokes. A joined
/// Nepali letter such as "क्ष" is one character.
List<String> charactersOf(String glyph) =>
    nepaliStrokes.containsKey(glyph) ? [glyph] : glyph.split('');

List<String>? strokesOf(String character) =>
    letterStrokes[character] ?? nepaliStrokes[character];

/// Whether every character of [glyph] has its strokes.
bool hasStrokes(String glyph) =>
    charactersOf(glyph).every((character) => strokesOf(character) != null);
