/// The name of the recording of [text] in `assets/audio/narration/`. It is made
/// from the words themselves, so that a screen only has to say them.
String clipName(String text, {required bool nepali}) {
  var hash = 7;
  for (final unit in text.codeUnits) {
    // Small enough to be exact in a browser too.
    hash = (hash * 131 + unit) % 4294967291;
  }
  return '${nepali ? 'ne' : 'en'}_${hash.toRadixString(36)}';
}
