import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/strings_provider.dart';
import '../services/audio_service.dart';
import '../theme/app_theme.dart';
import '../../features/content/domain/learning_item.dart';
import '../../features/garden/presentation/garden_notifier.dart';
import '../../features/garden/presentation/garden_screen.dart';
import '../../features/progress/presentation/progress_notifier.dart';
import '../../features/progress/presentation/reward_sounds.dart';
import '../../features/profile/presentation/profile_notifier.dart';
import 'celebration.dart';
import 'child_widgets.dart';
import 'menu_widgets.dart';

/// The celebration shown when something is finished.
class FinishedView extends ConsumerStatefulWidget {
  const FinishedView({
    super.key,
    required this.onAgain,
    this.tune = SoundEffect.finish,
  });

  final VoidCallback onAgain;

  /// Something bigger than a set of cards or questions has a bigger tune.
  final SoundEffect tune;

  @override
  ConsumerState<FinishedView> createState() => _FinishedViewState();
}

class _FinishedViewState extends ConsumerState<FinishedView> {
  @override
  void initState() {
    super.initState();
    final strings = ref.read(stringsProvider);
    ref
        .read(audioServiceProvider)
        .finished(
          tune: widget.tune,
          rewards: ref.read(rewardSoundsProvider),
          praise: (
            strings.praises[ref.read(progressProvider).stars %
                strings.praises.length],
            strings.language,
          ),
        );
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final avatar = ref.watch(profileProvider)?.avatar;
    return Confetti(
      child: ScrollingPage(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (avatar != null) DancingFriend(avatar, size: 110),
              const PoppingStar(size: 150),
            ],
          ),
          Text(
            strings.greatJob,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineMedium,
          ),
          const NewBadge(),
          const _NewToy(),
          const SizedBox(height: 32),
          BigButton(
            label: strings.done,
            icon: Icons.check_rounded,
            onPressed: () => Navigator.pop(context),
          ),
          const SizedBox(height: 16),
          BigButton(
            label: strings.again,
            icon: Icons.replay_rounded,
            color: AppColors.category(LearningCategory.shapes),
            sound: SoundEffect.play,
            onPressed: widget.onAgain,
          ),
        ],
      ),
    );
  }
}

/// Shows the badge that the latest star completed, if it did.
class NewBadge extends ConsumerWidget {
  const NewBadge({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final badge = ref.watch(newBadgeProvider);
    if (badge == null) return const SizedBox();
    return Column(
      children: [
        const SizedBox(height: 16),
        EmojiPicture(badge.picture, size: 96),
        Text(
          ref.watch(stringsProvider).newBadge,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ],
    );
  }
}

/// Shows the toy that the latest star brought for the garden, if it did.
class _NewToy extends ConsumerWidget {
  const _NewToy();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final toy = ref.watch(newToyProvider);
    if (toy == null) return const SizedBox();
    final strings = ref.watch(stringsProvider);
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: TapCard(
        key: const ValueKey('newToy'),
        color: const Color(0xFFDDF3D0),
        sound: SoundEffect.navigate,
        // Straight to the garden, and back to where the child was.
        onTap: () => openScreen(context, (_) => const GardenScreen()),
        child: Row(
          children: [
            EmojiPicture(toy.picture, size: 72),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    strings.newToy,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  Text('${strings.garden} 🏡'),
                ],
              ),
            ),
            const Icon(
              Icons.play_circle_fill_rounded,
              size: 48,
              color: gardenColor,
            ),
          ],
        ),
      ),
    );
  }
}

class PoppingStar extends StatelessWidget {
  const PoppingStar({super.key, required this.size});

  final double size;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(
      begin: MediaQuery.disableAnimationsOf(context) ? 1 : 0.4,
      end: 1,
    ),
    duration: const Duration(milliseconds: 600),
    curve: Curves.elasticOut,
    builder: (_, scale, child) => Transform.scale(scale: scale, child: child),
    child: Icon(Icons.star_rounded, size: size, color: AppColors.star),
  );
}
