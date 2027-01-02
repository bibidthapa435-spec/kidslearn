import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/strings_provider.dart';
import '../../../core/services/audio_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/child_widgets.dart';
import '../../../core/widgets/finished_view.dart';
import '../../../core/widgets/menu_widgets.dart';
import '../../content/domain/learning_item.dart';
import '../../learning/presentation/item_visual_view.dart';
import '../../progress/presentation/progress_notifier.dart';
import '../../progress/presentation/reward_sounds.dart';
import '../../settings/domain/app_settings.dart';
import '../../settings/presentation/settings_notifier.dart';
import '../domain/letter_strokes.dart';
import '../domain/trace_items.dart';
import '../domain/trace_scorer.dart';
import 'drawing_board.dart';
import 'glyph.dart';
import 'letter_painter.dart';
import 'stroke_letter.dart';

class TraceScreen extends ConsumerStatefulWidget {
  const TraceScreen({
    super.key,
    required this.items,
    required this.startAt,
    required this.color,
  });

  final List<LearningItem> items;
  final int startAt;
  final Color color;

  @override
  ConsumerState<TraceScreen> createState() => _TraceScreenState();
}

class _TraceScreenState extends ConsumerState<TraceScreen> {
  late final AudioService _audio = ref.read(audioServiceProvider);
  final _drawing = DrawingController();
  late int _index = widget.startAt;

  /// Set for letters whose strokes are known. The others are judged by how
  /// much of them is rubbed over.
  StrokeLetter? _letter;
  TraceScorer? _scorer;
  GlyphShape? _shape;

  /// The letter is drawn once measured, so it never changes size on screen.
  bool _ready = false;
  bool _done = false;
  double _side = 1;
  Offset? _finger;

  /// Counts the times the hand has shown the way. Null while it is not needed.
  int? _demo = 0;
  Timer? _idle;

  LearningItem get _item => widget.items[_index];
  Color get _color => AppColors.candy(_index);

  AppLanguage get _language => switch (_item.visual) {
    LetterVisual() =>
      _item.id.startsWith('english_')
          ? AppLanguage.english
          : AppLanguage.nepali,
    _ => ref.read(settingsProvider).language,
  };

  String get _glyph => glyphOf(_item, _language);

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _idle?.cancel();
    _audio.stop();
    _drawing.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final glyph = _glyph;
    _scorer = null;
    _shape = null;
    _letter = hasStrokes(glyph) ? StrokeLetter(glyph) : null;
    _ready = _letter != null;
    _speak();
    _showTheWay();
    if (_ready) return;
    GlyphShape? shape;
    try {
      shape = await ref.read(glyphMeasurerProvider)(glyph);
    } catch (error) {
      // The letter can still be traced; it just cannot be marked as finished.
      debugPrint('Could not measure $glyph: $error');
    }
    // The child may already have moved on to another letter.
    if (!mounted || glyph != _glyph) return;
    setState(() {
      _ready = true;
      _shape = shape;
      if (shape != null) _scorer = TraceScorer(shape.points);
    });
  }

  Future<void> _speak() => _audio.speak(
    _language == AppLanguage.nepali ? _item.spokenNepali : _item.spokenEnglish,
    _language,
    clip: _item.clip,
  );

  /// The hand shows a stroke now, and again whenever a child has stopped.
  void _showTheWay() {
    _idle?.cancel();
    if (_letter == null) return;
    _demo = (_demo ?? 0) + 1;
    _idle = Timer(const Duration(seconds: 7), () {
      if (_finger == null && !_done) setState(_showTheWay);
    });
  }

  void _show(int index) {
    setState(() {
      _index = index;
      _done = false;
      _drawing.clear();
      _load();
    });
  }

  void _clear() {
    _drawing.clear();
    _scorer?.clear();
    setState(() {
      _letter?.clear();
      _done = false;
      _showTheWay();
    });
  }

  Offset _toBox(Offset at) => at * (traceBox / _side);

  void _touch(Offset at, {bool first = false}) {
    final point = _finger = _toBox(at);
    if (first) {
      _idle?.cancel();
      setState(() => _demo = null);
    }
    final target = Point(point.dx, point.dy);
    first ? _scorer?.begin(target) : _scorer?.add(target);
    final letter = _letter;
    if (letter == null || _done || !letter.follow(point)) return;
    // Each stroke rings one note higher.
    _audio.note((letter.current - 1).clamp(0, 7));
    if (letter.isComplete) _finish();
  }

  void _lift() {
    setState(() => _finger = null);
    if (_letter == null) {
      if (!_done && (_scorer?.isComplete ?? false)) _finish();
      return;
    }
    // The strokes of the letter are kept apart from what the finger drew.
    _drawing.clear();
    if (!_done) setState(_showTheWay);
  }

  void _finish() {
    _idle?.cancel();
    setState(() {
      _done = true;
      _demo = null;
    });
    ref.read(progressProvider.notifier).completeSet(traceProgressId(_item));
    _audio.rewarded(ref.read(rewardSoundsProvider));
    _speak();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          ScreenHeader(title: _glyph, color: _color),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
              child: LayoutBuilder(
                builder: (context, box) {
                  if (box.maxWidth > box.maxHeight * 1.2) {
                    return Row(
                      children: [
                        if (box.maxWidth > box.maxHeight + 330)
                          Expanded(child: _girl()),
                        Expanded(flex: 2, child: _board()),
                        const SizedBox(width: 12),
                        SizedBox(width: 136, child: _buttons()),
                      ],
                    );
                  }
                  final room = box.maxHeight - box.maxWidth - 80;
                  return Column(
                    children: [
                      Expanded(child: _board()),
                      if (room > 90)
                        SizedBox(
                          height: min(room, 190),
                          child: Row(
                            children: [
                              Expanded(child: _girl()),
                              Expanded(child: _picture()),
                            ],
                          ),
                        ),
                      const SizedBox(height: 12),
                      _buttons(),
                    ],
                  );
                },
              ),
            ),
          ),
        ],
      ),
    ),
  );

  Widget _board() {
    final strings = ref.watch(stringsProvider);
    return Center(
      child: AspectRatio(
        aspectRatio: 1,
        child: LayoutBuilder(
          builder: (context, box) {
            _side = box.maxWidth;
            return Stack(
              clipBehavior: Clip.none,
              children: [
                Positioned.fill(
                  child: Semantics(
                    label: _glyph,
                    child: DrawingBoard(
                      controller: _drawing,
                      color: _color,
                      strokeWidth: _side * 0.17,
                      letter: switch ((_ready, _letter)) {
                        (false, _) => const _Nothing(),
                        (_, final letter?) => StrokeLetterPainter(
                          letter,
                          _color,
                          _drawing,
                          () => _finger,
                        ),
                        _ => GlyphLetterPainter(
                          _glyph,
                          _shape,
                          _color,
                          _drawing,
                          () => _finger,
                        ),
                      },
                      onStart: (at) => _touch(at, first: true),
                      onMove: _touch,
                      onEnd: _lift,
                    ),
                  ),
                ),
                if ((_demo, _letter) case (final demo?, final letter?)
                    when !letter.isComplete)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: _Hand(
                        key: ValueKey(demo),
                        letter: letter,
                        scale: _side / traceBox,
                      ),
                    ),
                  ),
                if (_done)
                  Positioned.fill(
                    child: IgnorePointer(
                      child: FittedBox(
                        child: Column(
                          children: [
                            const PoppingStar(size: 160),
                            Text(
                              strings.greatJob,
                              style: Theme.of(context).textTheme.headlineMedium,
                            ),
                            const NewBadge(),
                          ],
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }

  /// The teacher, who sings when the letter is done. Touching her says it.
  Widget _girl() => GestureDetector(
    onTap: () {
      _audio.tap();
      _speak();
    },
    child: Image.asset(
      'assets/images/${_done ? 'girl_sing' : 'girl_talk'}.webp',
      gaplessPlayback: true,
      alignment: Alignment.bottomCenter,
      excludeFromSemantics: true,
    ),
  );

  /// The word that starts with the letter.
  Widget _picture() => switch (_item.visual) {
    LetterVisual(:final example?) => Padding(
      padding: const EdgeInsets.all(12),
      child: SizedBox.expand(
        child: ItemVisualView(
          visual: example,
          color: _color,
          language: _language,
        ),
      ),
    ),
    NumberVisual(:final value) when value <= 10 => ObjectCounters(value),
    _ => const SizedBox(),
  };

  Widget _buttons() {
    final strings = ref.watch(stringsProvider);
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        RoundButton(
          label: strings.previous,
          icon: Icons.chevron_left_rounded,
          sound: SoundEffect.previous,
          color: widget.color,
          onPressed: _index == 0 ? null : () => _show(_index - 1),
        ),
        RoundButton(
          label: strings.listen,
          icon: null,
          color: widget.color,
          onPressed: _speak,
        ),
        RoundButton(
          label: strings.clear,
          icon: Icons.replay_rounded,
          sound: SoundEffect.clear,
          color: widget.color,
          onPressed: _clear,
        ),
        RoundButton(
          label: strings.next,
          icon: Icons.chevron_right_rounded,
          sound: SoundEffect.next,
          color: widget.color,
          filled: true,
          onPressed: _index == widget.items.length - 1
              ? null
              : () => _show(_index + 1),
        ),
      ],
    );
  }
}

/// A hand that writes the next stroke twice, and goes away.
class _Hand extends StatelessWidget {
  const _Hand({super.key, required this.letter, required this.scale});

  final StrokeLetter letter;
  final double scale;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return const SizedBox();
    final line = letter.strokes[letter.current];
    final from = letter.done;
    final size = traceBox * 0.34 * scale;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 2),
      duration: const Duration(milliseconds: 4400),
      builder: (_, t, child) {
        if (t == 2) return const SizedBox();
        final part = t % 1;
        final along = Curves.easeInOut.transform((part / 0.8).clamp(0, 1));
        final at = line.getTangentForOffset(
          from + (line.length - from) * along,
        )!;
        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              // The tip of the finger is near the top left of the picture.
              left: at.position.dx * scale - size * 0.14,
              top: at.position.dy * scale - size * 0.05,
              width: size,
              height: size,
              child: Opacity(
                opacity: (min(part, 1 - part) * 8).clamp(0, 1),
                child: child,
              ),
            ),
          ],
        );
      },
      child: Image.asset(
        'assets/images/home/hand.webp',
        alignment: Alignment.topLeft,
        excludeFromSemantics: true,
      ),
    );
  }
}

/// Shown for the moment before a letter has been measured.
class _Nothing extends CustomPainter {
  const _Nothing();

  @override
  void paint(Canvas canvas, Size size) {}

  @override
  bool shouldRepaint(_Nothing old) => false;
}
