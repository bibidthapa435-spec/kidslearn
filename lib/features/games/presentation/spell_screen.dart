import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/audio_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/child_widgets.dart';
import '../../../core/widgets/finished_view.dart';
import '../../../core/widgets/friend.dart';
import '../../../core/widgets/menu_widgets.dart';
import '../../../core/widgets/motion.dart';
import '../../activities/presentation/best_grid.dart';
import '../../progress/presentation/progress_notifier.dart';
import '../../quiz/presentation/quiz_screen.dart';
import '../../settings/domain/app_settings.dart';
import '../domain/spell_game.dart';
import 'letter_block.dart';

/// Shows a picture, whose letters are dragged into its word. Touching them in
/// order works too, for small hands and for screen readers. Two friends watch.
class SpellScreen extends ConsumerStatefulWidget {
  const SpellScreen({
    super.key,
    required this.progressId,
    required this.title,
    required this.color,
    required this.words,
    required this.extraLetters,
    required this.language,
    this.gaps,
  });

  final String progressId;
  final String title;
  final Color color;
  final List<SpellWord> words;
  final int extraLetters;
  final AppLanguage language;

  /// How many letters are missing from each word. Null is all of them.
  final int? gaps;

  @override
  ConsumerState<SpellScreen> createState() => _SpellScreenState();
}

class _SpellScreenState extends ConsumerState<SpellScreen> {
  // Read in initState: dispose is too late to use ref for the first time.
  late final AudioService _audio;
  late SpellGame _game = _newGame();
  final _wrong = <int>{};
  int _misses = 0;

  /// The place where a letter has just landed, which sparkles.
  int? _landed;

  /// What the friends do, each time [_moves] goes up.
  FriendMove _move = FriendMove.talk;
  int _moves = 0;
  bool _hint = false;
  bool _finished = false;
  Timer? _advance;
  Timer? _idle;

  SpellGame _newGame() => SpellGame(
    widget.words,
    extraLetters: widget.extraLetters,
    gaps: widget.gaps,
    random: ref.read(randomProvider),
  );

  @override
  void initState() {
    super.initState();
    _audio = ref.read(audioServiceProvider);
    _ask();
  }

  @override
  void dispose() {
    _advance?.cancel();
    _idle?.cancel();
    _audio.stop();
    super.dispose();
  }

  // In small letters, because a phone may spell out a word in capitals.
  void _sayWord() =>
      _audio.speak(_game.current.word.toLowerCase(), widget.language);

  /// A new picture pops up, and is named.
  void _ask() {
    _audio.play(SoundEffect.question);
    _sayWord();
    _wait();
  }

  /// Helps a child who has stopped.
  void _wait() {
    _idle?.cancel();
    _idle = Timer(hintAfter, () {
      _audio.play(SoundEffect.hint);
      setState(() => _hint = true);
      _sayWord();
    });
  }

  void _friends(FriendMove move) {
    _move = move;
    _moves++;
  }

  void _lift(int tile) {
    _wait();
    _audio
      ..play(SoundEffect.lift)
      ..speak(_game.tray[tile], widget.language);
  }

  /// Puts [tile] in [slot], where it was dropped, or in the next place when it
  /// was only touched.
  void _place(int tile, [int? slot]) {
    if (_game.wordDone || _game.isUsed(tile)) return;
    _wait();
    final at = slot ?? _game.nextSlot;
    if (!_game.place(tile, at)) {
      final helps = ++_misses >= 2 && !_hint;
      setState(() {
        _wrong.add(tile);
        _hint = _hint || helps;
        _friends(FriendMove.shake);
      });
      _audio.wrong();
      if (helps) _audio.play(SoundEffect.hint);
      return;
    }
    setState(() {
      _wrong.clear();
      _misses = 0;
      _hint = false;
      _landed = at;
      _friends(_game.wordDone ? FriendMove.hop : FriendMove.talk);
    });
    if (!_game.wordDone) {
      if (slot == null) {
        _audio.speak(_game.tray[tile], widget.language);
      } else {
        // It was named when it was picked up.
        _audio.play(SoundEffect.drop);
      }
      return;
    }
    _idle?.cancel();
    _audio.correct();
    _sayWord();
    // Saved before the pause, so leaving early cannot lose the star.
    if (_game.isLast) {
      ref.read(progressProvider.notifier).completeSet(widget.progressId);
    }
    _advance = Timer(const Duration(milliseconds: 2200), _next);
  }

  void _next() {
    if (_game.isLast) return setState(() => _finished = true);
    setState(() {
      _game.nextWord();
      _landed = null;
      _friends(FriendMove.talk);
    });
    _ask();
  }

  void _again() {
    setState(() {
      _game = _newGame();
      _finished = false;
      _landed = null;
    });
    _ask();
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) {
      return FinishedView(tune: SoundEffect.victory, onAgain: _again);
    }
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.2,
              child: ScreenHeader(title: widget.title, color: widget.color),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: LayoutBuilder(
                  builder: (_, box) => box.maxWidth > box.maxHeight * 1.2
                      ? _wide(box)
                      : _tall(box),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: LinearProgressIndicator(
                value: _game.index / _game.length,
                minHeight: 12,
                color: widget.color,
                backgroundColor: Colors.white,
                borderRadius: BorderRadius.circular(6),
                semanticsLabel: '${_game.index + 1} / ${_game.length}',
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The friends stand on either side.
  Widget _wide(BoxConstraints box) => Row(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(flex: 2, child: _girl()),
      const SizedBox(width: 8),
      Expanded(
        flex: 6,
        child: Column(
          children: [
            Expanded(
              flex: 3,
              child: _frame(
                Row(
                  children: [
                    Expanded(flex: 2, child: _picture()),
                    const SizedBox(width: 12),
                    Expanded(flex: 3, child: _word()),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 10),
            Expanded(flex: 2, child: _tray()),
          ],
        ),
      ),
      const SizedBox(width: 8),
      Expanded(flex: 2, child: _boy()),
    ],
  );

  /// The friends stand below, close to the letters.
  Widget _tall(BoxConstraints box) => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      Expanded(
        flex: 11,
        child: _frame(
          Column(
            children: [
              Expanded(flex: 3, child: _picture()),
              const SizedBox(height: 8),
              Expanded(flex: 2, child: _word()),
            ],
          ),
        ),
      ),
      const SizedBox(height: 12),
      Expanded(flex: 5, child: _tray()),
      const SizedBox(height: 6),
      Expanded(
        flex: 5,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Flexible(child: _girl()),
            Flexible(child: _boy()),
          ],
        ),
      ),
    ],
  );

  Widget _girl() => _inGrass(
    Friend(
      key: const ValueKey('girl'),
      picture: 'assets/images/girl_talk.webp',
      happyPicture: 'assets/images/girl_sing.webp',
      move: _move,
      count: _moves,
      alignment: Alignment.bottomLeft,
    ),
  );

  Widget _boy() => _inGrass(
    Friend(
      key: const ValueKey('boy'),
      picture: 'assets/images/home/boy.webp',
      move: _move,
      count: _moves,
      late: true,
      alignment: Alignment.bottomRight,
    ),
  );

  /// The pictures end at the waist, which the grass hides.
  Widget _inGrass(Widget friend) =>
      CustomPaint(foregroundPainter: const _Grass(), child: friend);

  /// A white board with a bright edge.
  Widget _frame(Widget child) => Container(
    padding: const EdgeInsets.all(12),
    decoration: BoxDecoration(
      color: Colors.white,
      borderRadius: BorderRadius.circular(28),
      border: Border.all(color: const Color(0xFF9B4FD0), width: 6),
    ),
    child: child,
  );

  Widget _picture() => Semantics(
    label: _game.current.word,
    excludeSemantics: true,
    button: true,
    onTap: _sayWord,
    child: GestureDetector(
      key: const ValueKey('spellPicture'),
      behavior: HitTestBehavior.opaque,
      onTap: () {
        _audio.tap();
        _sayWord();
      },
      child: Stack(
        children: [
          Positioned.fill(
            child: Beckon(
              active: _game.wordDone,
              child: EmojiPicture(_game.current.picture),
            ),
          ),
          Positioned(
            right: 0,
            bottom: 0,
            child: IconTheme(
              data: IconThemeData(color: widget.color),
              child: const SpeakerIcon(size: 32),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _word() => LayoutBuilder(
    builder: (_, box) {
      final count = _game.letters.length;
      final side = min(box.maxWidth / (count + 0.3), box.maxHeight * 0.9);
      return Center(
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (var i = 0; i < count; i++)
              SizedBox(
                key: ValueKey('${_game.index} slot $i'),
                width: side,
                // A letter let go a little above or below still counts.
                height: box.maxHeight,
                child: _slot(i, side),
              ),
          ],
        ),
      );
    },
  );

  Widget _slot(int i, double side) => DragTarget<int>(
    key: ValueKey('slot_$i'),
    onWillAcceptWithDetails: (_) => !_game.isFilled(i),
    onAcceptWithDetails: (details) => _place(details.data, i),
    builder: (_, over, _) {
      final filled = _game.isFilled(i);
      final block = LetterBlock(
        // With one letter missing, the gap itself is the question. Otherwise
        // the letter is there faintly, as something to match.
        letter: filled || widget.gaps == null ? _game.letters[i] : null,
        color: AppColors.candy(_game.tileIn(i) ?? i + 3),
        empty: !filled,
        lit: over.isNotEmpty || (_hint && i == _game.nextSlot),
        knob: i > 0,
      );
      return Center(
        child: SizedBox.square(
          dimension: side,
          child: filled && i == _landed ? Landing(child: block) : block,
        ),
      );
    },
  );

  Widget _tray() => Container(
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: const Color(0xCC123A63),
      borderRadius: BorderRadius.circular(24),
      border: Border.all(color: Colors.white, width: 3),
    ),
    child: BestGrid(count: _game.tray.length, builder: _tile),
  );

  Widget _tile(int i, Size space) {
    // An empty place is kept, so the other letters stay where they were.
    if (_game.isUsed(i)) return const SizedBox();
    final side = space.shortestSide * 0.82;
    Widget block({bool lit = false}) => SizedBox.square(
      dimension: side,
      child: LetterBlock(
        letter: _game.tray[i],
        color: AppColors.candy(i),
        lit: lit,
      ),
    );
    final fits = i == _game.fittingTile;
    // The first letter of all shows how it is done.
    final first = _game.index == 0 && _landed == null;
    return Stack(
      key: ValueKey('${_game.index} $i'),
      clipBehavior: Clip.none,
      alignment: Alignment.center,
      children: [
        Beckon(
          active: _hint && fits,
          child: Wiggle(
            key: ValueKey(_wrong.contains(i) ? _misses : 0),
            active: _wrong.contains(i),
            child: Draggable<int>(
              key: ValueKey('tile_$i'),
              data: i,
              onDragStarted: () => _lift(i),
              // Let go over nothing, so it slips back to where it was.
              onDraggableCanceled: (_, _) => _audio.play(SoundEffect.previous),
              feedback: Transform.rotate(
                angle: -0.1,
                child: Transform.scale(
                  scale: 1.15,
                  child: Material(
                    type: MaterialType.transparency,
                    child: block(lit: true),
                  ),
                ),
              ),
              childWhenDragging: Opacity(opacity: 0.25, child: block()),
              child: Semantics(
                button: true,
                label: _game.tray[i],
                onTap: () => _place(i),
                child: GestureDetector(
                  excludeFromSemantics: true,
                  onTap: () {
                    _audio.play(SoundEffect.select);
                    _place(i);
                  },
                  child: block(),
                ),
              ),
            ),
          ),
        ),
        if (fits && (_hint || first))
          Positioned.fill(
            child: Center(child: ShowingHand(size: side * 0.8)),
          ),
      ],
    );
  }
}

class _Grass extends CustomPainter {
  const _Grass();

  @override
  void paint(Canvas canvas, Size size) {
    final height = min(size.height, size.width) * 0.3;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(size.width / 2, size.height),
        width: size.width * 1.12,
        height: height,
      ),
      Paint()..color = const Color(0xFF8FD14F),
    );
  }

  @override
  bool shouldRepaint(_Grass old) => false;
}
