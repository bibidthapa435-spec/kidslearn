import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/strings_provider.dart';
import '../../../core/services/audio_service.dart';
import '../../../core/widgets/child_widgets.dart';
import '../../../core/widgets/finished_view.dart';
import '../../../core/widgets/menu_widgets.dart';
import '../../content/domain/learning_item.dart';
import '../../progress/presentation/progress_notifier.dart';
import '../../settings/domain/app_settings.dart';
import '../../settings/presentation/settings_notifier.dart';
import '../domain/trace_items.dart';
import '../domain/trace_scorer.dart';
import 'drawing_board.dart';
import 'glyph.dart';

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
  TraceScorer? _scorer;
  Rect? _ink;

  /// The letter is drawn once measured, so it never changes size on screen.
  bool _measured = false;
  bool _done = false;
  double _side = 1;

  LearningItem get _item => widget.items[_index];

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
    _audio.stop();
    _drawing.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    final glyph = _glyph;
    _scorer = null;
    _ink = null;
    _measured = false;
    _speak();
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
      _measured = true;
      _ink = shape?.ink;
      if (shape != null) _scorer = TraceScorer(shape.points);
    });
  }

  void _speak() => _audio.speak(
    _language == AppLanguage.nepali ? _item.spokenNepali : _item.spokenEnglish,
    _language,
  );

  void _show(int index) {
    setState(() {
      _index = index;
      _done = false;
      _drawing.clear();
    });
    _load();
  }

  void _clear() {
    _drawing.clear();
    _scorer?.clear();
    setState(() => _done = false);
  }

  Point<double> _toBox(Offset at) =>
      Point(at.dx * traceBox / _side, at.dy * traceBox / _side);

  void _checkFinished() {
    if (_done || !(_scorer?.isComplete ?? false)) return;
    setState(() => _done = true);
    ref.read(progressProvider.notifier).completeSet(traceProgressId(_item));
    _audio.star(newBadge: ref.read(newBadgeProvider) != null);
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final board = Center(
      child: AspectRatio(
        aspectRatio: 1,
        child: LayoutBuilder(
          builder: (context, box) {
            _side = box.maxWidth;
            return Stack(
              children: [
                Positioned.fill(
                  child: Semantics(
                    label: _glyph,
                    child: DrawingBoard(
                      controller: _drawing,
                      color: widget.color,
                      strokeWidth: _side * 0.11,
                      background: _measured
                          ? _GlyphPainter(_glyph, widget.color, _ink)
                          : null,
                      onStart: (at) => _scorer?.begin(_toBox(at)),
                      onMove: (at) => _scorer?.add(_toBox(at)),
                      onEnd: _checkFinished,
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
    final buttons = Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        RoundButton(
          label: strings.previous,
          icon: Icons.chevron_left_rounded,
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
          color: widget.color,
          onPressed: _clear,
        ),
        RoundButton(
          label: strings.next,
          icon: Icons.chevron_right_rounded,
          color: widget.color,
          filled: true,
          onPressed: _index == widget.items.length - 1
              ? null
              : () => _show(_index + 1),
        ),
      ],
    );
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(title: _glyph, color: widget.color),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: LayoutBuilder(
                  builder: (context, box) => box.maxWidth > box.maxHeight * 1.2
                      ? Row(
                          children: [
                            Expanded(child: board),
                            const SizedBox(width: 12),
                            SizedBox(width: 136, child: buttons),
                          ],
                        )
                      : Column(
                          children: [
                            Expanded(child: board),
                            const SizedBox(height: 12),
                            buttons,
                          ],
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _GlyphPainter extends CustomPainter {
  const _GlyphPainter(this.glyph, this.color, this.ink);

  final String glyph;
  final Color color;
  final Rect? ink;

  @override
  void paint(Canvas canvas, Size size) {
    // A page from an exercise book.
    final line = Paint()
      ..color = const Color(0xFFCDE6F7)
      ..strokeWidth = 2;
    for (var i = 1; i < 12; i++) {
      final y = size.height * i / 12;
      canvas.drawLine(Offset(0, y), Offset(size.width, y), line);
    }
    final margin = size.width * 0.07;
    canvas.drawLine(
      Offset(margin, 0),
      Offset(margin, size.height),
      Paint()
        ..color = const Color(0xFFF7B5B5)
        ..strokeWidth = 2,
    );
    paintGlyph(
      canvas,
      glyph,
      Color.lerp(Colors.white, color, 0.25)!,
      size.shortestSide,
      ink: ink,
    );
  }

  @override
  bool shouldRepaint(_GlyphPainter old) =>
      old.glyph != glyph || old.color != color || old.ink != ink;
}
