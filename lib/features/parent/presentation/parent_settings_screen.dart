import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/audio_service.dart';
import '../../../core/widgets/child_widgets.dart';
import '../../../core/widgets/menu_widgets.dart';
import '../../content/domain/learning_level.dart';
import '../../profile/domain/child_profile.dart';
import '../../profile/presentation/profile_notifier.dart';
import '../../progress/presentation/progress_notifier.dart';
import '../../settings/domain/app_settings.dart';
import '../../settings/presentation/settings_notifier.dart';
import 'parent_strings.dart';
import 'parent_widgets.dart';
import 'sound_settings_card.dart';

class ParentSettingsScreen extends ConsumerWidget {
  const ParentSettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(parentStringsProvider);
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final profile = ref.watch(profileProvider);
    if (profile == null) return const SizedBox();
    return ParentPage(
      title: strings.settings,
      children: [
        ParentCard(
          title: strings.languageLabel,
          child: _Choices(
            options: const {
              AppLanguage.nepali: 'नेपाली',
              AppLanguage.english: 'English',
            },
            selected: settings.language,
            onSelected: notifier.setLanguage,
          ),
        ),
        const SoundSettingsCard(),
        ParentCard(
          child: ListTile(
            key: const ValueKey('profile'),
            contentPadding: EdgeInsets.zero,
            leading: EmojiPicture(profile.avatar, size: 40),
            title: Text(strings.profile),
            subtitle: Text(
              profile.nickname.isEmpty ? strings.noName : profile.nickname,
            ),
            trailing: const Icon(Icons.chevron_right_rounded),
            onTap: () => openScreen(context, (_) => const EditProfileScreen()),
          ),
        ),
        ParentCard(
          title: strings.preferences,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(strings.classLabel),
              _Choices(
                options: {
                  for (final level in LearningLevel.values)
                    level: strings.child.level(level),
                },
                selected: profile.level,
                onSelected: (level) => ref
                    .read(profileProvider.notifier)
                    .setProfile(
                      ChildProfile(
                        nickname: profile.nickname,
                        avatar: profile.avatar,
                        level: level,
                      ),
                    ),
              ),
              const SizedBox(height: 16),
              Text(strings.dailyGoal),
              _Choices(
                options: {
                  for (final goal in AppSettings.dailyGoals)
                    goal: strings.goal(goal),
                },
                selected: settings.dailyGoal,
                onSelected: notifier.setDailyGoal,
              ),
              const SizedBox(height: 16),
              Text(strings.breakReminder),
              Text(
                strings.breakHint,
                style: Theme.of(context).textTheme.bodySmall,
              ),
              _Choices(
                options: {
                  for (final minutes in AppSettings.breakChoices)
                    minutes: minutes == 0
                        ? strings.off
                        : strings.minutes(minutes),
                },
                selected: settings.breakMinutes,
                onSelected: notifier.setBreakMinutes,
              ),
            ],
          ),
        ),
        ParentCard(
          child: ListTile(
            key: const ValueKey('reset'),
            contentPadding: EdgeInsets.zero,
            iconColor: ParentColors.danger,
            textColor: ParentColors.danger,
            leading: const Icon(Icons.restart_alt_rounded),
            title: Text(strings.reset),
            onTap: () => _reset(context, ref, strings),
          ),
        ),
      ],
    );
  }

  Future<void> _reset(
    BuildContext context,
    WidgetRef ref,
    ParentStrings strings,
  ) async {
    final audio = ref.read(audioServiceProvider)..tap();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => Theme(
        data: parentTheme,
        child: AlertDialog(
          scrollable: true,
          title: Text(strings.resetTitle),
          content: Text(strings.resetBody),
          actions: [
            TextButton(
              onPressed: () {
                audio.play(SoundEffect.back);
                Navigator.pop(context, false);
              },
              child: Text(strings.cancel),
            ),
            FilledButton(
              key: const ValueKey('confirmReset'),
              style: FilledButton.styleFrom(
                backgroundColor: ParentColors.danger,
              ),
              onPressed: () {
                audio.play(SoundEffect.clear);
                Navigator.pop(context, true);
              },
              child: Text(strings.reset),
            ),
          ],
        ),
      ),
    );
    if (confirmed != true || !context.mounted) return;
    ref.read(progressProvider.notifier).reset();
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(strings.resetDone)));
  }
}

class _Choices<T> extends ConsumerWidget {
  const _Choices({
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final Map<T, String> options;
  final T selected;
  final ValueChanged<T> onSelected;

  @override
  Widget build(BuildContext context, WidgetRef ref) => Wrap(
    spacing: 8,
    children: [
      for (final MapEntry(key: value, value: label) in options.entries)
        ChoiceChip(
          label: Text(label),
          selected: value == selected,
          onSelected: (_) {
            ref.read(audioServiceProvider).play(SoundEffect.toggle);
            onSelected(value);
          },
        ),
    ],
  );
}

class EditProfileScreen extends ConsumerStatefulWidget {
  const EditProfileScreen({super.key});

  @override
  ConsumerState<EditProfileScreen> createState() => _EditProfileScreenState();
}

class _EditProfileScreenState extends ConsumerState<EditProfileScreen> {
  late final ChildProfile _before = ref.read(profileProvider)!;
  late final _nickname = TextEditingController(text: _before.nickname);
  late String _avatar = _before.avatar;

  @override
  void dispose() {
    _nickname.dispose();
    super.dispose();
  }

  void _save() {
    ref.read(audioServiceProvider).tap();
    ref
        .read(profileProvider.notifier)
        .setProfile(
          ChildProfile(
            nickname: _nickname.text.trim(),
            avatar: _avatar,
            level: _before.level,
          ),
        );
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(parentStringsProvider);
    return ParentPage(
      title: strings.profile,
      children: [
        ParentCard(
          child: TextField(
            controller: _nickname,
            maxLength: 20,
            textCapitalization: TextCapitalization.words,
            decoration: InputDecoration(labelText: strings.nickname),
          ),
        ),
        ParentCard(
          title: strings.friend,
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final avatar in ChildProfile.avatars)
                ChoiceChip(
                  key: ValueKey(avatar),
                  showCheckmark: false,
                  label: Text(avatar, style: const TextStyle(fontSize: 32)),
                  selected: avatar == _avatar,
                  onSelected: (_) {
                    ref.read(audioServiceProvider).play(SoundEffect.select);
                    setState(() => _avatar = avatar);
                  },
                ),
            ],
          ),
        ),
        FilledButton(onPressed: _save, child: Text(strings.save)),
      ],
    );
  }
}
