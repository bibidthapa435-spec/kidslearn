import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/strings_provider.dart';
import '../../../core/services/audio_service.dart';
import '../../../core/widgets/child_widgets.dart';
import '../../../core/widgets/finished_view.dart';
import '../../../core/widgets/menu_widgets.dart';
import '../../content/domain/learning_level.dart';
import '../../progress/presentation/progress_notifier.dart';
import '../../quiz/presentation/quiz_screen.dart' show randomProvider;
import '../../settings/domain/app_settings.dart';
import '../data/montessori_content.dart';
import '../domain/face.dart';
import '../domain/montessori_activity.dart';
import '../domain/round_builder.dart';
import '../domain/rounds.dart';
import 'choice_view.dart';
import 'placement_view.dart';

/// Plays the rounds of one activity, then gives its star. There is no clock,
/// and a mistake costs nothing.
class RoundsScreen extends ConsumerStatefulWidget {
  const RoundsScreen({
    super.key,
    required this.activity,
    required this.step,
    required this.title,
    required this.color,
    required this.language,
  });

  final MontessoriActivity activity;
  final LearningLevel step;
  final String title;
  final Color color;
  final AppLanguage language;

  @override
  ConsumerState<RoundsScreen> createState() => _RoundsScreenState();
}

class _RoundsScreenState extends ConsumerState<RoundsScreen> {
  late final AudioService _audio;
  late List<ActivityRound> _rounds;
  int _index = 0;
  bool _solved = false;
  bool _mistake = false;
  bool _finished = false;
  Timer? _advance;

  ActivityRound get _round => _rounds[_index];

  @override
  void initState() {
    super.initState();
    _audio = ref.read(audioServiceProvider);
    _start();
  }

  @override
  void dispose() {
    _advance?.cancel();
    _audio.stop();
    super.dispose();
  }

  void _start() {
    _rounds = RoundBuilder(
      montessoriContent,
      ref.read(randomProvider),
    ).build(widget.activity, widget.step);
    _index = 0;
    _solved = _mistake = _finished = false;
    _show();
  }

  void _say(Say say) => _audio.speak(say.of(widget.language), widget.language);

  void _ask() => _say(_round.instruction);

  /// A new question pops up, and is asked.
  void _show() {
    _audio.play(SoundEffect.question);
    _ask();
  }

  void _onMistake() {
    setState(() => _mistake = true);
    _audio.wrong();
  }

  void _onSolved() {
    if (_solved) return;
    setState(() => _solved = true);
    _audio.correct();
    if (_round case ChoiceRound(:final choices, :final answer)) {
      _say(choices[answer].label);
    }
    // Saved before the pause, so leaving early cannot lose the star.
    if (_index == _rounds.length - 1) {
      ref
          .read(progressProvider.notifier)
          .completeSet(widget.activity.idFor(widget.step));
    }
    // Time for the chime, and then the name of the answer.
    _advance = Timer(const Duration(milliseconds: 2000), _next);
  }

  void _next() {
    if (_index == _rounds.length - 1) {
      setState(() => _finished = true);
      return;
    }
    setState(() {
      _index++;
      _solved = _mistake = false;
    });
    _show();
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) {
      return FinishedView(
        tune: SoundEffect.level,
        onAgain: () => setState(_start),
      );
    }
    final strings = ref.watch(stringsProvider);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // The activity needs the room more than a very large title does.
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.2,
              child: ScreenHeader(title: widget.title, color: widget.color),
            ),
            SizedBox(
              height: 64,
              child: Row(
                children: [
                  const SizedBox(width: 12),
                  RoundButton(
                    label: strings.listen,
                    icon: null,
                    color: widget.color,
                    filled: true,
                    onPressed: _ask,
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: Semantics(
                        liveRegion: true,
                        child: Text(
                          _solved
                              ? strings.greatJob
                              : _mistake
                              ? strings.tryAgain
                              : _round.instruction.of(widget.language),
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
              ),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 8, 12, 0),
                // A new key for each round starts it fresh.
                child: switch (_round) {
                  final ChoiceRound round => ChoiceView(
                    key: ObjectKey(round),
                    round: round,
                    color: widget.color,
                    language: widget.language,
                    onMistake: _onMistake,
                    onSolved: _onSolved,
                  ),
                  final PlacementRound round => PlacementView(
                    key: ObjectKey(round),
                    round: round,
                    color: widget.color,
                    language: widget.language,
                    onMistake: _onMistake,
                    onSolved: _onSolved,
                  ),
                },
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: LinearProgressIndicator(
                value: (_index + (_solved ? 1 : 0)) / _rounds.length,
                minHeight: 12,
                color: widget.color,
                backgroundColor: Colors.white,
                borderRadius: BorderRadius.circular(6),
                semanticsLabel: '${_index + 1} / ${_rounds.length}',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
