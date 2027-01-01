import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/strings_provider.dart';
import '../../../core/services/app_audio.dart';
import '../../../core/widgets/child_widgets.dart';
import '../../../core/widgets/finished_view.dart';
import '../../../core/widgets/menu_widgets.dart';
import '../../content/domain/learning_item.dart';
import '../../learning/presentation/item_visual_view.dart';
import '../../progress/presentation/progress_notifier.dart';
import '../../settings/domain/app_settings.dart';
import '../domain/quiz.dart';

/// Seeded in tests so that rounds are predictable.
final randomProvider = Provider<Random>((ref) => Random());

/// Says a word and asks the child to touch its picture.
class QuizScreen extends ConsumerStatefulWidget {
  const QuizScreen({
    super.key,
    required this.progressId,
    required this.title,
    required this.color,
    required this.pools,
    required this.choices,
    required this.language,
  });

  final String progressId;
  final String title;
  final Color color;
  final List<List<LearningItem>> pools;
  final int choices;

  /// The language the words are spoken and written in.
  final AppLanguage language;

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  // Read in initState: dispose is too late to use ref for the first time.
  late final AppAudio _audio;
  late List<QuizRound> _rounds;
  int _index = 0;
  bool _answered = false;
  bool _finished = false;
  final _wrong = <String>{};
  Timer? _advance;

  QuizRound get _round => _rounds[_index];
  bool get _nepali => widget.language == AppLanguage.nepali;

  @override
  void initState() {
    super.initState();
    _audio = ref.read(appAudioProvider);
    _start();
  }

  @override
  void dispose() {
    _advance?.cancel();
    _audio.stop();
    super.dispose();
  }

  void _start() {
    _rounds = buildQuiz(
      widget.pools,
      choices: widget.choices,
      random: ref.read(randomProvider),
    );
    _index = 0;
    _answered = false;
    _finished = false;
    _wrong.clear();
    if (_rounds.isNotEmpty) _ask();
  }

  void _ask() => _audio.speak(
    _nepali ? _round.answer.spokenNepali : _round.answer.spokenEnglish,
    widget.language,
  );

  void _choose(LearningItem item) {
    if (_answered) return;
    if (item != _round.answer) {
      setState(() => _wrong.add(item.id));
      _ask();
      return;
    }
    setState(() => _answered = true);
    _audio.success();
    _advance = Timer(const Duration(milliseconds: 1200), _next);
  }

  void _next() {
    if (_index == _rounds.length - 1) {
      setState(() => _finished = true);
      ref.read(progressProvider.notifier).completeSet(widget.progressId);
      return;
    }
    setState(() {
      _index++;
      _answered = false;
      _wrong.clear();
    });
    _ask();
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) return FinishedView(onAgain: () => setState(_start));
    final strings = ref.watch(stringsProvider);
    final text = Theme.of(context).textTheme;
    final feedback = _answered
        ? strings.greatJob
        : _wrong.isEmpty
        ? ''
        : strings.tryAgain;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(title: widget.title, color: widget.color),
            if (_rounds.isNotEmpty) ...[
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: widget.color,
                  minimumSize: const Size(220, 72),
                  textStyle: text.headlineMedium,
                  iconSize: 36,
                ),
                onPressed: _ask,
                icon: const Icon(Icons.volume_up_rounded),
                label: Text(
                  _nepali ? _round.answer.nepali : _round.answer.english,
                ),
              ),
              SizedBox(
                height: 48,
                child: Center(
                  child: FittedBox(
                    child: Text(feedback, style: text.titleLarge),
                  ),
                ),
              ),
              Expanded(child: _choices()),
              Padding(
                padding: const EdgeInsets.all(12),
                child: LinearProgressIndicator(
                  value: _index / _rounds.length,
                  minHeight: 12,
                  color: widget.color,
                  backgroundColor: Colors.white,
                  borderRadius: BorderRadius.circular(6),
                  semanticsLabel: '${_index + 1} / ${_rounds.length}',
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _choices() => LayoutBuilder(
    builder: (context, box) {
      final count = _round.choices.length;
      // One row when wide, otherwise two columns, so nothing needs scrolling.
      final columns = box.maxWidth > box.maxHeight * 1.3
          ? count
          : count == 2
          ? 1
          : 2;
      final rows = (count / columns).ceil();
      return Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Column(
          children: [
            for (var row = 0; row < rows; row++)
              Expanded(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = row * columns; i < (row + 1) * columns; i++)
                      Expanded(
                        child: i < count
                            ? Padding(
                                padding: const EdgeInsets.all(6),
                                child: _choice(_round.choices[i]),
                              )
                            : const SizedBox(),
                      ),
                  ],
                ),
              ),
          ],
        ),
      );
    },
  );

  Widget _choice(LearningItem item) {
    final visual = item.visual;
    final right = _answered && item == _round.answer;
    return _Wiggle(
      active: _wrong.contains(item.id),
      child: Semantics(
        label: _nepali ? item.nepali : item.english,
        child: TapCard(
          key: ValueKey(item.id),
          color: right ? const Color(0xFFCDEFC2) : Colors.white,
          onTap: () => _choose(item),
          child: Opacity(
            opacity: _wrong.contains(item.id) ? 0.35 : 1,
            child: SizedBox.expand(
              child: ItemVisualView(
                // A letter question is answered by its picture, not the letter.
                visual: visual is LetterVisual ? visual.example! : visual,
                color: widget.color,
                language: widget.language,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A gentle shake that says "not that one" without any penalty.
class _Wiggle extends StatelessWidget {
  const _Wiggle({required this.active, required this.child});

  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: active ? 1 : 0),
    duration: Duration(
      milliseconds: active && !MediaQuery.disableAnimationsOf(context)
          ? 400
          : 0,
    ),
    builder: (_, t, child) => Transform.translate(
      offset: Offset(sin(t * pi * 4) * 8 * (1 - t), 0),
      child: child,
    ),
    child: child,
  );
}
