import 'dart:async';
import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/settings/domain/app_settings.dart';
import '../../features/settings/presentation/settings_notifier.dart';
import 'audio_output.dart';

export 'sound_effect.dart';

final audioOutputProvider = Provider<AudioOutput>((ref) {
  final output = DeviceAudioOutput();
  ref.onDispose(output.dispose);
  return output;
});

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
  audio
    ..preload()
    ..startMusic();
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

/// Something to say once the effects before it have ended.
class _Speech {
  _Speech(this.text, this.language, this.clip, this.animal);

  final String text;
  final AppLanguage language;
  final String? clip;
  final String? animal;

  /// Completes when it was said, or will never be.
  final said = Completer<void>();
}

/// The only way screens make sound. It applies the parent's settings, and gives
/// everything its turn by [SoundRank]: effects, then the voice, and music only
/// when neither has anything to say.
class AudioService {
  AudioService(this._output, this._settings);

  final AudioOutput _output;
  final AppSettings Function() _settings;
  bool _inBackground = false;
  bool _resting = false;
  bool _makingMusic = false;

  /// The effect that is sounding, until [_turn] ends it. Then come the effects
  /// that are waiting, and last of all the voice.
  SoundEffect? _sounding;
  Timer? _turn;
  final _waiting = Queue<SoundEffect>();
  _Speech? _nextSpeech;

  /// Runs for a moment after each sound. One action of a child may reach here
  /// twice, such as a Back button and the screen that it closes, and small
  /// hands can drum on a button. Neither should rattle.
  Timer? _justPlayed;
  static const _oneTouch = Duration(milliseconds: 60);

  /// From the first word until a quiet moment after the last one.
  bool _talking = false;
  Timer? _quiet;

  _Speech? _saying;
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

  double get _effectVolume {
    final settings = _settings();
    return _mayPlay && settings.effectsOn
        ? settings.effectsVolume * settings.masterVolume * _effectGain
        : 0;
  }

  Future<void> preload() => _guard(_output.preload);

  void settingsChanged(AppSettings now) {
    if (!now.canHearVoice) {
      stop();
    } else if (!now.effectsOn) {
      _waiting.clear();
    }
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

  /// Says [text], after any effect that is still sounding. A newer request
  /// replaces an older one. Completes when the words have been said.
  ///
  /// A recording named [clip] is used instead of the phone's voice when the app
  /// has one, and the voice of [animal] follows.
  Future<void> speak(
    String text,
    AppLanguage language, {
    String? clip,
    String? animal,
  }) {
    _dropNextSpeech();
    final speech = _Speech(text, language, clip, animal);
    if (_sounding == null && _waiting.isEmpty) {
      _say(speech);
    } else {
      _nextSpeech = speech;
    }
    return speech.said.future;
  }

  Future<void> _say(_Speech speech) async {
    final settings = _settings();
    final animal = _effectVolume > 0 ? speech.animal : null;
    if (_mayPlay && (settings.voiceOn || animal != null)) {
      _quiet?.cancel();
      _talking = true;
      _saying = speech;
      _updateMusic();
      if (settings.voiceOn) {
        await _guard(
          () => _output.speak(
            speech.text,
            speech.language,
            volume: settings.voiceVolume * settings.masterVolume,
            slow: settings.slowVoice,
            clip: speech.clip,
          ),
        );
      }
      if (animal != null && _saying == speech) {
        await _guard(() => _output.animal(animal, _effectVolume));
      }
      if (_saying == speech) {
        _saying = null;
        // Long enough that music does not come and go between two cards.
        if (_talking) _quietAfter(const Duration(seconds: 8));
      }
    }
    if (!speech.said.isCompleted) speech.said.complete();
  }

  void _dropNextSpeech() {
    _nextSpeech?.said.complete();
    _nextSpeech = null;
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
    _welcomeWaiting = afterTouch;
    if (!afterTouch) play(SoundEffect.welcome);
  }

  /// One bar of the xylophone, from 0.
  void note(int bar) => play(SoundEffect.notes[bar]);

  /// The child's friend jumps.
  void boing() => play(SoundEffect.boing);

  void tap() => play(SoundEffect.tap);

  void correct() => play(SoundEffect.correct);

  void wrong() => play(SoundEffect.wrong);

  /// A screen closes. The button that closed it may already have been heard.
  void screenClosed() => play(SoundEffect.back);

  /// A screen opens, which may be just as true.
  void screenOpened() => play(SoundEffect.navigate);

  /// Clicks for a switch. It is tried before and after [change], so that
  /// turning the sound off or on is heard too.
  void toggled(VoidCallback change) {
    play(SoundEffect.toggle);
    change();
    play(SoundEffect.toggle);
  }

  /// What a star brought with it, one after another.
  void rewarded(Iterable<SoundEffect> rewards) => rewards.forEach(play);

  /// The end of an activity: its [tune], its [rewards], then kind words.
  void finished({
    SoundEffect tune = SoundEffect.finish,
    Iterable<SoundEffect> rewards = const [SoundEffect.star],
    (String, AppLanguage)? praise,
  }) {
    stop();
    rewarded([tune, ...rewards]);
    if (praise case (final text, final language)) speak(text, language);
  }

  /// Plays [effect] now, or when its turn comes.
  void play(SoundEffect effect) {
    if (effect.rank == SoundRank.touch && _welcomeWaiting) {
      return welcome(afterTouch: false);
    }
    if (_effectVolume == 0) {
      // A browser allows music only after the first touch.
      return _updateMusic();
    }
    switch (effect.rank) {
      case SoundRank.note:
        _guard(() => _output.play(effect, _effectVolume));
      case SoundRank.touch:
        if (_justPlayed?.isActive ?? false) return;
        // Right and wrong are short, and matter more than the touch.
        if (_sounding?.rank == SoundRank.feedback) return;
        // The child has moved on, so the party is over.
        if (_sounding?.rank == SoundRank.reward) stop();
        _start(effect);
      case SoundRank.feedback:
        _hush();
        if (_sounding?.rank == SoundRank.touch) {
          // Of two quick answers, only the last one counts.
          _waiting
            ..removeWhere((e) => e.rank == effect.rank)
            ..add(effect);
        } else {
          if (_sounding?.rank == SoundRank.reward) stop();
          _start(effect);
        }
      case SoundRank.reward:
        _hush();
        _sounding == null ? _start(effect) : _waiting.add(effect);
    }
    _justPlayed?.cancel();
    _justPlayed = Timer(_oneTouch, () {});
    _updateMusic();
  }

  void _start(SoundEffect effect) {
    _sounding = effect;
    _turn?.cancel();
    _turn = Timer(effect.length, _nextTurn);
    _guard(() => _output.play(effect, _effectVolume));
  }

  void _nextTurn() {
    _sounding = null;
    if (_waiting.isNotEmpty) {
      _start(_waiting.removeFirst());
    } else if (_nextSpeech case final speech?) {
      _nextSpeech = null;
      _say(speech);
    }
    _updateMusic();
  }

  /// Stops a word that is being said, so that no chime is heard over it.
  void _hush() {
    if (_saying == null) return;
    _saying = null;
    _quietAfter(const Duration(milliseconds: 1500));
    _guard(_output.hush);
  }

  /// Ends speech and effects, and anything waiting its turn. A touch rings out:
  /// it is over in a moment, and often what led here.
  Future<void> stop() {
    _waiting.clear();
    _dropNextSpeech();
    _saying = null;
    if (_sounding != null && _sounding!.rank != SoundRank.touch) {
      _turn?.cancel();
      _sounding = null;
    }
    if (_talking) _quietAfter(const Duration(milliseconds: 1500));
    return _guard(_output.stop);
  }

  void startMusic() => _updateMusic();

  /// Two tunes at once would be a noise, so music waits for prizes as well.
  bool get _celebrating =>
      _sounding?.rank == SoundRank.reward ||
      _waiting.any((effect) => effect.rank == SoundRank.reward);

  void _updateMusic() {
    final settings = _settings();
    final mayHear =
        _mayPlay &&
        settings.musicOn &&
        !_talking &&
        !_makingMusic &&
        !_celebrating;
    final volume = mayHear
        ? settings.musicVolume * settings.masterVolume * _musicGain
        : null;
    if (volume == _musicVolume) return;
    _musicVolume = volume;
    _guard(() => _output.music(volume), onError: () => _musicVolume = null);
  }

  void dispose() {
    _turn?.cancel();
    _quiet?.cancel();
    _justPlayed?.cancel();
    _sounding = null;
    _waiting.clear();
    _dropNextSpeech();
    _saying = null;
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
