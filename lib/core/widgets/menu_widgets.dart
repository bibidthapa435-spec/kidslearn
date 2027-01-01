import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../l10n/strings_provider.dart';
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
  });

  final String label;
  final String picture;
  final Color color;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TapCard(
    color: color,
    onTap: onTap,
    child: Column(
      children: [
        Expanded(child: EmojiPicture(picture, color: Colors.white)),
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
          onPressed: () => Navigator.pop(context),
        ),
        const SizedBox(width: 16),
        Expanded(
          child: Text(
            title,
            style: Theme.of(context).textTheme.headlineMedium
                ?.copyWith(color: color),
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
  });

  final Key key;
  final String label;
  final String picture;
  final Color color;
  final WidgetBuilder builder;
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
