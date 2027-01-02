/// Who gives way when two sounds meet.
enum SoundRank {
  /// A bar of the xylophone. Notes ring together, as on a real one.
  note,

  /// Answers a finger. A newer touch cuts it off.
  touch,

  /// Right, wrong or a new question. Waits for the touch that caused
  /// it, and is never cut off by another touch.
  feedback,

  /// A prize, a tune or a hint. Each waits for the one before, and a touch ends them,
  /// because the child has moved on.
  reward,
}

/// Every sound, in the folder `assets/audio/<folder>/<name>.wav`. What each one
/// is for is listed in `docs/SOUNDS.md`, and `tool/make_sounds.dart` makes them.
enum SoundEffect {
  tap('ui', SoundRank.touch, 90),
  navigate('ui', SoundRank.touch, 130),
  back('ui', SoundRank.touch, 250),
  play('ui', SoundRank.touch, 420),
  next('ui', SoundRank.touch, 150),
  previous('ui', SoundRank.touch, 160),
  toggle('ui', SoundRank.touch, 70),
  locked('ui', SoundRank.touch, 250),

  question('learning', SoundRank.feedback, 160),
  select('learning', SoundRank.touch, 110),
  hint('learning', SoundRank.reward, 750),
  flip('learning', SoundRank.touch, 100),
  lift('learning', SoundRank.touch, 110),
  drop('learning', SoundRank.touch, 130),
  balloon('learning', SoundRank.touch, 140),
  crayon('learning', SoundRank.touch, 120),
  eraser('learning', SoundRank.touch, 340),
  undo('learning', SoundRank.touch, 170),
  clear('learning', SoundRank.touch, 450),
  boing('learning', SoundRank.touch, 600),
  away('learning', SoundRank.touch, 430),

  // The bars of the xylophone, from the lowest.
  note1('learning', SoundRank.note, 0),
  note2('learning', SoundRank.note, 0),
  note3('learning', SoundRank.note, 0),
  note4('learning', SoundRank.note, 0),
  note5('learning', SoundRank.note, 0),
  note6('learning', SoundRank.note, 0),
  note7('learning', SoundRank.note, 0),
  note8('learning', SoundRank.note, 0),

  correct('feedback', SoundRank.feedback, 480),
  wrong('feedback', SoundRank.feedback, 390),

  star('rewards', SoundRank.reward, 750),
  badge('rewards', SoundRank.reward, 1450),
  unlock('rewards', SoundRank.reward, 1200),
  streak('rewards', SoundRank.reward, 1100),

  finish('celebration', SoundRank.reward, 1250),
  level('celebration', SoundRank.reward, 1900),
  victory('celebration', SoundRank.reward, 2200),
  goal('celebration', SoundRank.reward, 2900),
  welcome('celebration', SoundRank.reward, 1900);

  const SoundEffect(this.folder, this.rank, this._milliseconds);

  static const notes = [note1, note2, note3, note4, note5, note6, note7, note8];

  final String folder;
  final SoundRank rank;
  final int _milliseconds;

  /// How long others wait for it. The file may ring on, very softly.
  Duration get length => Duration(milliseconds: _milliseconds);

  /// Where it is under `assets/audio/`, without its ending.
  String get file => '$folder/$name';
}
