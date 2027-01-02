import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/services/audio_output.dart';
import '../../../core/services/audio_service.dart';
import '../../settings/domain/app_settings.dart';
import '../../settings/presentation/settings_notifier.dart';
import 'parent_strings.dart';
import 'parent_widgets.dart';

/// Every sound choice, with a way to hear each one.
class SoundSettingsCard extends ConsumerWidget {
  const SoundSettingsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(parentStringsProvider);
    final settings = ref.watch(settingsProvider);
    final notifier = ref.read(settingsProvider.notifier);
    final audio = ref.read(audioServiceProvider);
    void sample(AppLanguage language) =>
        audio.speak(strings.voiceSample(language), language);

    Widget toggle(
      String key,
      String title,
      bool value,
      ValueChanged<bool> onChanged, [
      String? subtitle,
    ]) => SwitchListTile(
      key: ValueKey(key),
      contentPadding: EdgeInsets.zero,
      title: Text(title),
      subtitle: subtitle == null ? null : Text(subtitle),
      value: value,
      onChanged: (on) => audio.toggled(() => onChanged(on)),
    );

    return ParentCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          toggle(
            'soundOn',
            strings.sound,
            settings.soundOn,
            (on) => notifier.setSound(soundOn: on),
            strings.soundHint,
          ),
          if (settings.soundOn) ...[
            _Volume(
              key: const ValueKey('masterVolume'),
              label: strings.masterVolume,
              value: settings.masterVolume,
              min: 0.2,
              onChanged: (v) => notifier.setSound(masterVolume: v),
              onChosen: audio.correct,
            ),
            const Divider(),
            toggle(
              'voiceOn',
              strings.voice,
              settings.voiceOn,
              (on) => notifier.setSound(voiceOn: on),
              strings.voiceHint,
            ),
            if (settings.voiceOn) ...[
              _Volume(
                key: const ValueKey('voiceVolume'),
                label: strings.voiceVolume,
                value: settings.voiceVolume,
                min: 0.2,
                onChanged: (v) => notifier.setSound(voiceVolume: v),
                onChosen: () => sample(settings.language),
              ),
              toggle(
                'slowVoice',
                strings.slowVoice,
                settings.slowVoice,
                (on) => notifier.setSound(slowVoice: on),
              ),
              for (final language in AppLanguage.values)
                _VoiceRow(language: language, onTest: () => sample(language)),
            ],
            const Divider(),
            toggle(
              'effectsOn',
              strings.effects,
              settings.effectsOn,
              (on) => notifier.setSound(effectsOn: on),
              strings.effectsHint,
            ),
            if (settings.effectsOn)
              _Volume(
                key: const ValueKey('effectsVolume'),
                label: strings.effectsVolume,
                value: settings.effectsVolume,
                onChanged: (v) => notifier.setSound(effectsVolume: v),
                onChosen: audio.correct,
              ),
            const Divider(),
            toggle(
              'musicOn',
              strings.music,
              settings.musicOn,
              (on) => notifier.setSound(musicOn: on),
              strings.musicHint,
            ),
            if (settings.musicOn)
              _Volume(
                key: const ValueKey('musicVolume'),
                label: strings.musicVolume,
                value: settings.musicVolume,
                min: 0.2,
                onChanged: (v) => notifier.setSound(musicVolume: v),
              ),
          ],
        ],
      ),
    );
  }
}

class _Volume extends StatelessWidget {
  const _Volume({
    super.key,
    required this.label,
    required this.value,
    required this.onChanged,
    this.onChosen,
    this.min = 0,
  });

  final String label;
  final double value;
  final double min;
  final ValueChanged<double> onChanged;

  /// Plays an example once the finger is lifted.
  final VoidCallback? onChosen;

  @override
  Widget build(BuildContext context) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      const SizedBox(height: 8),
      Text(label),
      Row(
        children: [
          Icon(value == 0 ? Icons.volume_off_rounded : Icons.volume_up_rounded),
          Expanded(
            child: Slider(
              value: value.clamp(min, 1),
              min: min,
              divisions: ((1 - min) * 5).round(),
              semanticFormatterCallback: (v) => '$label ${(v * 100).round()}%',
              // Tidied, so that 0.6000000001 is never what gets saved.
              onChanged: (v) => onChanged((v * 5).round() / 5),
              onChangeEnd: (_) => onChosen?.call(),
            ),
          ),
        ],
      ),
    ],
  );
}

/// Says which voice the phone has for [language], and lets a parent hear it.
class _VoiceRow extends ConsumerWidget {
  const _VoiceRow({required this.language, required this.onTest});

  final AppLanguage language;
  final VoidCallback onTest;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(parentStringsProvider);
    final match = ref.watch(voiceMatchProvider(language)).value;
    return ListTile(
      key: ValueKey('voice_${language.name}'),
      contentPadding: EdgeInsets.zero,
      title: Text(strings.languageName(language)),
      subtitle: Text(
        match == null ? '…' : strings.voiceStatus(match, language),
      ),
      trailing: IconButton(
        tooltip: strings.hearVoice,
        icon: const Icon(Icons.play_circle_rounded, size: 36),
        onPressed: match == null || match == VoiceMatch.none ? null : onTest,
      ),
    );
  }
}
