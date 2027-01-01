import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/audio_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/child_widgets.dart';
import '../../../core/widgets/finished_view.dart';
import '../../../core/widgets/menu_widgets.dart';
import '../../../core/widgets/motion.dart';
import '../../progress/presentation/progress_notifier.dart';
import '../../quiz/presentation/quiz_screen.dart';
import '../../settings/domain/app_settings.dart';
import '../domain/spell_game.dart';

/// Shows a picture and asks for its letters, one after another.
class SpellScreen extends ConsumerStatefulWidget {
  const SpellScreen({
    super.key,
    required this.progressId,
    required this.title,
    required this.color,
    required this.words,
    required this.extraLetters,
    required this.language,
  });

  final String progressId;
  final String title;
  final Color color;
  final List<SpellWord> words;
  final int extraLetters;
  final AppLanguage language;

  @override
  ConsumerState<SpellScreen> createState() => _SpellScreenState();
}

class _SpellScreenState extends ConsumerState<SpellScreen> {
  // Read in initState: dispose is too late to use ref for the first time.
  late final AudioService _audio;
  late SpellGame _game = _newGame();
  final _wrong = <int>{};
  int _misses = 0;
  bool _hint = false;
  bool _finished = false;
  Timer? _advance;
  Timer? _idle;

  SpellGame _newGame() => SpellGame(
    widget.words,
    extraLetters: widget.extraLetters,
    random: ref.read(randomProvider),
  );

  @override
  void initState() {
    super.initState();
    _audio = ref.read(audioServiceProvider);
    _sayWord();
    _wait();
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

  /// Helps a child who has stopped.
  void _wait() {
    _idle?.cancel();
    _idle = Timer(hintAfter, () {
      setState(() => _hint = true);
      _sayWord();
    });
  }

  void _touch(int tile) {
    if (_game.wordDone || _game.used.contains(tile)) return;
    _wait();
    if (!_game.place(tile)) {
      setState(() {
        _wrong.add(tile);
        if (++_misses >= 2) _hint = true;
      });
      _audio.wrong();
      return;
    }
    setState(() {
      _wrong.clear();
      _misses = 0;
      _hint = false;
    });
    if (!_game.wordDone) {
      _audio.speak(_game.tray[tile], widget.language);
      return;
    }
    _idle?.cancel();
    _audio.correct();
    _sayWord();
    // Saved before the pause, so leaving early cannot lose the star.
    if (_game.isLast) {
      ref.read(progressProvider.notifier).completeSet(widget.progressId);
    }
    _advance = Timer(const Duration(milliseconds: 1800), _next);
  }

  void _next() {
    if (_game.isLast) return setState(() => _finished = true);
    setState(_game.nextWord);
    _sayWord();
    _wait();
  }

  void _again() {
    setState(() {
      _game = _newGame();
      _finished = false;
    });
    _sayWord();
    _wait();
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) return FinishedView(onAgain: _again);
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
                  builder: (_, box) => Flex(
                    direction: box.maxWidth > box.maxHeight * 1.2
                        ? Axis.horizontal
                        : Axis.vertical,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(flex: 4, child: _picture()),
                      const SizedBox.square(dimension: 14),
                      Expanded(flex: 5, child: _letters()),
                    ],
                  ),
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

  Widget _picture() => Semantics(
    label: _game.current.word,
    excludeSemantics: true,
    button: true,
    onTap: _sayWord,
    child: TapCard(
      key: const ValueKey('spellPicture'),
      onTap: _sayWord,
      child: Stack(
        children: [
          Positioned.fill(child: EmojiPicture(_game.current.picture)),
          Positioned(
            right: 4,
            bottom: 4,
            child: IconTheme(
              data: IconThemeData(color: widget.color),
              child: const SpeakerIcon(size: 36),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _letters() => Column(
    children: [
      Expanded(
        flex: 2,
        child: FittedBox(
          child: Row(
            children: [for (var i = 0; i < _game.letters.length; i++) _slot(i)],
          ),
        ),
      ),
      const SizedBox(height: 10),
      Expanded(
        flex: 3,
        child: FittedBox(
          child: SizedBox(
            width: 3 * 96,
            child: Wrap(
              alignment: WrapAlignment.center,
              children: [for (var i = 0; i < _game.tray.length; i++) _tile(i)],
            ),
          ),
        ),
      ),
    ],
  );

  Widget _slot(int i) {
    final filled = i < _game.filled;
    return Container(
      width: 84,
      height: 92,
      margin: const EdgeInsets.all(5),
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: filled ? const Color(0xFFCDEFC2) : Colors.white70,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(
          color: i == _game.filled ? AppColors.star : Colors.white,
          width: 4,
        ),
      ),
      // The letter is there faintly from the start, as something to match.
      child: EmojiPicture(
        _game.letters[i],
        color: filled ? AppColors.candy(i) : const Color(0xFFB9C9D6),
        sticker: filled,
      ),
    );
  }

  Widget _tile(int i) {
    final used = _game.used.contains(i);
    return Padding(
      key: ValueKey('${_game.index} $i'),
      padding: const EdgeInsets.all(6),
      child: SizedBox.square(
        dimension: 84,
        // An empty place is kept, so the other letters stay where they were.
        child: used
            ? null
            : Beckon(
                active: _hint && i == _game.fittingTile,
                child: Wiggle(
                  active: _wrong.contains(i),
                  child: Semantics(
                    label: _game.tray[i],
                    child: TapCard(
                      key: ValueKey('tile_$i'),
                      padding: const EdgeInsets.all(8),
                      onTap: () => _touch(i),
                      child: EmojiPicture(
                        _game.tray[i],
                        color: AppColors.candy(i),
                        sticker: true,
                      ),
                    ),
                  ),
                ),
              ),
      ),
    );
  }
}
