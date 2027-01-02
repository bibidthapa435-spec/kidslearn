import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/strings_provider.dart';
import '../../../core/services/audio_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/friend.dart';
import '../../../core/widgets/celebration.dart';
import '../../../core/widgets/child_widgets.dart';
import '../../../core/widgets/hold_to_open.dart';
import '../../../core/widgets/menu_widgets.dart';
import '../../../core/widgets/motion.dart';
import '../../onboarding/presentation/onboarding_screens.dart';
import '../../profile/domain/child_profile.dart';
import '../../progress/domain/star_badge.dart';
import '../../progress/presentation/progress_notifier.dart';
import '../../settings/presentation/settings_notifier.dart';
import 'home_bar.dart';
import 'home_sections.dart';
import 'home_tiles.dart';
import 'play_next_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key, required this.profile});

  final ChildProfile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final wide = MediaQuery.sizeOf(context).width >= 700;
    final sections = [
      for (final section in HomeSection.values)
        if (section.options(profile.level, strings) case final options
            when options.isNotEmpty)
          (section, options),
    ];

    Widget tile((HomeSection, List<MenuOption>) entry, int index) {
      final (section, options) = entry;
      final label = section.label(strings);
      return Entrance(
        index: index,
        child: HomeTile(
          key: ValueKey(section),
          section: section,
          label: label,
          onTap: () {
            // One choice needs no menu. Otherwise the menu says its name, for a
            // child who cannot read it.
            if (options.length == 1) {
              return openScreen(context, options.single.builder);
            }
            ref.read(audioServiceProvider).speak(label, strings.language);
            openScreen(
              context,
              (_) => MenuScreen(
                title: label,
                color: section.color,
                options: options,
              ),
            );
          },
        ),
      );
    }

    Widget group(bool learning) {
      final entries = [
        for (final s in sections)
          if (s.$1.isLearning == learning) s,
      ]..sort((a, b) => a.$1.place.compareTo(b.$1.place));
      final heading = learning ? strings.learnHeading : strings.playHeading;
      return Column(
        children: [
          _Heading(
            heading: heading,
            art: learning ? 'puzzle' : 'gamepad',
            onViewAll: () => openScreen(
              context,
              (_) => Scaffold(
                body: SafeArea(
                  child: Column(
                    children: [
                      ScreenHeader(title: heading, color: AppColors.navy),
                      Expanded(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(16),
                          child: TileRows(
                            most: wide ? 4 : 2,
                            tiles: [
                              for (final (i, e) in entries.indexed) tile(e, i),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          TileRows(
            most: learning
                ? (wide ? 7 : 4)
                : wide
                ? 5
                : 3,
            tiles: [for (final (i, e) in entries.indexed) tile(e, i)],
          ),
        ],
      );
    }

    return Scaffold(
      bottomNavigationBar: const HomeBar(),
      body: SafeArea(
        bottom: false,
        child: CustomScrollView(
          primary: true,
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
              sliver: SliverList.list(
                children: [
                  for (final child in [
                    _Header(profile: profile),
                    const SizedBox(height: 10),
                    _Greeting(profile: profile),
                    const SizedBox(height: 10),
                    PlayNextCard(level: profile.level),
                    const SizedBox(height: 14),
                    group(true),
                    const SizedBox(height: 6),
                    group(false),
                  ])
                    // On a computer the page stays as wide as a tablet.
                    Center(
                      child: ConstrainedBox(
                        constraints: const BoxConstraints(maxWidth: 1040),
                        child: child,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The name of the app, with the child's friend, language and sound.
class _Header extends ConsumerWidget {
  const _Header({required this.profile});

  final ChildProfile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    TextStyle name(Color color) => TextStyle(
      fontSize: 30,
      height: 1.1,
      fontWeight: FontWeight.w900,
      color: color,
    );
    return Row(
      children: [
        Expanded(
          child: SizedBox(
            height: 60,
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                children: [
                  const HomeArt('owl', size: 58),
                  const SizedBox(width: 8),
                  Column(
                    children: [
                      Text.rich(
                        TextSpan(
                          children: [
                            TextSpan(
                              text: 'Sano ',
                              style: name(AppColors.blue),
                            ),
                            TextSpan(
                              text: 'Sathi',
                              style: name(const Color(0xFFF57C00)),
                            ),
                          ],
                        ),
                        textScaler: TextScaler.noScaling,
                      ),
                      const Text(
                        'Learn • Play • Grow',
                        textScaler: TextScaler.noScaling,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w700,
                          color: AppColors.navy,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: 6),
        HoldToOpen(
          key: const ValueKey('classPicker'),
          label: strings.chooseLevel,
          onOpen: () => openScreen(
            context,
            (_) =>
                LevelScreen(nickname: profile.nickname, avatar: profile.avatar),
          ),
          child: Container(
            width: 52,
            height: 52,
            padding: const EdgeInsets.all(7),
            decoration: const BoxDecoration(
              shape: BoxShape.circle,
              color: Colors.white,
            ),
            child: EmojiPicture(profile.avatar),
          ),
        ),
        _Round(
          label: strings.switchLanguage,
          icon: Icons.translate_rounded,
          onPressed: () {
            ref.read(audioServiceProvider).play(SoundEffect.toggle);
            notifier.setLanguage(settings.language.other);
          },
        ),
        _Round(
          label: settings.soundOn ? strings.muteSound : strings.unmuteSound,
          icon: settings.soundOn
              ? Icons.volume_up_rounded
              : Icons.volume_off_rounded,
          onPressed: () =>
              ref.read(audioServiceProvider).toggled(notifier.toggleSound),
        ),
      ],
    );
  }
}

class _Round extends StatelessWidget {
  const _Round({
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final String label;
  final IconData icon;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(left: 6),
    child: IconButton(
      tooltip: label,
      onPressed: onPressed,
      icon: Icon(icon),
      iconSize: 28,
      style: IconButton.styleFrom(
        fixedSize: const Size.square(52),
        foregroundColor: AppColors.navy,
        backgroundColor: Colors.white,
      ),
    ),
  );
}

/// The boy says hello, beside the stars and badges collected so far.
class _Greeting extends ConsumerStatefulWidget {
  const _Greeting({required this.profile});

  final ChildProfile profile;

  @override
  ConsumerState<_Greeting> createState() => _GreetingState();
}

class _GreetingState extends ConsumerState<_Greeting> {
  int _dances = 0;

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final stars = ref.watch(progressProvider.select((p) => p.stars));
    final badges = StarBadge.earnedWith(stars);
    final nickname = widget.profile.nickname;
    const boy = SizedBox.square(
      dimension: 150,
      child: Friend(
        picture: 'assets/images/home/boy.webp',
        // The whole of him is a button already.
        touchable: false,
      ),
    );
    return Container(
      height: 166,
      clipBehavior: Clip.antiAlias,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: Colors.white, width: 3),
        gradient: const LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [Color(0xFFBFE5FF), Color(0xFFF1FAFF)],
        ),
      ),
      child: CustomPaint(
        painter: const _Meadow(),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Flexible(
              flex: 4,
              child: Semantics(
                button: true,
                label: strings.hello,
                child: GestureDetector(
                  key: const ValueKey('helloFriend'),
                  behavior: HitTestBehavior.opaque,
                  onTap: () {
                    ref.read(audioServiceProvider)
                      ..boing()
                      ..speak('${strings.hello}!', strings.language);
                    setState(() => _dances++);
                  },
                  child: FittedBox(
                    child: _dances == 0
                        ? boy
                        : DancingFriend(
                            widget.profile.avatar,
                            key: ValueKey(_dances),
                            size: 150,
                            child: boy,
                          ),
                  ),
                ),
              ),
            ),
            Expanded(
              flex: 5,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 10, 10, 14),
                child: SizedBox(
                  height: double.infinity,
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    alignment: Alignment.centerLeft,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              nickname.isEmpty
                                  ? '${strings.hello}!'
                                  : '${strings.hello}, $nickname!',
                              textScaler: TextScaler.noScaling,
                              style: const TextStyle(
                                fontSize: 28,
                                fontWeight: FontWeight.w900,
                                color: AppColors.navy,
                              ),
                            ),
                            const SizedBox(width: 6),
                            const EmojiPicture('👋', size: 32),
                          ],
                        ),
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 210),
                          child: Text(
                            strings.letsLearn,
                            textScaler: TextScaler.noScaling,
                            style: const TextStyle(
                              fontSize: 18,
                              height: 1.25,
                              fontWeight: FontWeight.w700,
                              color: AppColors.navy,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Semantics(
                          label:
                              '$stars ${strings.stars}, '
                              '${badges.length} ${strings.badges}',
                          excludeSemantics: true,
                          child: Row(
                            children: [
                              const Icon(
                                Icons.star_rounded,
                                color: AppColors.star,
                                size: 32,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '$stars ${strings.stars}',
                                textScaler: TextScaler.noScaling,
                                style: const TextStyle(
                                  fontSize: 18,
                                  fontWeight: FontWeight.w800,
                                  color: AppColors.navy,
                                ),
                              ),
                              const SizedBox(width: 8),
                              for (final badge in badges)
                                EmojiPicture(badge.picture, size: 24),
                            ],
                          ),
                        ),
                      ],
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
}

/// A cloud, green hills and a tree behind the boy.
class _Meadow extends CustomPainter {
  const _Meadow();

  @override
  void paint(Canvas canvas, Size size) {
    final Size(width: w, height: h) = size;
    void oval(double x, double y, double rx, double ry, Color color) =>
        canvas.drawOval(
          Rect.fromCenter(center: Offset(x, y), width: rx * 2, height: ry * 2),
          Paint()..color = color,
        );
    oval(w - 70, 30, 30, 11, Colors.white);
    oval(w - 76, 22, 15, 12, Colors.white);
    oval(w * 0.05, h, w * 0.4, h * 0.3, const Color(0xFF8ED24E));
    oval(w * 0.75, h * 1.12, w * 0.6, h * 0.3, const Color(0xFFA9DE68));
    canvas.drawRect(
      Rect.fromLTWH(w - 30, h * 0.66, 7, h * 0.26),
      Paint()..color = const Color(0xFF9A6233),
    );
    oval(w - 26, h * 0.56, 27, 27, const Color(0xFF6DBB3C));
    oval(w - 34, h * 0.5, 15, 15, const Color(0xFF86CF50));
  }

  @override
  bool shouldRepaint(_Meadow old) => false;
}

class _Heading extends ConsumerWidget {
  const _Heading({
    required this.heading,
    required this.art,
    required this.onViewAll,
  });

  final String heading;
  final String art;
  final VoidCallback onViewAll;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Padding(
    padding: const EdgeInsets.only(bottom: 10),
    child: Row(
      children: [
        HomeArt(art, size: 36),
        const SizedBox(width: 8),
        Expanded(
          child: Semantics(
            header: true,
            child: Text(
              heading,
              textScaler: MediaQuery.textScalerOf(context)
                  .clamp(maxScaleFactor: 1.3),
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w900,
                color: AppColors.navy,
              ),
            ),
          ),
        ),
        TextButton(
          key: ValueKey('viewAll_$art'),
          style: TextButton.styleFrom(
            backgroundColor: Colors.white.withValues(alpha: 0.85),
            foregroundColor: AppColors.navy,
            minimumSize: const Size(0, 48),
            padding: const EdgeInsets.symmetric(horizontal: 16),
          ),
          onPressed: () {
            ref.read(audioServiceProvider).play(SoundEffect.navigate);
            onViewAll();
          },
          child: Row(
            children: [
              Text(
                ref.watch(stringsProvider).viewAll,
                textScaler: TextScaler.noScaling,
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(width: 6),
              const Icon(Icons.arrow_forward_rounded, size: 20),
            ],
          ),
        ),
      ],
    ),
  );
}
