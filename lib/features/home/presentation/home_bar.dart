import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/strings_provider.dart';
import '../../../core/services/audio_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/menu_widgets.dart';
import '../../parent/presentation/parent_gate_screen.dart';
import '../../progress/presentation/my_progress_screen.dart';
import '../../progress/presentation/rewards_screen.dart';
import 'home_tiles.dart';

/// The menu at the foot of Home. What is meant for parents asks its sum first.
class HomeBar extends ConsumerWidget {
  const HomeBar({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    void open(WidgetBuilder builder) {
      ref.read(audioServiceProvider).play(SoundEffect.navigate);
      openScreen(context, builder);
    }

    return SafeArea(
      top: false,
      child: Center(
        heightFactor: 1,
        child: Container(
          constraints: const BoxConstraints(maxWidth: 640),
          margin: const EdgeInsets.fromLTRB(10, 4, 10, 8),
          padding: const EdgeInsets.all(6),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: AppColors.navy.withValues(alpha: 0.18),
                blurRadius: 12,
              ),
            ],
          ),
          child: Row(
            children: [
              _Item(
                id: 'nav_home',
                label: strings.home,
                icon: const Icon(
                  Icons.home_rounded,
                  color: Colors.white,
                  size: 30,
                ),
                color: AppColors.blue,
                textColor: Colors.white,
                selected: true,
                onTap: () {
                  ref.read(audioServiceProvider).tap();
                  PrimaryScrollController.of(context).animateTo(
                    0,
                    duration: const Duration(milliseconds: 300),
                    curve: Curves.easeOut,
                  );
                },
              ),
              _Item(
                id: 'nav_progress',
                label: strings.myProgress,
                icon: const Icon(
                  Icons.bar_chart_rounded,
                  color: Color(0xFF3D3BC4),
                  size: 30,
                ),
                onTap: () => open((_) => const MyProgressScreen()),
              ),
              _Item(
                id: 'nav_rewards',
                label: strings.rewards,
                icon: const HomeArt('gift', size: 30),
                color: const Color(0xFFFFE27A),
                onTap: () => open((_) => const RewardsScreen()),
              ),
              _Item(
                id: 'nav_settings',
                label: strings.settings,
                icon: const Icon(
                  Icons.settings_rounded,
                  color: Color(0xFF3D3BC4),
                  size: 30,
                ),
                onTap: () =>
                    open((_) => const ParentGateScreen(settings: true)),
              ),
              _Item(
                id: 'nav_parents',
                label: strings.parentZone,
                icon: const Icon(
                  Icons.favorite_rounded,
                  color: Color(0xFFE5303A),
                  size: 30,
                ),
                onTap: () => open((_) => const ParentGateScreen()),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Item extends StatelessWidget {
  const _Item({
    required this.id,
    required this.label,
    required this.icon,
    required this.onTap,
    this.color,
    this.textColor = AppColors.navy,
    this.selected = false,
  });

  final String id;
  final String label;
  final Widget icon;
  final VoidCallback onTap;
  final Color? color;
  final Color textColor;
  final bool selected;

  @override
  Widget build(BuildContext context) => Expanded(
    child: Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      onTap: onTap,
      child: Material(
        color: color ?? Colors.transparent,
        borderRadius: BorderRadius.circular(18),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          key: ValueKey(id),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 3),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                icon,
                const SizedBox(height: 2),
                SizedBox(
                  height: 18,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      label,
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w700,
                        color: textColor,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );
}
