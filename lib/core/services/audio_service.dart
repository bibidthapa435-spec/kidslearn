import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/settings/domain/app_settings.dart';
import '../../features/settings/presentation/settings_notifier.dart';
import 'audio_output.dart';

final audioOutputProvider = Provider<AudioOutput>((ref) => DeviceAudioOutput());

final audioServiceProvider = Provider<AudioService>((ref) {
  final audio = AudioService(
    ref.watch(audioOutputProvider),
    () => ref.read(settingsProvider),
  );
  ref.listen(settingsProvider, (before, now) => audio.settingsChanged(now));
  final lifecycle = AppLifecycleListener(
    onHide: () => audio.inBackground = true,
    onShow: () => audio.inBackground = false,
  );
  audio.startMusic();
  ref.onDispose(() {
    lifecycle.dispose();
    audio.dispose();
  });
  return audio;
});

/// Checked again each time a screen that needs it opens, because a parent may
/// have just installed a voice.
final voiceMatchProvider = FutureProvider.autoDispose
    .family<VoiceMatch, AppLanguage>(
      (ref, language) => ref.watch(audioServiceProvider).findVoice(language),
    );

/// The only way screens make sound. It applies the parent's settings, and gives
/// everything its turn: a chime, then the voice, and music only when neither
/// has anything to say.
class AudioService {
  AudioService(this._output, this._settings);

  final AudioOutput _output;
  final AppSettings Function() _settings;
  bool _inBackground = false;
  bool _resting = false;
  bool _makingMusic = false;

  /// Runs while a chime is sounding. [_next] is what waits for it.
  Timer? _chime;
  VoidCallback? _next;

  /// From the first word until a quiet moment after the last one.
  bool _talking = false;
  Timer? _quiet;
  int _speech = 0;
  bool _welcomeWaiting = false;

  /// What the music was last asked to do.
  double? _musicVolume;

  /// Full volume is kept well below the phone's, so nothing startles.
  static const _effectGain = 0.7;
  static const _musicGain = 0.3;

  /// Nothing may be heard once the app is off the screen.
  set inBackground(bool value) {
    _inBackground = value;
    if (value) stop();
    _updateMusic();
  }

  /// Silent while the break screen asks the child to rest.
  set resting(bool value) {
    _resting = value;
    if (value) stop();
    _updateMusic();
  }

  /// Silences the background music while the child plays a tune.
  set makingMusic(bool value) {
    _makingMusic = value;
    _updateMusic();
  }

  bool get _mayPlay => _settings().soundOn && !_inBackground && !_resting;

  void settingsChanged(AppSettings now) {
    if (!now.canHearVoice) stop();
    _updateMusic();
  }

  Future<VoiceMatch> findVoice(AppLanguage language) async {
    try {
      return await _output.findVoice(language);
    } catch (error) {
      debugPrint('Voice check failed: $error');
      return VoiceMatch.none;
    }
  }

  /// Says [text], after any chime that is still sounding. A newer request
  /// replaces an older one. Completes when the words have been said.
  Future<void> speak(String text, AppLanguage language) {
    _next = null;
    if (!(_chime?.isActive ?? false)) return _say(text, language);
    final said = Completer<void>();
    _next = () => _say(text, language).whenComplete(said.complete);
    return said.future;
  }

  Future<void> _say(String text, AppLanguage language) async {
    final settings = _settings();
    if (!_mayPlay || !settings.voiceOn) return;
    final request = ++_speech;
    _quiet?.cancel();
    _talking = true;
    _updateMusic();
    await _guard(
      () => _output.speak(
        text,
        language,
        volume: settings.voiceVolume,
        slow: settings.slowVoice,
      ),
    );
    // Long enough that music does not come and go between two cards.
    if (request == _speech && _talking) _quietAfter(const Duration(seconds: 8));
  }

  void _quietAfter(Duration pause) {
    _quiet?.cancel();
    _quiet = Timer(pause, () {
      _talking = false;
      _updateMusic();
    });
  }

  /// The opening tune. [afterTouch] keeps it for the first touch, because a
  /// browser allows no sound before that.
  void welcome({bool afterTouch = kIsWeb}) {
    if (afterTouch) {
      _welcomeWaiting = true;
      return;
    }
    if (!_play(SoundEffect.welcome)) return;
    // The music waits until the tune has ended.
    _talking = true;
    _updateMusic();
    _quietAfter(SoundEffect.welcome.length);
  }

  /// One bar of the xylophone, from 0.
  void note(int bar) => _play(SoundEffect.notes[bar]);

  /// The child's friend jumps.
  void boing() => _play(SoundEffect.boing);

  void tap() {
    if (_welcomeWaiting) {
      _welcomeWaiting = false;
      return welcome(afterTouch: false);
    }
    _play(SoundEffect.tap);
    // A browser allows music only after the first touch.
    _updateMusic();
  }

  void correct() => _play(SoundEffect.correct);

  void wrong() => _play(SoundEffect.wrong);

  /// For a star, or the badge that the star completed.
  void star({required bool newBadge}) =>
      _play(newBadge ? SoundEffect.badge : SoundEffect.star);

  /// The end of an activity: the celebration, its star, then kind words.
  void finished({required bool newBadge, (String, AppLanguage)? praise}) {
    stop();
    _play(SoundEffect.finish);
    void reward() {
      star(newBadge: newBadge);
      if (praise case (final text, final language)) speak(text, language);
    }

    if (_chime?.isActive ?? false) {
      _next = reward;
    } else {
      reward();
    }
  }

  /// False when the settings or the moment do not allow it.
  bool _play(SoundEffect effect) {
    final volume = _settings().effectsVolume * _effectGain;
    if (!_mayPlay || volume == 0) return false;
    _guard(() => _output.play(effect, volume));
    if (effect.length == Duration.zero) return true;
    _chime?.cancel();
    _next = null;
    _chime = Timer(effect.length, () {
      final next = _next;
      _next = null;
      next?.call();
    });
    return true;
  }

  /// Ends speech and effects, and anything waiting its turn.
  Future<void> stop() {
    _chime?.cancel();
    _next = null;
    _speech++;
    if (_talking) _quietAfter(const Duration(milliseconds: 1500));
    return _guard(_output.stop);
  }

  void startMusic() => _updateMusic();

  void _updateMusic() {
    final settings = _settings();
    final volume = _mayPlay && settings.musicOn && !_talking && !_makingMusic
        ? settings.musicVolume * _musicGain
        : null;
    if (volume == _musicVolume) return;
    _musicVolume = volume;
    _guard(() => _output.music(volume), onError: () => _musicVolume = null);
  }

  void dispose() {
    _chime?.cancel();
    _quiet?.cancel();
    _next = null;
    _speech++;
    _talking = false;
    _guard(() => _output.music(null));
  }

  Future<void> _guard(
    Future<void> Function() action, {
    VoidCallback? onError,
  }) async {
    try {
      await action();
    } catch (error) {
      debugPrint('Audio failed: $error');
      onError?.call();
    }
  }
}
