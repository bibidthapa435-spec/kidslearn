import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/strings_provider.dart';
import '../theme/app_theme.dart';
import '../../features/content/domain/learning_item.dart';
import 'child_widgets.dart';

/// The celebration shown when something is finished.
class FinishedView extends ConsumerWidget {
  const FinishedView({super.key, required this.onAgain});

  final VoidCallback onAgain;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    return ScrollingPage(
      children: [
        const PoppingStar(size: 200),
        Text(
          strings.greatJob,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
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
          onPressed: onAgain,
        ),
      ],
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
