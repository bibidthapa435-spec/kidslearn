import 'package:material_ui/material_ui.dart';

import '../../../core/services/sound_effect.dart';
import '../../../core/widgets/child_widgets.dart';
import '../../../core/widgets/motion.dart';
import '../../settings/domain/app_settings.dart';
import '../domain/rounds.dart';
import 'best_grid.dart';
import 'face_view.dart';

/// Shows a question and large answers to touch.
class ChoiceView extends StatefulWidget {
  const ChoiceView({
    super.key,
    required this.round,
    required this.color,
    required this.language,
    required this.onMistake,
    required this.onSolved,
  });

  final ChoiceRound round;
  final Color color;
  final AppLanguage language;
  final VoidCallback onMistake;
  final VoidCallback onSolved;

  @override
  State<ChoiceView> createState() => _ChoiceViewState();
}

class _ChoiceViewState extends State<ChoiceView> {
  final _wrong = <int>{};
  bool _solved = false;

  void _choose(int index) {
    if (_solved) return;
    if (index != widget.round.answer) {
      setState(() => _wrong.add(index));
      widget.onMistake();
      return;
    }
    setState(() => _solved = true);
    widget.onSolved();
  }

  @override
  Widget build(BuildContext context) {
    final round = widget.round;
    return TwoParts(
      first: Semantics(
        label: round.prompt.label.of(widget.language),
        image: true,
        child: Container(
          padding: const EdgeInsets.all(12),
          decoration: BoxDecoration(
            color: widget.color.withValues(alpha: 0.12),
            borderRadius: BorderRadius.circular(28),
          ),
          child: FaceView(
            round.prompt,
            color: widget.color,
            language: widget.language,
          ),
        ),
      ),
      second: BestGrid(
        count: round.choices.length,
        builder: (index, _) {
          final wrong = _wrong.contains(index);
          final face = round.choices[index];
          return Padding(
            padding: const EdgeInsets.all(6),
            child: Wiggle(
              active: wrong,
              child: Semantics(
                label: face.label.of(widget.language),
                child: TapCard(
                  key: ValueKey('choice_$index'),
                  sound: SoundEffect.select,
                  color: _solved && index == round.answer
                      ? const Color(0xFFCDEFC2)
                      : Colors.white,
                  onTap: () => _choose(index),
                  child: Opacity(
                    opacity: wrong ? 0.35 : 1,
                    child: SizedBox.expand(
                      child: FaceView(
                        face,
                        color: widget.color,
                        language: widget.language,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}
