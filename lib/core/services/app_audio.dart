import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../features/settings/domain/app_settings.dart';
import '../../features/settings/presentation/settings_notifier.dart';

enum SoundEffect { tap, success }

/// The device side of audio. Tests replace it with a recording fake.
abstract interface class AudioOutput {
  Future<void> speak(String text, AppLanguage language);
  Future<void> play(SoundEffect effect);
  Future<void> stop();
}

class DeviceAudioOutput implements AudioOutput {
  final _tts = FlutterTts();
  final _player = AudioPlayer();

  /// Few phones have a Nepali voice. A Hindi voice can read Devanagari.
  static const _voices = {
    AppLanguage.nepali: ['ne-NP', 'hi-IN'],
    AppLanguage.english: ['en-IN', 'en-GB', 'en-US'],
  };
  final _chosenVoice = <AppLanguage, String>{};

  @override
  Future<void> speak(String text, AppLanguage language) async {
    final voice = await _voiceFor(language);
    if (voice == null) return;
    await _tts.stop();
    await _tts.setLanguage(voice);
    await _tts.setSpeechRate(0.4);
    await _tts.speak(text);
  }

  /// Only successes are remembered: voices can finish loading, or be
  /// installed, after the first try.
  Future<String?> _voiceFor(AppLanguage language) async {
    final known = _chosenVoice[language];
    if (known != null) return known;
    for (final voice in _voices[language]!) {
      if (await _tts.isLanguageAvailable(voice) == true) {
        return _chosenVoice[language] = voice;
      }
    }
    return null;
  }

  @override
  Future<void> play(SoundEffect effect) async {
    await _player.stop();
    await _player.play(AssetSource('sounds/${effect.name}.wav'), volume: 0.5);
  }

  @override
  Future<void> stop() async {
    await _tts.stop();
    await _player.stop();
  }
}

final audioOutputProvider = Provider<AudioOutput>((ref) => DeviceAudioOutput());

final appAudioProvider = Provider<AppAudio>((ref) {
  final audio = AppAudio(
    ref.watch(audioOutputProvider),
    () => ref.read(settingsProvider).soundOn,
  );
  ref.listen(settingsProvider.select((s) => s.soundOn), (_, soundOn) {
    if (!soundOn) audio.stop();
  });
  return audio;
});

/// The only way screens make sound, so mute and error handling live here.
class AppAudio {
  AppAudio(this._output, this._soundOn);

  final AudioOutput _output;
  final bool Function() _soundOn;

  Future<void> speak(String text, AppLanguage language) =>
      _whenOn(() => _output.speak(text, language));

  Future<void> tap() => _whenOn(() => _output.play(SoundEffect.tap));

  Future<void> success() => _whenOn(() => _output.play(SoundEffect.success));

  Future<void> stop() => _guard(_output.stop);

  Future<void> _whenOn(Future<void> Function() action) async {
    if (_soundOn()) await _guard(action);
  }

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } catch (error) {
      debugPrint('Audio failed: $error');
    }
  }
}
