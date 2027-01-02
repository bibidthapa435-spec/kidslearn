import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/strings_provider.dart';
import '../../../core/services/audio_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/child_widgets.dart';
import '../../../core/widgets/menu_widgets.dart';
import '../../garden/presentation/garden_screen.dart';
import '../domain/star_badge.dart';
import 'progress_notifier.dart';

/// Every badge, with the stars it needs, and the way to the garden's toys.
class RewardsScreen extends ConsumerWidget {
  const RewardsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final stars = ref.watch(progressProvider.select((p) => p.stars));
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(title: strings.rewards, color: AppColors.navy),
            Expanded(
              child: GridView.extent(
                padding: const EdgeInsets.all(16),
                maxCrossAxisExtent: 180,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                children: [
                  MenuTile(
                    key: const ValueKey('rewardsGarden'),
                    label: strings.garden,
                    picture: '🏡',
                    color: gardenColor,
                    onTap: () =>
                        openScreen(context, (_) => const GardenScreen()),
                  ),
                  for (final badge in StarBadge.values)
                    _Badge(badge, earned: stars >= badge.stars),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends ConsumerWidget {
  const _Badge(this.badge, {required this.earned});

  final StarBadge badge;
  final bool earned;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Semantics(
    label: '${badge.stars} ${ref.watch(stringsProvider).stars}',
    child: TapCard(
      key: ValueKey('badge_${badge.name}'),
      color: earned ? const Color(0xFFFFE27A) : Colors.white,
      sound: earned ? SoundEffect.badge : SoundEffect.locked,
      onTap: () {},
      child: Column(
        children: [
          Expanded(
            child: Opacity(
              opacity: earned ? 1 : 0.25,
              child: EmojiPicture(badge.picture),
            ),
          ),
          const SizedBox(height: 6),
          SizedBox(
            height: 30,
            child: FittedBox(
              child: Row(
                children: [
                  Icon(
                    earned ? Icons.star_rounded : Icons.lock_rounded,
                    color: earned ? AppColors.star : const Color(0xFF8AA0B5),
                  ),
                  const SizedBox(width: 4),
                  Text('${badge.stars}'),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
