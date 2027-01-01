import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../features/settings/domain/app_settings.dart';
import '../../features/settings/presentation/settings_notifier.dart';

enum SoundEffect { tap, success }

/// The device side of audio. Tests replace it with a recording fake.
abstract interface class AudioOutput {
  /// False when the phone has no voice for [language].
  Future<bool> canSpeak(AppLanguage language);
  Future<void> speak(String text, AppLanguage language);
  Future<void> play(SoundEffect effect);
  Future<void> stop();
}

class DeviceAudioOutput implements AudioOutput {
  final _tts = FlutterTts();

  /// One player each, so a tap cannot cut off the chime that follows it.
  final _players = <SoundEffect, AudioPlayer>{};

  /// Few phones have a Nepali voice. A Hindi voice can read Devanagari.
  static const _voices = {
    AppLanguage.nepali: ['ne-NP', 'hi-IN'],
    AppLanguage.english: ['en-IN', 'en-GB', 'en-US'],
  };
  final _chosenVoice = <AppLanguage, String>{};

  /// Rises with every request. Each step below waits for the phone, so a quick
  /// second tap could otherwise change the voice under the first word.
  int _latest = 0;

  /// Voices can take a moment to load, so a miss is checked again before it
  /// is believed.
  @override
  Future<bool> canSpeak(AppLanguage language) async {
    for (var tries = 1; ; tries++) {
      if (await _voiceFor(language) != null) return true;
      if (tries == 4) return false;
      await Future<void>.delayed(const Duration(milliseconds: 700));
    }
  }

  @override
  Future<void> speak(String text, AppLanguage language) async {
    final request = ++_latest;
    final voice = await _voiceFor(language);
    if (voice == null || request != _latest) return;
    for (final step in [
      _tts.stop,
      () => _tts.setLanguage(voice),
      () => _tts.setSpeechRate(0.4),
    ]) {
      await step();
      if (request != _latest) return;
    }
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
    final player = _players[effect] ??= AudioPlayer();
    await player.stop();
    await player.play(AssetSource('sounds/${effect.name}.wav'), volume: 0.5);
  }

  @override
  Future<void> stop() async {
    _latest++;
    await _tts.stop();
    for (final player in _players.values) {
      await player.stop();
    }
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
  final lifecycle = AppLifecycleListener(
    onHide: () => audio.inBackground = true,
    onShow: () => audio.inBackground = false,
  );
  ref.onDispose(lifecycle.dispose);
  return audio;
});

/// Checked again each time a listening game opens, because a parent may have
/// just installed a voice.
final canSpeakProvider = FutureProvider.autoDispose.family<bool, AppLanguage>(
  (ref, language) => ref.watch(appAudioProvider).canSpeak(language),
);

/// The only way screens make sound, so mute and error handling live here.
class AppAudio {
  AppAudio(this._output, this._soundOn);

  final AudioOutput _output;
  final bool Function() _soundOn;
  bool _inBackground = false;

  /// Nothing may talk once the app is off the screen.
  set inBackground(bool value) {
    _inBackground = value;
    if (value) stop();
  }

  Future<bool> canSpeak(AppLanguage language) async {
    try {
      return await _output.canSpeak(language);
    } catch (error) {
      debugPrint('Voice check failed: $error');
      return false;
    }
  }

  Future<void> speak(String text, AppLanguage language) =>
      _whenOn(() => _output.speak(text, language));

  Future<void> tap() => _whenOn(() => _output.play(SoundEffect.tap));

  Future<void> success() => _whenOn(() => _output.play(SoundEffect.success));

  Future<void> stop() => _guard(_output.stop);

  Future<void> _whenOn(Future<void> Function() action) async {
    if (_soundOn() && !_inBackground) await _guard(action);
  }

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } catch (error) {
      debugPrint('Audio failed: $error');
    }
  }
}
