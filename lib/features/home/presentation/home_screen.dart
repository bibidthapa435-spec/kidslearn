import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/strings_provider.dart';
import '../../../core/services/audio_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/celebration.dart';
import '../../../core/widgets/child_widgets.dart';
import '../../../core/widgets/hold_to_open.dart';
import '../../../core/widgets/menu_widgets.dart';
import '../../../core/widgets/motion.dart';
import '../../../core/widgets/scenery.dart';
import '../../onboarding/presentation/onboarding_screens.dart';
import '../../parent/presentation/parent_gate_screen.dart';
import '../../profile/domain/child_profile.dart';
import '../../progress/domain/star_badge.dart';
import '../../progress/presentation/progress_notifier.dart';
import '../../settings/presentation/settings_notifier.dart';
import 'home_sections.dart';
import 'play_next_card.dart';

class HomeScreen extends ConsumerWidget {
  const HomeScreen({super.key, required this.profile});

  final ChildProfile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final stars = ref.watch(progressProvider.select((p) => p.stars));
    final sections = [
      for (final section in HomeSection.values)
        if (section.options(profile.level, strings) case final options
            when options.isNotEmpty)
          (section, options),
    ];
    final text = Theme.of(context).textTheme;
    final greeting = profile.nickname.isEmpty
        ? '${strings.hello}!'
        : '${strings.hello}, ${profile.nickname}!';

    return Scaffold(
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
              sliver: SliverList.list(
                children: [
                  Row(
                    children: [
                      HoldToOpen(
                        key: const ValueKey('classPicker'),
                        label: strings.chooseLevel,
                        onOpen: () => openScreen(
                          context,
                          (_) => LevelScreen(
                            nickname: profile.nickname,
                            avatar: profile.avatar,
                          ),
                        ),
                        child: Container(
                          width: 64,
                          height: 64,
                          padding: const EdgeInsets.all(6),
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            color: Colors.white,
                            border: Border.all(color: AppColors.star, width: 3),
                          ),
                          child: EmojiPicture(profile.avatar),
                        ),
                      ),
                      const Spacer(),
                      RoundButton(
                        label: strings.parentArea,
                        icon: Icons.supervisor_account_rounded,
                        onPressed: () => openScreen(
                          context,
                          (_) => const ParentGateScreen(),
                        ),
                      ),
                      const SizedBox(width: 8),
                      RoundButton(
                        label: strings.switchLanguage,
                        icon: Icons.translate_rounded,
                        onPressed: () =>
                            notifier.setLanguage(settings.language.other),
                      ),
                      const SizedBox(width: 8),
                      RoundButton(
                        label: settings.soundOn
                            ? strings.muteSound
                            : strings.unmuteSound,
                        icon: settings.soundOn
                            ? Icons.volume_up_rounded
                            : Icons.volume_off_rounded,
                        onPressed: notifier.toggleSound,
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _GreetingCard(
                    greeting: greeting,
                    stars: stars,
                    avatar: profile.avatar,
                  ),
                  const SizedBox(height: 12),
                  PlayNextCard(level: profile.level),
                ],
              ),
            ),
            for (final (heading, icon, group) in [
              (
                strings.learnHeading,
                Icons.menu_book_rounded,
                [
                  for (final s in sections)
                    if (s.$1.isLearning) s,
                ],
              ),
              (
                strings.playHeading,
                Icons.extension_rounded,
                [
                  for (final s in sections)
                    if (!s.$1.isLearning) s,
                ],
              ),
            ]) ...[
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(20, 20, 16, 0),
                sliver: SliverToBoxAdapter(
                  child: Row(
                    children: [
                      Icon(icon, size: 30, color: AppColors.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Semantics(
                          header: true,
                          child: Text(heading, style: text.headlineMedium),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverPadding(
                padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                sliver: SliverGrid.builder(
                  gridDelegate: tileGridDelegate,
                  itemCount: group.length,
                  itemBuilder: (context, index) {
                    final (section, options) = group[index];
                    return Entrance(
                      index: index,
                      child: MenuTile(
                        key: ValueKey(section),
                        label: section.label(strings),
                        picture: section.picture,
                        color: section.color,
                        onTap: () {
                          // One choice needs no menu. Otherwise the menu says
                          // its name, for a child who cannot read it.
                          if (options.length == 1) {
                            return openScreen(context, options.single.builder);
                          }
                          ref
                              .read(audioServiceProvider)
                              .speak(section.label(strings), settings.language);
                          openScreen(
                            context,
                            (_) => MenuScreen(
                              title: section.label(strings),
                              color: section.color,
                              options: options,
                            ),
                          );
                        },
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// Says hello, and shows the stars and badges collected so far.
class _GreetingCard extends ConsumerWidget {
  const _GreetingCard({
    required this.greeting,
    required this.stars,
    required this.avatar,
  });

  final String avatar;

  final String greeting;
  final int stars;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final badges = StarBadge.earnedWith(stars);
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(28),
        boxShadow: [
          BoxShadow(
            color: AppColors.ink.withValues(alpha: 0.18),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: CustomPaint(
          painter: const Scenery(),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 12, 18),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(greeting, style: text.headlineMedium),
                      const SizedBox(height: 8),
                      Semantics(
                        label:
                            '$stars ${strings.stars}, ${badges.length} ${strings.badges}',
                        excludeSemantics: true,
                        child: Row(
                          children: [
                            const Icon(
                              Icons.star_rounded,
                              color: AppColors.star,
                              size: 36,
                            ),
                            const SizedBox(width: 4),
                            Text('$stars', style: text.titleLarge),
                            const SizedBox(width: 12),
                            Flexible(
                              child: SizedBox(
                                height: 36,
                                child: FittedBox(
                                  fit: BoxFit.scaleDown,
                                  child: Row(
                                    children: [
                                      for (final badge in badges)
                                        EmojiPicture(badge.picture, size: 34),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                _HelloFriend(avatar: avatar),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Says hello and dances when touched.
class _HelloFriend extends ConsumerStatefulWidget {
  const _HelloFriend({required this.avatar});

  final String avatar;

  @override
  ConsumerState<_HelloFriend> createState() => _HelloFriendState();
}

class _HelloFriendState extends ConsumerState<_HelloFriend> {
  int _dances = 0;

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    return Semantics(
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
        child: SizedBox.square(
          dimension: 92,
          child: Center(
            child: _dances == 0
                ? EmojiPicture(widget.avatar, size: 84)
                : DancingFriend(
                    widget.avatar,
                    key: ValueKey(_dances),
                    size: 84,
                  ),
          ),
        ),
      ),
    );
  }
}
