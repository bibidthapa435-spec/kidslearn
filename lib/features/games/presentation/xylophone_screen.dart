import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/strings_provider.dart';
import '../../../core/services/audio_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/child_widgets.dart';
import '../../../core/widgets/finished_view.dart';
import '../../../core/widgets/menu_widgets.dart';
import '../../../core/widgets/motion.dart';
import '../../progress/domain/activity.dart';
import '../../progress/presentation/progress_notifier.dart';
import '../domain/tunes.dart';

const _barColors = [
  Color(0xFFE5404A),
  Color(0xFFE8751A),
  Color(0xFFE0A100),
  Color(0xFF2B9655),
  Color(0xFF1AA0A8),
  Color(0xFF2F7DE1),
  Color(0xFF7B4FD0),
  Color(0xFFD6337C),
];

/// Eight bars to play freely, or to follow a star through a well-known tune.
class XylophoneScreen extends ConsumerStatefulWidget {
  const XylophoneScreen({super.key, required this.color});

  final Color color;

  @override
  ConsumerState<XylophoneScreen> createState() => _XylophoneScreenState();
}

class _XylophoneScreenState extends ConsumerState<XylophoneScreen> {
  // Read in initState: dispose is too late to use ref for the first time.
  late final AudioService _audio;

  /// Null is free play.
  Tune? _tune;
  int _step = 0;
  int? _struck;
  int _hits = 0;
  bool _finished = false;
  Timer? _ending;

  int? get _next => _tune == null || _step >= _tune!.steps.length
      ? null
      : _tune!.steps[_step];

  @override
  void initState() {
    super.initState();
    _audio = ref.read(audioServiceProvider);
    // Two tunes at once would be a noise.
    _audio.makingMusic = true;
  }

  @override
  void dispose() {
    _ending?.cancel();
    _audio
      ..makingMusic = false
      ..stop();
    super.dispose();
  }

  void _choose(Tune? tune) {
    _ending?.cancel();
    setState(() {
      _tune = tune;
      _step = 0;
    });
  }

  void _strike(int bar) {
    _audio.note(bar);
    final right = bar == _next;
    setState(() {
      _struck = bar;
      _hits++;
      if (right) _step++;
    });
    // Another bar is music too, so it is never a mistake.
    if (!right || _next != null) return;
    ref.read(progressProvider.notifier).completeSet(ActivityIds.music);
    _ending = Timer(
      const Duration(milliseconds: 1100),
      () => setState(() => _finished = true),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) {
      return FinishedView(
        tune: SoundEffect.victory,
        onAgain: () => setState(() {
          _finished = false;
          _step = 0;
        }),
      );
    }
    final strings = ref.watch(stringsProvider);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.2,
              child: ScreenHeader(
                title: strings.xylophone,
                color: widget.color,
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Row(
                  children: [
                    for (final tune in [null, ...Tune.values])
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 5),
                        child: Semantics(
                          selected: tune == _tune,
                          label: strings.tune(tune),
                          child: SizedBox.square(
                            dimension: 68,
                            child: TapCard(
                              key: ValueKey('tune_${tune?.name}'),
                              sound: SoundEffect.select,
                              padding: const EdgeInsets.all(8),
                              color: tune == _tune
                                  ? const Color(0xFFFFD98A)
                                  : Colors.white,
                              onTap: () => _choose(tune),
                              child: EmojiPicture(tune?.picture ?? '🎵'),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: LayoutBuilder(
                  builder: (_, box) => _bars(box.maxWidth > box.maxHeight),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Low notes are long, as on a real one. On a tall screen they lie at the
  /// bottom, so that higher sounds are higher up.
  Widget _bars(bool wide) {
    Widget bar(int i) {
      final size = 1 - i * 0.05;
      return Expanded(
        child: FractionallySizedBox(
          widthFactor: wide ? null : size,
          heightFactor: wide ? size : null,
          child: Padding(padding: const EdgeInsets.all(3), child: _bar(i)),
        ),
      );
    }

    final bars = [for (var i = 0; i < 8; i++) bar(i)];
    return wide
        ? Row(children: bars)
        : Column(children: bars.reversed.toList());
  }

  Widget _bar(int i) {
    final color = _barColors[i];
    final name = ref.read(stringsProvider).noteNames[i];
    return Semantics(
      button: true,
      label: name,
      excludeSemantics: true,
      onTap: () => _strike(i),
      child: Listener(
        // At the first touch, because music cannot wait for the finger to lift.
        onPointerDown: (_) => _strike(i),
        child: Strike(
          count: i == _struck ? _hits : 0,
          child: Beckon(
            key: ValueKey(i == _next ? _step : -1),
            active: i == _next,
            child: DecoratedBox(
              key: ValueKey('bar_$i'),
              decoration: BoxDecoration(
                gradient: AppColors.glossy(color),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: Colors.white, width: 3),
              ),
              child: Center(
                child: SizedBox.square(
                  dimension: 40,
                  child: i == _next
                      ? const FittedBox(
                          child: Icon(
                            Icons.star_rounded,
                            color: Color(0xFFFFE27A),
                            shadows: [Shadow(blurRadius: 3)],
                          ),
                        )
                      : EmojiPicture(name, color: Colors.white),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
