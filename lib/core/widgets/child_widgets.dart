import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../services/app_audio.dart';
import '../theme/app_theme.dart';

/// A large rounded card that clicks and dips when touched.
class TapCard extends ConsumerStatefulWidget {
  const TapCard({
    super.key,
    required this.onTap,
    required this.child,
    this.color = Colors.white,
    this.padding = const EdgeInsets.all(12),
  });

  final VoidCallback onTap;
  final Widget child;
  final Color color;
  final EdgeInsets padding;

  @override
  ConsumerState<TapCard> createState() => _TapCardState();
}

class _TapCardState extends ConsumerState<TapCard> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    child: AnimatedScale(
      scale: _pressed && !MediaQuery.disableAnimationsOf(context) ? 0.94 : 1,
      duration: const Duration(milliseconds: 120),
      child: Material(
        color: widget.color,
        elevation: 2,
        shadowColor: AppColors.ink.withValues(alpha: 0.3),
        borderRadius: BorderRadius.circular(28),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onHighlightChanged: (pressed) => setState(() => _pressed = pressed),
          onTap: () {
            ref.read(appAudioProvider).tap();
            widget.onTap();
          },
          child: Padding(padding: widget.padding, child: widget.child),
        ),
      ),
    ),
  );
}

/// The one main action on a screen.
class BigButton extends ConsumerWidget {
  const BigButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.color = AppColors.primary,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final Color color;

  @override
  Widget build(BuildContext context, WidgetRef ref) => FilledButton.icon(
    style: FilledButton.styleFrom(
      backgroundColor: color,
      foregroundColor: Colors.white,
      minimumSize: const Size(180, 72),
      textStyle: Theme.of(context).textTheme.titleLarge,
      iconSize: 32,
    ),
    onPressed: () {
      ref.read(appAudioProvider).tap();
      onPressed();
    },
    icon: Icon(icon),
    label: Text(label),
  );
}

/// A wordless round button. [label] is read by screen readers.
class RoundButton extends StatelessWidget {
  const RoundButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.color = AppColors.ink,
    this.filled = false,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onPressed;
  final Color color;
  final bool filled;

  @override
  Widget build(BuildContext context) => IconButton(
    tooltip: label,
    onPressed: onPressed,
    icon: Icon(icon),
    iconSize: 34,
    style: IconButton.styleFrom(
      minimumSize: const Size(64, 64),
      foregroundColor: filled ? Colors.white : color,
      backgroundColor: filled ? color : Colors.white,
    ),
  );
}

/// Centres its content, and scrolls when a small screen or large text needs it.
class ScrollingPage extends StatelessWidget {
  const ScrollingPage({
    super.key,
    required this.children,
    this.onBack,
    this.backLabel,
  });

  final List<Widget> children;
  final VoidCallback? onBack;
  final String? backLabel;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          if (onBack != null)
            Align(
              alignment: Alignment.centerLeft,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
                child: RoundButton(
                  label: backLabel!,
                  icon: Icons.arrow_back_rounded,
                  onPressed: onBack,
                ),
              ),
            ),
          Expanded(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 520),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: children,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    ),
  );
}

/// A picture that fills the space it is given.
class EmojiPicture extends StatelessWidget {
  const EmojiPicture(this.emoji, {super.key, this.size, this.color});

  /// Only affects plain characters; colour emoji keep their own colours.
  final Color? color;

  final String emoji;
  final double? size;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: SizedBox(
      width: size,
      height: size,
      child: FittedBox(
        child: Text(
          emoji,
          textScaler: TextScaler.noScaling,
          style: TextStyle(fontSize: 100, height: 1.25, color: color),
        ),
      ),
    ),
  );
}
