/// How young a phone's voice sounds, best first.
enum VoiceStyle {
  child(1.3),
  woman(1.55),
  unknown(1.55),

  /// Used only when the phone has nothing else.
  man(1.75);

  const VoiceStyle(this.pitch);

  /// Raised until the voice sounds like a bright, lively teacher of small
  /// children.
  final double pitch;

  static final _child = RegExp(r'\b(ana|maisie|junior|child|kid)\b');
  static final _woman = RegExp(
    r'\b(female|woman|zira|aria|jenny|michelle|emma|ava|sonia|libby|hazel|'
    r'susan|samantha|neerja|heera|swara|kalpana|hemkala)\b|'
    r'google (us english|हिन्दी)|'
    // Google's Android voices are named by code.
    '-x-(sfg|tpc|tpf|iob|iog|gba|gbc|gbg|ena|enc|hia|hic|nep)\\b',
  );
  static final _man = RegExp(
    r'\b(male|man|david|mark|guy|ryan|george|james|ravi|prabhat|hemant|'
    r'madhur|sagar)\b|'
    '-x-(iol|iom|tpd|gbb|gbd|rjs|end|ene|hid|hie)\\b',
  );

  /// Phones do not say who a voice sounds like, so this goes by known names.
  static VoiceStyle of(String name) {
    final lower = name.toLowerCase();
    if (_child.hasMatch(lower)) return child;
    if (_woman.hasMatch(lower)) return woman;
    if (_man.hasMatch(lower)) return man;
    return unknown;
  }
}
