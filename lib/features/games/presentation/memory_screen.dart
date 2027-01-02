import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/strings_provider.dart';
import '../../../core/services/audio_service.dart';
import '../../../core/widgets/child_widgets.dart';
import '../../../core/widgets/finished_view.dart';
import '../../../core/widgets/menu_widgets.dart';
import '../../content/domain/learning_item.dart';
import '../../learning/presentation/item_visual_view.dart';
import '../../progress/domain/activity.dart';
import '../../progress/presentation/progress_notifier.dart';
import '../../quiz/presentation/quiz_screen.dart';
import '../../settings/domain/app_settings.dart';
import '../domain/memory_game.dart';

class MemoryScreen extends ConsumerStatefulWidget {
  const MemoryScreen({
    super.key,
    required this.items,
    required this.pairs,
    required this.color,
  });

  final List<LearningItem> items;
  final int pairs;
  final Color color;

  @override
  ConsumerState<MemoryScreen> createState() => _MemoryScreenState();
}

class _MemoryScreenState extends ConsumerState<MemoryScreen> {
  // Read in initState: dispose is too late to use ref for the first time.
  late final AudioService _audio;
  late MemoryGame _game = _newGame();
  bool _finished = false;
  Timer? _pause;

  MemoryGame _newGame() => MemoryGame(
    widget.items,
    pairs: widget.pairs,
    random: ref.read(randomProvider),
  );

  @override
  void initState() {
    super.initState();
    _audio = ref.read(audioServiceProvider);
  }

  @override
  void dispose() {
    _pause?.cancel();
    _audio.stop();
    super.dispose();
  }

  void _flip(int index) {
    final result = _game.flip(index);
    if (result == Flip.ignored) return;
    setState(() {});
    final item = _game.cards[index];
    final language = ref.read(stringsProvider).language;
    if (result == Flip.match) _audio.correct();
    _audio.speak(
      language == AppLanguage.nepali ? item.spokenNepali : item.spokenEnglish,
      language,
      clip: item.clip,
    );
    if (result == Flip.mismatch) {
      _pause = Timer(
        const Duration(milliseconds: 1200),
        () => setState(_game.hideMiss),
      );
    } else if (_game.isFinished) {
      // Saved before the pause, so leaving early cannot lose the star.
      ref.read(progressProvider.notifier).completeSet(ActivityIds.memoryMatch);
      _pause = Timer(
        const Duration(milliseconds: 1500),
        () => setState(() => _finished = true),
      );
    }
  }

  void _again() => setState(() {
    _game = _newGame();
    _finished = false;
  });

  @override
  Widget build(BuildContext context) {
    if (_finished) {
      return FinishedView(tune: SoundEffect.victory, onAgain: _again);
    }
    final strings = ref.watch(stringsProvider);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(title: strings.memoryMatch, color: widget.color),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: LayoutBuilder(builder: (_, box) => _board(box)),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Picks the number of columns that gives the largest square cards, so the
  /// whole game is always visible without scrolling.
  Widget _board(BoxConstraints box) {
    final count = _game.cards.length;
    var columns = 1;
    var side = 0.0;
    for (var c = 1; c <= count; c++) {
      if (count % c != 0) continue;
      final fit = min(box.maxWidth / c, box.maxHeight / (count ~/ c));
      if (fit > side) (columns, side) = (c, fit);
    }
    side = min(side, 200);
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (var row = 0; row < count ~/ columns; row++)
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = row * columns; i < (row + 1) * columns; i++)
                  SizedBox.square(
                    dimension: side,
                    child: Padding(
                      padding: const EdgeInsets.all(5),
                      child: _card(i),
                    ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _card(int index) {
    final strings = ref.read(stringsProvider);
    final item = _game.cards[index];
    final up = _game.isFaceUp(index);
    final name = strings.language == AppLanguage.nepali
        ? item.nepali
        : item.english;
    return Semantics(
      label: up ? name : '${strings.card} ${index + 1}',
      child: TapCard(
        key: ValueKey('card_$index'),
        sound: SoundEffect.flip,
        color: _game.isMatched(index)
            ? const Color(0xFFCDEFC2)
            : up
            ? Colors.white
            : widget.color,
        onTap: () => _flip(index),
        child: AnimatedSwitcher(
          duration: Duration(
            milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 200,
          ),
          child: SizedBox.expand(
            key: ValueKey(up),
            child: up
                ? ItemVisualView(
                    visual: item.visual,
                    color: widget.color,
                    language: strings.language,
                  )
                : const FittedBox(
                    child: Icon(Icons.star_rounded, color: Colors.white),
                  ),
          ),
        ),
      ),
    );
  }
}
