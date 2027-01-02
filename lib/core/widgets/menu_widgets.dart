import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/strings_provider.dart';
import '../services/sound_effect.dart';
import '../theme/app_theme.dart';
import 'child_widgets.dart';
import 'motion.dart';

const tileGridDelegate = SliverGridDelegateWithMaxCrossAxisExtent(
  maxCrossAxisExtent: 220,
  mainAxisSpacing: 16,
  crossAxisSpacing: 16,
);

/// A coloured tile with a large picture and a short name.
class MenuTile extends StatelessWidget {
  const MenuTile({
    super.key,
    required this.label,
    required this.picture,
    required this.color,
    required this.onTap,
    this.done = false,
  });

  final String label;
  final String picture;
  final Color color;
  final VoidCallback onTap;
  final bool done;

  @override
  Widget build(BuildContext context) => TapCard(
    color: color,
    gradient: AppColors.glossy(color),
    sound: SoundEffect.navigate,
    onTap: onTap,
    child: Column(
      children: [
        Expanded(
          child: Stack(
            children: [
              // A soft bubble lifts the picture off the tile.
              Positioned.fill(
                child: Center(
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: Colors.white.withValues(alpha: 0.22),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: EmojiPicture(picture, color: Colors.white),
                      ),
                    ),
                  ),
                ),
              ),
              if (done)
                const Positioned(
                  right: 0,
                  top: 0,
                  child: Icon(
                    Icons.star_rounded,
                    size: 40,
                    color: AppColors.star,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 8),
        FittedBox(
          child: Text(
            label,
            style: Theme.of(context).textTheme.titleLarge
                ?.copyWith(color: Colors.white),
          ),
        ),
      ],
    ),
  );
}

/// Back is always at the top left, with the screen's name beside it.
class ScreenHeader extends ConsumerWidget {
  const ScreenHeader({super.key, required this.title, required this.color});

  final String title;
  final Color color;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
    padding: const EdgeInsets.all(12),
    child: Row(
      children: [
        RoundButton(
          label: ref.watch(stringsProvider).back,
          icon: Icons.arrow_back_rounded,
          sound: SoundEffect.back,
          onPressed: () => Navigator.pop(context),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(color: color, locale: const Locale('ne')),
          ),
        ),
      ],
    ),
  );
}

class MenuOption {
  const MenuOption({
    required this.key,
    required this.label,
    required this.picture,
    required this.color,
    required this.builder,
    this.done = false,
  });

  final Key key;
  final String label;
  final String picture;
  final Color color;
  final WidgetBuilder builder;

  /// Shows a star.
  final bool done;
}

void openScreen(BuildContext context, WidgetBuilder builder) =>
    Navigator.push(context, MaterialPageRoute<void>(builder: builder));

/// A short menu of large tiles.
class MenuScreen extends StatelessWidget {
  const MenuScreen({
    super.key,
    required this.title,
    required this.color,
    required this.options,
  });

  final String title;
  final Color color;
  final List<MenuOption> options;

  @override
  Widget build(BuildContext context) => Scaffold(
    body: SafeArea(
      child: Column(
        children: [
          ScreenHeader(title: title, color: color),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: tileGridDelegate,
              itemCount: options.length,
              itemBuilder: (context, index) {
                final option = options[index];
                return Entrance(
                  index: index,
                  child: MenuTile(
                    key: option.key,
                    label: option.label,
                    picture: option.picture,
                    color: option.color,
                    done: option.done,
                    onTap: () => openScreen(context, option.builder),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    ),
  );
}
