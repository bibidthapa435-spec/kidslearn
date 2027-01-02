import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/strings.dart';
import '../../../core/l10n/strings_provider.dart';
import '../../../core/services/sound_effect.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/child_widgets.dart';
import '../../content/domain/learning_level.dart';
import '../../profile/domain/child_profile.dart';
import '../../profile/presentation/profile_notifier.dart';
import '../../settings/domain/app_settings.dart';
import '../../settings/presentation/settings_notifier.dart';

void _open(BuildContext context, Widget screen) =>
    Navigator.push(context, MaterialPageRoute<void>(builder: (_) => screen));

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // The language is chosen on the next screen, so this one is in English.
    const strings = Strings(AppLanguage.english);
    return ScrollingPage(
      children: [
        ExcludeSemantics(
          child: Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxHeight: MediaQuery.sizeOf(context).height * 0.58,
              ),
              child: AspectRatio(
                aspectRatio: 852 / 1386,
                child: Container(
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(32),
                    border: Border.all(color: Colors.white, width: 5),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: Image.asset(
                    'assets/images/welcome.webp',
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),
        ),
        const SizedBox(height: 16),
        Text(
          strings.appName,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 20),
        BigButton(
          label: strings.start,
          icon: Icons.play_arrow_rounded,
          sound: SoundEffect.play,
          onPressed: () => _open(context, const LanguageScreen()),
        ),
      ],
    );
  }
}

class LanguageScreen extends ConsumerWidget {
  const LanguageScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    Widget card(AppLanguage language, String symbol, String name) => TapCard(
      sound: SoundEffect.select,
      onTap: () {
        ref.read(settingsProvider.notifier).setLanguage(language);
        _open(context, const ProfileScreen());
      },
      padding: const EdgeInsets.all(24),
      child: Row(
        children: [
          ExcludeSemantics(
            child: Text(
              symbol,
              style: const TextStyle(
                fontSize: 56,
                fontWeight: FontWeight.w800,
                color: AppColors.primary,
              ),
            ),
          ),
          const SizedBox(width: 24),
          Expanded(
            child: Text(
              name,
              style: Theme.of(context).textTheme.headlineMedium,
            ),
          ),
        ],
      ),
    );
    return ScrollingPage(
      onBack: () => Navigator.pop(context),
      backLabel: strings.back,
      children: [
        card(AppLanguage.nepali, 'क', 'नेपाली'),
        const SizedBox(height: 20),
        card(AppLanguage.english, 'A', 'English'),
      ],
    );
  }
}

class ProfileScreen extends ConsumerStatefulWidget {
  const ProfileScreen({super.key});

  @override
  ConsumerState<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends ConsumerState<ProfileScreen> {
  final _nickname = TextEditingController();
  String _avatar = ChildProfile.avatars.first;

  @override
  void dispose() {
    _nickname.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    return ScrollingPage(
      onBack: () => Navigator.pop(context),
      backLabel: strings.back,
      children: [
        Text(
          strings.chooseFriend,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineMedium,
        ),
        const SizedBox(height: 20),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 12,
          runSpacing: 12,
          children: [
            for (final avatar in ChildProfile.avatars)
              Semantics(
                selected: avatar == _avatar,
                label: avatar,
                child: TapCard(
                  key: ValueKey(avatar),
                  sound: SoundEffect.select,
                  color: avatar == _avatar
                      ? const Color(0xFFFFD98A)
                      : Colors.white,
                  onTap: () => setState(() => _avatar = avatar),
                  child: EmojiPicture(avatar, size: 60),
                ),
              ),
          ],
        ),
        const SizedBox(height: 24),
        TextField(
          controller: _nickname,
          maxLength: 20,
          textCapitalization: TextCapitalization.words,
          style: Theme.of(context).textTheme.titleLarge,
          decoration: InputDecoration(
            labelText: strings.nickname,
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(20)),
          ),
        ),
        const SizedBox(height: 16),
        BigButton(
          label: strings.next,
          icon: Icons.arrow_forward_rounded,
          sound: SoundEffect.next,
          onPressed: () => _open(
            context,
            LevelScreen(nickname: _nickname.text.trim(), avatar: _avatar),
          ),
        ),
      ],
    );
  }
}

class LevelScreen extends ConsumerWidget {
  const LevelScreen({super.key, required this.nickname, required this.avatar});

  final String nickname;
  final String avatar;

  static const _pictures = {
    LearningLevel.nursery: '🌱',
    LearningLevel.lkg: '🌿',
    LearningLevel.ukg: '🌳',
  };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final text = Theme.of(context).textTheme;
    return ScrollingPage(
      onBack: () => Navigator.pop(context),
      backLabel: strings.back,
      children: [
        Text(
          strings.chooseLevel,
          textAlign: TextAlign.center,
          style: text.headlineMedium,
        ),
        const SizedBox(height: 20),
        for (final level in LearningLevel.values)
          Padding(
            padding: const EdgeInsets.only(bottom: 16),
            child: TapCard(
              key: ValueKey(level),
              // A class opens, with everything in it.
              sound: SoundEffect.unlock,
              onTap: () {
                // Saving the profile turns the first route into Home.
                ref
                    .read(profileProvider.notifier)
                    .setProfile(
                      ChildProfile(
                        nickname: nickname,
                        avatar: avatar,
                        level: level,
                      ),
                    );
                Navigator.popUntil(context, (route) => route.isFirst);
              },
              padding: const EdgeInsets.all(20),
              child: Row(
                children: [
                  EmojiPicture(_pictures[level]!, size: 64),
                  const SizedBox(width: 20),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(strings.level(level), style: text.headlineMedium),
                        Text(strings.ages(level), style: text.titleLarge),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
