import '../../content/domain/learning_item.dart';
import '../../settings/domain/app_settings.dart';

/// How each Nepali letter sounds, for a parent who reads English.
const _sounds = {
  'अ': 'A', 'आ': 'Aa', 'इ': 'I', 'ई': 'Ee', 'उ': 'U', 'ऊ': 'Oo', //
  'ऋ': 'Ri', 'ए': 'E', 'ऐ': 'Ai', 'ओ': 'O', 'औ': 'Au', 'अं': 'Am', 'अः': 'Ah',
  'क': 'Ka', 'ख': 'Kha', 'ग': 'Ga', 'घ': 'Gha', 'ङ': 'Nga', //
  'च': 'Cha', 'छ': 'Chha', 'ज': 'Ja', 'झ': 'Jha', 'ञ': 'Yna', //
  'ट': 'Ta', 'ठ': 'Tha', 'ड': 'Da', 'ढ': 'Dha', 'ण': 'Na', //
  'त': 'Ta', 'थ': 'Tha', 'द': 'Da', 'ध': 'Dha', 'न': 'Na', //
  'प': 'Pa', 'फ': 'Pha', 'ब': 'Ba', 'भ': 'Bha', 'म': 'Ma', //
  'य': 'Ya', 'र': 'Ra', 'ल': 'La', 'व': 'Wa', //
  'श': 'Sha', 'ष': 'Sha', 'स': 'Sa', 'ह': 'Ha', //
  'क्ष': 'Ksha', 'त्र': 'Tra', 'ज्ञ': 'Gya', //
};

String _nameIn(LearningItem item, AppLanguage language) =>
    language == AppLanguage.nepali ? item.nepali : item.english;

/// What the girl says while a card is shown, in the language of the app.
String showingWords(LearningItem item, AppLanguage app) {
  final what = switch (item.visual) {
    LetterVisual(:final letter) => '“$letter”',
    _ => _nameIn(item, app),
  };
  if (app == AppLanguage.nepali) return 'यो $what हो।';
  final sound = switch (item.visual) {
    LetterVisual(:final letter) => _sounds[letter],
    _ => null,
  };
  return sound == null ? 'This is $what.' : 'This is $what ($sound).';
}

/// What she sings when the card is touched, in the language being taught.
String singingWords(LearningItem item, AppLanguage language) {
  final name = _nameIn(item, language);
  return switch (item.visual) {
    LetterVisual(:final letter) when name.isEmpty || name == letter =>
      '$letter… $letter!',
    LetterVisual(:final letter) when language == AppLanguage.nepali =>
      '$letter, बाट $name!',
    LetterVisual(:final letter) => '$letter for $name!',
    _ => '$name!',
  };
}
