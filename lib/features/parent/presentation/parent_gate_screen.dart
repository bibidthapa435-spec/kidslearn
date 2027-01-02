import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/audio_service.dart';
import '../../../core/widgets/menu_widgets.dart';
import '../../quiz/presentation/quiz_screen.dart' show randomProvider;
import '../domain/parent_question.dart';
import 'parent_dashboard_screen.dart';
import 'parent_settings_screen.dart';
import 'parent_strings.dart';
import 'parent_widgets.dart';

/// Asks for a sum before showing anything meant for adults.
class ParentGateScreen extends ConsumerStatefulWidget {
  const ParentGateScreen({super.key, this.settings = false});

  /// Goes on to the settings, with the dashboard behind them.
  final bool settings;

  @override
  ConsumerState<ParentGateScreen> createState() => _ParentGateScreenState();
}

class _ParentGateScreenState extends ConsumerState<ParentGateScreen> {
  late ParentQuestion _question = _next();
  String _typed = '';
  bool _wrong = false;

  ParentQuestion _next() => ParentQuestion.random(ref.read(randomProvider));

  void _play(SoundEffect effect) => ref.read(audioServiceProvider).play(effect);

  void _type(int digit) {
    setState(() {
      _typed += '$digit';
      _wrong = false;
    });
    if (_typed.length < _question.answer.length) return _play(SoundEffect.tap);
    if (_typed == _question.answer) {
      _play(SoundEffect.navigate);
      Navigator.pushReplacement(
        context,
        MaterialPageRoute<void>(builder: (_) => const ParentDashboardScreen()),
      );
      if (widget.settings) {
        openScreen(context, (_) => const ParentSettingsScreen());
      }
      return;
    }
    _play(SoundEffect.locked);
    // A new sum each time, so tapping at random does not get there.
    setState(() {
      _question = _next();
      _typed = '';
      _wrong = true;
    });
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(parentStringsProvider);
    final typed = _typed.isEmpty ? '?' : strings.number(int.parse(_typed));
    Widget key(Widget child, VoidCallback? onPressed, {Key? id}) => SizedBox(
      width: 84,
      height: 60,
      child: FilledButton.tonal(
        key: id,
        style: FilledButton.styleFrom(padding: EdgeInsets.zero),
        onPressed: onPressed,
        child: FittedBox(child: child),
      ),
    );
    return ParentPage(
      title: strings.title,
      children: [
        Text(
          _wrong ? strings.gateWrong : strings.gateIntro,
          textAlign: TextAlign.center,
        ),
        FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            '${strings.number(_question.left)} × '
            '${strings.number(_question.right)} = $typed',
            style: const TextStyle(fontSize: 40, fontWeight: FontWeight.w700),
          ),
        ),
        Center(
          child: SizedBox(
            width: 276,
            child: Wrap(
              spacing: 12,
              runSpacing: 12,
              alignment: WrapAlignment.center,
              children: [
                for (final digit in const [1, 2, 3, 4, 5, 6, 7, 8, 9, 0])
                  key(
                    Text(
                      strings.number(digit),
                      style: const TextStyle(fontSize: 24),
                    ),
                    () => _type(digit),
                    id: ValueKey('digit_$digit'),
                  ),
                key(
                  Icon(
                    Icons.backspace_outlined,
                    semanticLabel: strings.deleteDigit,
                  ),
                  _typed.isEmpty
                      ? null
                      : () {
                          _play(SoundEffect.undo);
                          setState(
                            () =>
                                _typed = _typed.substring(0, _typed.length - 1),
                          );
                        },
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}
