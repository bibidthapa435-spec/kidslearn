import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../services/audio_service.dart';
import '../theme/app_theme.dart';

/// Opens only after being held, so a child does not open it by tapping.
class HoldToOpen extends ConsumerStatefulWidget {
  const HoldToOpen({
    super.key,
    required this.label,
    required this.onOpen,
    required this.child,
    this.duration = const Duration(seconds: 3),
  });

  final String label;
  final VoidCallback onOpen;
  final Widget child;
  final Duration duration;

  @override
  ConsumerState<HoldToOpen> createState() => _HoldToOpenState();
}

class _HoldToOpenState extends ConsumerState<HoldToOpen>
    with SingleTickerProviderStateMixin {
  // preserve: reduced motion must not shorten the time an adult has to hold.
  late final _hold = AnimationController(
    vsync: this,
    duration: widget.duration,
    animationBehavior: AnimationBehavior.preserve,
  )..addStatusListener(_onStatus);

  void _onStatus(AnimationStatus status) {
    if (status != AnimationStatus.completed) return;
    _hold.reset();
    widget.onOpen();
  }

  void _letGo() {
    // Let go too soon, so it stays shut. Once open, it is no longer counting.
    if (_hold.isAnimating) {
      ref.read(audioServiceProvider).play(SoundEffect.locked);
    }
    _hold.reset();
  }

  @override
  void dispose() {
    _hold.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    label: widget.label,
    // Screen reader users cannot hold for a fixed time.
    onLongPress: widget.onOpen,
    child: GestureDetector(
      excludeFromSemantics: true,
      onTapDown: (_) => _hold.forward(from: 0),
      onTapUp: (_) => _letGo(),
      onTapCancel: _hold.reset,
      child: AnimatedBuilder(
        animation: _hold,
        builder: (_, child) => Stack(
          alignment: Alignment.center,
          children: [
            child!,
            if (_hold.value > 0)
              Positioned.fill(
                child: CircularProgressIndicator(
                  value: _hold.value,
                  strokeWidth: 6,
                  color: AppColors.primary,
                ),
              ),
          ],
        ),
        child: widget.child,
      ),
    ),
  );
}
