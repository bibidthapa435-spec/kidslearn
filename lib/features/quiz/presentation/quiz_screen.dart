import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/strings_provider.dart';
import '../../../core/services/audio_output.dart';
import '../../../core/services/audio_service.dart';
import '../../../core/widgets/child_widgets.dart';
import '../../../core/widgets/finished_view.dart';
import '../../../core/widgets/menu_widgets.dart';
import '../../../core/widgets/motion.dart';
import '../../content/domain/learning_item.dart';
import '../../learning/presentation/item_visual_view.dart';
import '../../progress/presentation/progress_notifier.dart';
import '../../settings/domain/app_settings.dart';
import '../../settings/presentation/settings_notifier.dart';
import '../../tracing/presentation/glyph.dart';
import '../domain/quiz.dart';
import 'balloon.dart';

/// Seeded in tests so that rounds are predictable.
final randomProvider = Provider<Random>((ref) => Random());

/// How long a child may think before the answer is pointed out.
const hintAfter = Duration(seconds: 9);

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
    this.balloons = false,
    this.tune = SoundEffect.finish,
  });

  final String progressId;
  final String title;
  final Color color;
  final List<List<LearningItem>> pools;
  final int choices;

  /// The language the words are spoken and written in.
  final AppLanguage language;

  /// Shows the choices on balloons to burst.
  final bool balloons;

  /// Heard when every question is answered. A game or a level has its own.
  final SoundEffect tune;

  @override
  ConsumerState<QuizScreen> createState() => _QuizScreenState();
}

class _QuizScreenState extends ConsumerState<QuizScreen> {
  // Read in initState: dispose is too late to use ref for the first time.
  late final AudioService _audio;
  late List<QuizRound> _rounds;
  int _index = 0;
  bool _answered = false;
  bool _finished = false;
  final _wrong = <String>{};
  Timer? _advance;
  Timer? _idle;
  bool _hint = false;

  QuizRound get _round => _rounds[_index];
  bool get _nepali => widget.language == AppLanguage.nepali;

  @override
  void initState() {
    super.initState();
    _audio = ref.read(audioServiceProvider);
    _start();
  }

  @override
  void dispose() {
    _advance?.cancel();
    _idle?.cancel();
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
    if (_rounds.isNotEmpty) _show();
  }

  /// A new question pops up, and is asked.
  void _show() {
    _audio.play(SoundEffect.question);
    _ask();
  }

  void _ask() {
    _say();
    _idle?.cancel();
    _idle = Timer(hintAfter, () {
      _audio.play(SoundEffect.hint);
      setState(() => _hint = true);
      _say();
    });
  }

  void _askAgain() {
    _audio.tap();
    _ask();
  }

  void _say() => _audio.speak(
    _nepali ? _round.answer.spokenNepali : _round.answer.spokenEnglish,
    widget.language,
    clip: _round.answer.clip,
  );

  void _turnSoundOn() {
    final settings = ref.read(settingsProvider.notifier);
    _audio.toggled(() => settings.setSound(soundOn: true, voiceOn: true));
    _ask();
  }

  void _choose(LearningItem item) {
    if (_answered) return;
    final right = item == _round.answer;
    if (widget.balloons) {
      _audio.play(right ? SoundEffect.balloon : SoundEffect.select);
    }
    if (!right) {
      _wrong.add(item.id);
      final helps = !_hint && _wrong.length >= 2;
      setState(() => _hint = _hint || helps);
      _audio.wrong();
      if (helps) _audio.play(SoundEffect.hint);
      _ask();
      return;
    }
    _idle?.cancel();
    setState(() {
      _answered = true;
      _hint = false;
    });
    _audio.correct();
    // Saved before the pause, so leaving early cannot lose the star.
    if (_index == _rounds.length - 1) {
      ref.read(progressProvider.notifier).completeSet(widget.progressId);
    }
    _advance = Timer(const Duration(milliseconds: 1200), _next);
  }

  void _next() {
    if (_index == _rounds.length - 1) {
      setState(() => _finished = true);
      return;
    }
    setState(() {
      _index++;
      _answered = false;
      _wrong.clear();
    });
    _show();
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) {
      return FinishedView(tune: widget.tune, onAgain: () => setState(_start));
    }
    final strings = ref.watch(stringsProvider);
    final text = Theme.of(context).textTheme;
    final soundOn = ref.watch(settingsProvider.select((s) => s.canHearVoice));
    final hasVoice =
        ref.watch(voiceMatchProvider(widget.language)).value != VoiceMatch.none;
    // This activity is played by ear, so silence has to be explained.
    final (feedback, sign) = _answered
        ? (strings.greatJob, null)
        : _wrong.isNotEmpty
        ? (strings.tryAgain, null)
        : !soundOn
        ? (strings.soundIsOff, Icons.volume_off_rounded)
        : !hasVoice
        ? (strings.noVoice(widget.language), Icons.voice_over_off_rounded)
        : ('', null);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // The pictures need the room more than a very large title does.
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.2,
              child: ScreenHeader(title: widget.title, color: widget.color),
            ),
            if (_rounds.isNotEmpty) ...[
              FilledButton.icon(
                key: const ValueKey('ask'),
                style: FilledButton.styleFrom(
                  backgroundColor: widget.color,
                  minimumSize: const Size(220, 72),
                  textStyle: text.headlineMedium,
                  iconSize: 36,
                ),
                onPressed: soundOn ? _askAgain : _turnSoundOn,
                icon: const SpeakerIcon(),
                label: Text(
                  _nepali ? _round.answer.nepali : _round.answer.english,
                ),
              ),
              SizedBox(
                height: 48,
                child: Center(
                  child: FittedBox(
                    child: Row(
                      children: [
                        if (sign != null) ...[
                          Icon(sign, size: 28),
                          const SizedBox(width: 8),
                        ],
                        Text(feedback, style: text.titleLarge),
                      ],
                    ),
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
    final name = _nepali ? item.nepali : item.english;
    if (widget.balloons) {
      return Beckon(
        active: _hint && item == _round.answer,
        child: Wiggle(
          active: _wrong.contains(item.id),
          child: Semantics(
            label: name,
            button: true,
            child: Opacity(
              opacity: _wrong.contains(item.id) ? 0.35 : 1,
              child: Balloon(
                // A new round brings new balloons, even for the same letter.
                key: ValueKey('$_index ${item.id}'),
                label: glyphOf(item, widget.language),
                index: _round.choices.indexOf(item) + _index,
                popped: right,
                onTap: () => _choose(item),
              ),
            ),
          ),
        ),
      );
    }
    return Beckon(
      active: _hint && item == _round.answer,
      child: Wiggle(
        active: _wrong.contains(item.id),
        child: Semantics(
          label: name,
          child: TapCard(
            key: ValueKey(item.id),
            sound: SoundEffect.select,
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
      ),
    );
  }
}
