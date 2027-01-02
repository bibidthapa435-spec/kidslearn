import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/audio_service.dart';
import '../../../core/widgets/motion.dart';
import '../../settings/domain/app_settings.dart';
import '../domain/rounds.dart';
import 'best_grid.dart';
import 'face_view.dart';

/// Pieces to drag into place. Touching a piece and then a place works too,
/// for small hands and for screen readers.
class PlacementView extends ConsumerStatefulWidget {
  const PlacementView({
    super.key,
    required this.round,
    required this.color,
    required this.language,
    required this.onMistake,
    required this.onSolved,
  });

  final PlacementRound round;
  final Color color;
  final AppLanguage language;
  final VoidCallback onMistake;
  final VoidCallback onSolved;

  @override
  ConsumerState<PlacementView> createState() => _PlacementViewState();
}

class _PlacementViewState extends ConsumerState<PlacementView> {
  late final _game = PlacementGame(widget.round);
  int? _selected;
  int? _wrongTarget;

  /// Counts mistakes, so the same basket can wiggle twice in a row.
  int _mistakes = 0;

  void _play(SoundEffect effect) => ref.read(audioServiceProvider).play(effect);

  void _select(int piece) {
    _play(_selected == piece ? SoundEffect.drop : SoundEffect.lift);
    setState(() => _selected = _selected == piece ? null : piece);
  }

  void _place(int? piece, int target) {
    if (piece == null || _game.isDone) return;
    if (!_game.place(piece, target)) {
      setState(() {
        _wrongTarget = target;
        _mistakes++;
      });
      widget.onMistake();
      return;
    }
    _play(SoundEffect.drop);
    setState(() => _selected = _wrongTarget = null);
    if (_game.isDone) widget.onSolved();
  }

  Widget _face(int piece) => FaceView(
    widget.round.pieces[piece].face,
    color: widget.color,
    language: widget.language,
  );

  @override
  Widget build(BuildContext context) => TwoParts(
    first: _targets(),
    second: BestGrid(
      count: widget.round.pieces.length,
      // A placed piece leaves its gap, so the others do not jump about.
      builder: (i, size) =>
          _game.isPlaced(i) ? const SizedBox() : _piece(i, size),
    ),
  );

  Widget _piece(int i, Size size) {
    final selected = _selected == i;
    return Draggable<int>(
      key: ValueKey('piece_$i'),
      data: i,
      onDragStarted: () {
        _play(SoundEffect.lift);
        setState(() => _selected = null);
      },
      // Let go over nothing, so it slips back to where it was.
      onDraggableCanceled: (_, _) => _play(SoundEffect.previous),
      feedback: SizedBox.fromSize(
        size: size * 1.1,
        child: Material(type: MaterialType.transparency, child: _face(i)),
      ),
      childWhenDragging: Opacity(
        opacity: 0.2,
        child: Padding(padding: const EdgeInsets.all(8), child: _face(i)),
      ),
      child: Semantics(
        button: true,
        selected: selected,
        label: widget.round.pieces[i].face.label.of(widget.language),
        onTap: () => _select(i),
        child: GestureDetector(
          excludeFromSemantics: true,
          behavior: HitTestBehavior.opaque,
          onTap: () => _select(i),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            margin: const EdgeInsets.all(3),
            padding: const EdgeInsets.all(5),
            decoration: BoxDecoration(
              color: selected ? Colors.white : null,
              border: Border.all(
                color: selected ? widget.color : Colors.transparent,
                width: 4,
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: SizedBox.expand(child: _face(i)),
          ),
        ),
      ),
    );
  }

  Widget _targets() {
    final round = widget.round;
    final columns = round.boardColumns;
    if (columns == null) {
      return BestGrid(
        count: round.targets.length,
        builder: (i, _) => Padding(
          padding: const EdgeInsets.all(4),
          child: _target(i, round.isPuzzle ? _hole : _basket),
        ),
      );
    }
    final rows = round.targets.length ~/ columns;
    return Center(
      child: AspectRatio(
        aspectRatio: 1,
        child: Column(
          children: [
            for (var row = 0; row < rows; row++)
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = row * columns; i < (row + 1) * columns; i++)
                      Expanded(child: _target(i, _hole)),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _target(int i, Widget Function(int i, bool over) look) {
    final wrong = _wrongTarget == i;
    return DragTarget<int>(
      key: ValueKey('target_$i'),
      onAcceptWithDetails: (details) => _place(details.data, i),
      builder: (_, over, _) => Semantics(
        button: true,
        label: widget.round.targets[i].label.of(widget.language),
        onTap: () => _place(_selected, i),
        child: GestureDetector(
          excludeFromSemantics: true,
          behavior: HitTestBehavior.opaque,
          onTap: () => _place(_selected, i),
          child: Wiggle(
            key: ValueKey(wrong ? _mistakes : 0),
            active: wrong,
            child: look(i, over.isNotEmpty),
          ),
        ),
      ),
    );
  }

  /// A place in a puzzle: a faint hint until its piece arrives.
  Widget _hole(int i, bool over) {
    final placed = _game.piecesIn(i).firstOrNull;
    final board = widget.round.boardColumns != null;
    return Container(
      decoration: BoxDecoration(
        color: over ? widget.color.withValues(alpha: 0.2) : Colors.white,
        border: board && placed != null
            ? null
            : Border.all(color: widget.color.withValues(alpha: 0.4)),
        borderRadius: board ? null : BorderRadius.circular(20),
      ),
      child: FaceView(
        placed ?? widget.round.targets[i],
        color: widget.color,
        language: widget.language,
      ),
    );
  }

  /// A basket: its sign above, and what is already inside below.
  Widget _basket(int i, bool over) => Container(
    padding: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      color: over ? widget.color.withValues(alpha: 0.25) : Colors.white,
      border: Border.all(color: widget.color, width: 3),
      borderRadius: BorderRadius.circular(24),
    ),
    child: Column(
      children: [
        Expanded(
          flex: 3,
          child: SizedBox.expand(
            child: FaceView(
              widget.round.targets[i],
              color: widget.color,
              language: widget.language,
            ),
          ),
        ),
        Expanded(
          flex: 2,
          child: Row(
            children: [
              for (final face in _game.piecesIn(i))
                Expanded(
                  child: FaceView(
                    face,
                    color: widget.color,
                    language: widget.language,
                  ),
                ),
            ],
          ),
        ),
      ],
    ),
  );
}
