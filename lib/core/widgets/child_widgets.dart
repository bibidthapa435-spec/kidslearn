import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../services/audio_service.dart';
import '../../features/settings/presentation/settings_notifier.dart';
import '../theme/app_theme.dart';

/// A large rounded card that sounds and dips when touched.
class TapCard extends ConsumerStatefulWidget {
  const TapCard({
    super.key,
    required this.onTap,
    required this.child,
    this.color = Colors.white,
    this.gradient,
    this.padding = const EdgeInsets.all(12),
    this.sound = SoundEffect.tap,
  });

  final VoidCallback onTap;
  final Widget child;
  final Color color;

  /// Painted over [color].
  final Gradient? gradient;
  final EdgeInsets padding;

  /// Null when [onTap] makes a sound of its own.
  final SoundEffect? sound;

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
        color: AppColors.edgeOf(widget.color),
        elevation: 3,
        shadowColor: AppColors.ink.withValues(alpha: 0.4),
        borderRadius: BorderRadius.circular(26),
        child: Padding(
          padding: const EdgeInsets.only(bottom: 6),
          child: Material(
            color: widget.color,
            borderRadius: BorderRadius.circular(26),
            clipBehavior: Clip.antiAlias,
            child: InkWell(
              onHighlightChanged: (pressed) =>
                  setState(() => _pressed = pressed),
              onTap: () {
                if (widget.sound case final sound?) {
                  ref.read(audioServiceProvider).play(sound);
                }
                widget.onTap();
              },
              child: Ink(
                decoration: BoxDecoration(gradient: widget.gradient),
                child: Padding(padding: widget.padding, child: widget.child),
              ),
            ),
          ),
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
    this.sound = SoundEffect.tap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;
  final Color color;
  final SoundEffect sound;

  @override
  Widget build(BuildContext context, WidgetRef ref) => FilledButton.icon(
    style: FilledButton.styleFrom(
      backgroundColor: color,
      foregroundColor: Colors.white,
      minimumSize: const Size(180, 72),
      textStyle: Theme.of(context).textTheme.titleLarge,
      iconSize: 32,
      elevation: 6,
      shadowColor: color,
      side: const BorderSide(color: Colors.white, width: 4),
    ),
    onPressed: () {
      ref.read(audioServiceProvider).play(sound);
      onPressed();
    },
    icon: Icon(icon),
    label: Text(label),
  );
}

/// A wordless round button. [label] is read by screen readers.
class RoundButton extends ConsumerWidget {
  const RoundButton({
    super.key,
    required this.label,
    required this.icon,
    required this.onPressed,
    this.color = AppColors.ink,
    this.filled = false,
    this.sound = SoundEffect.tap,
  });

  final String label;

  /// Null shows the [SpeakerIcon].
  final IconData? icon;
  final VoidCallback? onPressed;
  final Color color;
  final bool filled;

  /// Null when [onPressed] makes a sound of its own.
  final SoundEffect? sound;

  @override
  Widget build(BuildContext context, WidgetRef ref) => IconButton(
    tooltip: label,
    onPressed: onPressed == null
        ? null
        : () {
            if (sound case final sound?) {
              ref.read(audioServiceProvider).play(sound);
            }
            onPressed!();
          },
    icon: icon == null ? const SpeakerIcon() : Icon(icon),
    iconSize: 34,
    style: IconButton.styleFrom(
      minimumSize: const Size(64, 64),
      foregroundColor: filled ? Colors.white : color,
      backgroundColor: filled ? color : Colors.white,
      elevation: 3,
      shadowColor: AppColors.ink.withValues(alpha: 0.35),
      side: BorderSide(
        color: filled ? Colors.white : const Color(0xFFFFD36B),
        width: 3,
      ),
    ),
  );
}

/// The speaker beside anything that can be heard. It is crossed out when a
/// parent has turned the voice off.
class SpeakerIcon extends ConsumerWidget {
  const SpeakerIcon({super.key, this.size});

  final double? size;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Icon(
    ref.watch(settingsProvider.select((s) => s.canHearVoice))
        ? Icons.volume_up_rounded
        : Icons.volume_off_rounded,
    size: size,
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
                  sound: SoundEffect.back,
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
  const EmojiPicture(
    this.emoji, {
    super.key,
    this.size,
    this.color,
    this.sticker = false,
  });

  /// Gives a plain letter the same rim as on the cards.
  final bool sticker;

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
        // Phones before Android 11 have no flower pot, so the app brings one.
        child: emoji == '🪴'
            ? Image.asset('assets/images/home/pot.webp', height: 110)
            : Text(
                emoji,
                textScaler: TextScaler.noScaling,
                style: TextStyle(
                  // Nepali shapes of letters such as झ, where the font has them.
                  locale: const Locale('ne'),
                  fontSize: 100,
                  height: 1.25,
                  color: color,
                  fontWeight: sticker ? FontWeight.w800 : null,
                  shadows: sticker ? AppColors.stickerRim(color!) : null,
                ),
              ),
      ),
    ),
  );
}
