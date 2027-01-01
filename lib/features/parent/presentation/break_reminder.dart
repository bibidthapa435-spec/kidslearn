import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/strings_provider.dart';
import '../../../core/services/audio_service.dart';
import '../../../core/services/clock.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/child_widgets.dart';
import '../../../core/widgets/hold_to_open.dart';
import '../../settings/presentation/settings_notifier.dart';

/// Covers the app with a friendly rest screen after the play time a parent
/// chose. Only time with the app on screen counts.
class BreakReminder extends ConsumerStatefulWidget {
  const BreakReminder({super.key, required this.child});

  final Widget child;

  @override
  ConsumerState<BreakReminder> createState() => _BreakReminderState();
}

class _BreakReminderState extends ConsumerState<BreakReminder> {
  static const _tick = Duration(seconds: 15);

  /// Being away this long is a break in itself.
  static const _rest = Duration(minutes: 5);

  late final AppLifecycleListener _lifecycle;
  Timer? _timer;
  Duration _played = Duration.zero;
  DateTime? _leftAt;
  bool _resting = false;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(onHide: _pause, onShow: _resume);
    ref.listenManual(
      settingsProvider.select((s) => s.breakMinutes),
      (_, _) => _restart(),
      fireImmediately: true,
    );
  }

  @override
  void dispose() {
    _timer?.cancel();
    _lifecycle.dispose();
    super.dispose();
  }

  void _restart() {
    _played = Duration.zero;
    _count();
  }

  void _count() {
    _timer?.cancel();
    final minutes = ref.read(settingsProvider).breakMinutes;
    if (minutes == 0 || _resting) return;
    _timer = Timer.periodic(_tick, (_) {
      _played += _tick;
      if (_played < Duration(minutes: minutes)) return;
      _timer?.cancel();
      ref.read(audioServiceProvider).resting = true;
      setState(() => _resting = true);
    });
  }

  void _pause() {
    _timer?.cancel();
    _leftAt = ref.read(clockProvider)();
  }

  void _resume() {
    final left = _leftAt;
    if (left != null && ref.read(clockProvider)().difference(left) >= _rest) {
      _played = Duration.zero;
      if (_resting) _wake();
    }
    _count();
  }

  void _wake() {
    ref.read(audioServiceProvider).resting = false;
    setState(() => _resting = false);
  }

  void _continue() {
    _wake();
    _restart();
  }

  @override
  Widget build(BuildContext context) => Stack(
    children: [
      // Out of reach for touch and screen readers while resting.
      ExcludeSemantics(
        excluding: _resting,
        child: AbsorbPointer(absorbing: _resting, child: widget.child),
      ),
      if (_resting) Positioned.fill(child: _RestScreen(onContinue: _continue)),
    ],
  );
}

class _RestScreen extends ConsumerWidget {
  const _RestScreen({required this.onContinue});

  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final text = Theme.of(context).textTheme;
    return Material(
      color: const Color(0xFFDDEBF2),
      child: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const EmojiPicture('😴', size: 140),
                const SizedBox(height: 16),
                Text(
                  strings.breakTime,
                  textAlign: TextAlign.center,
                  style: text.headlineMedium,
                ),
                const SizedBox(height: 32),
                HoldToOpen(
                  key: const ValueKey('endBreak'),
                  label: strings.holdToContinue,
                  onOpen: onContinue,
                  child: const Padding(
                    padding: EdgeInsets.all(20),
                    child: Icon(
                      Icons.lock_open_rounded,
                      size: 44,
                      color: AppColors.ink,
                    ),
                  ),
                ),
                Text(strings.holdToContinue, textAlign: TextAlign.center),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
