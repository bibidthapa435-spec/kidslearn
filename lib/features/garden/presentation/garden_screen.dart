import 'package:flutter/gestures.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/strings_provider.dart';
import '../../../core/services/audio_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/celebration.dart';
import '../../../core/widgets/child_widgets.dart';
import '../../../core/widgets/menu_widgets.dart';
import '../../../core/widgets/scenery.dart';
import '../../profile/presentation/profile_notifier.dart';
import '../../progress/presentation/progress_notifier.dart';
import '../domain/garden.dart';
import 'garden_notifier.dart';

const gardenColor = Color(0xFF2E7D4F);

/// A place that fills up as the child learns. Toys are touched to put them in
/// the garden, dragged about, and dragged off the bottom to put them away.
class GardenScreen extends ConsumerStatefulWidget {
  const GardenScreen({super.key});

  @override
  ConsumerState<GardenScreen> createState() => _GardenScreenState();
}

class _GardenScreenState extends ConsumerState<GardenScreen> {
  /// The toy under the finger. It is saved only once it is let go.
  GardenToy? _held;
  Spot _heldAt = (x: 0, y: 0);
  GardenToy? _dancing;
  int _dances = 0;

  /// Spread out, so that toys do not land on each other.
  static const _landing = <Spot>[
    (x: 0.2, y: 0.72),
    (x: 0.8, y: 0.74),
    (x: 0.35, y: 0.5),
    (x: 0.66, y: 0.52),
    (x: 0.14, y: 0.42),
    (x: 0.86, y: 0.4),
    (x: 0.34, y: 0.26),
    (x: 0.64, y: 0.24),
  ];

  void _putDown(GardenToy toy) {
    final placed = ref.read(gardenProvider).placed.length;
    ref
        .read(gardenProvider.notifier)
        .put(toy, _landing[placed % _landing.length]);
    _dance(toy);
  }

  void _dance(GardenToy? toy) {
    ref.read(audioServiceProvider).boing();
    setState(() {
      _dancing = toy;
      _dances++;
    });
  }

  void _letGo() {
    final toy = _held;
    if (toy == null) return;
    final garden = ref.read(gardenProvider.notifier);
    final audio = ref.read(audioServiceProvider);
    if (_heldAt.y > 1) {
      audio.play(SoundEffect.away);
      garden.takeBack(toy);
    } else {
      audio.play(SoundEffect.drop);
      garden.put(toy, _heldAt);
    }
    setState(() => _held = null);
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final stars = ref.watch(progressProvider.select((p) => p.stars));
    final garden = ref.watch(gardenProvider);
    final owned = GardenToy.ownedWith(stars);
    final next = GardenToy.nextAfter(stars);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.2,
              child: ScreenHeader(title: strings.garden, color: gardenColor),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 12),
                child: LayoutBuilder(
                  builder: (_, box) => _scene(box.biggest, garden, owned),
                ),
              ),
            ),
            SizedBox(
              height: 108,
              child: ListView(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.all(12),
                children: [
                  for (final toy in owned)
                    if (!garden.placed.containsKey(toy))
                      Padding(
                        padding: const EdgeInsets.only(right: 10),
                        child: SizedBox.square(
                          dimension: 84,
                          child: TapCard(
                            key: ValueKey('tray_${toy.name}'),
                            sound: null,
                            padding: const EdgeInsets.all(8),
                            onTap: () => _putDown(toy),
                            child: EmojiPicture(toy.picture),
                          ),
                        ),
                      ),
                  if (next != null)
                    _Coming(next, starsLeft: next.stars - stars),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _scene(Size size, Garden garden, List<GardenToy> owned) {
    final side = (size.shortestSide * 0.26).clamp(56.0, 110.0);
    final avatar = ref.watch(profileProvider)?.avatar;
    Positioned at(Spot spot, Widget child, {Key? key}) => Positioned(
      key: key,
      left: spot.x * size.width - side / 2,
      top: spot.y * size.height - side / 2,
      width: side,
      height: side,
      child: child,
    );
    Widget picture(String emoji, {required bool dances}) => dances
        ? DancingFriend(emoji, key: ValueKey(_dances), size: side)
        : EmojiPicture(emoji, size: side);

    return Stack(
      clipBehavior: Clip.none,
      children: [
        Positioned.fill(
          child: DecoratedBox(
            position: DecorationPosition.foreground,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(28),
              border: Border.all(color: Colors.white, width: 5),
            ),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(28),
              child: const CustomPaint(painter: Scenery()),
            ),
          ),
        ),
        if (avatar != null)
          at(
            (x: 0.5, y: 0.8),
            Semantics(
              button: true,
              label: avatar,
              child: GestureDetector(
                key: const ValueKey('gardenFriend'),
                onTap: () => _dance(null),
                child: picture(avatar, dances: _dances > 0 && _dancing == null),
              ),
            ),
          ),
        for (final MapEntry(key: toy, value: spot) in garden.placed.entries)
          // Starting again takes the stars, and their toys, away.
          if (owned.contains(toy))
            at(
              toy == _held ? _heldAt : spot,
              key: ValueKey('spot_${toy.name}'),
              Semantics(
                button: true,
                label: toy.picture,
                child: GestureDetector(
                  key: ValueKey('toy_${toy.name}'),
                  behavior: HitTestBehavior.opaque,
                  // Counts the whole movement, so a quick drag is not cut short.
                  dragStartBehavior: DragStartBehavior.down,
                  onTap: () => _dance(toy),
                  onPanStart: (_) {
                    ref.read(audioServiceProvider).play(SoundEffect.lift);
                    setState(() {
                      _held = toy;
                      _heldAt = spot;
                    });
                  },
                  onPanUpdate: (move) => setState(
                    () => _heldAt = (
                      x: _heldAt.x + move.delta.dx / size.width,
                      y: _heldAt.y + move.delta.dy / size.height,
                    ),
                  ),
                  onPanEnd: (_) => _letGo(),
                  onPanCancel: _letGo,
                  child: picture(toy.picture, dances: _dancing == toy),
                ),
              ),
            ),
      ],
    );
  }
}

/// The next toy, as a shadow, with the stars still needed. It is locked.
class _Coming extends ConsumerWidget {
  const _Coming(this.toy, {required this.starsLeft});

  final GardenToy toy;
  final int starsLeft;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Semantics(
    label: '$starsLeft ${ref.watch(stringsProvider).stars}',
    excludeSemantics: true,
    child: GestureDetector(
      onTap: () => ref.read(audioServiceProvider).play(SoundEffect.locked),
      child: Container(
        width: 84,
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(26),
        ),
        child: Column(
          children: [
            Expanded(
              child: ColorFiltered(
                colorFilter: const ColorFilter.mode(
                  Color(0xFF9DB4C6),
                  BlendMode.srcIn,
                ),
                child: EmojiPicture(toy.picture),
              ),
            ),
            SizedBox(
              height: 24,
              child: FittedBox(
                child: Row(
                  children: [
                    const Icon(Icons.star_rounded, color: AppColors.star),
                    Text('$starsLeft'),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    ),
  );
}
