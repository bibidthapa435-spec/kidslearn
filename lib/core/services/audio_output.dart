import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../features/settings/domain/app_settings.dart';
import '../l10n/strings.dart';
import 'clip_name.dart';
import 'sound_effect.dart';
import 'sound_library.dart';
import 'voice_style.dart';

export 'sound_effect.dart';

enum VoiceMatch {
  /// The phone has a voice made for the language.
  own,

  /// Another language's voice reads it, with an accent.
  similar,
  none,
}

/// The device side of audio. Tests replace it with a recording fake.
abstract interface class AudioOutput {
  Future<VoiceMatch> findVoice(AppLanguage language);

  /// Gets the most used sounds ready, so that the first touch is not late.
  Future<void> preload();

  /// Completes when the words have been said, or were cut short. A recording
  /// named [clip] is played instead when the app has one.
  Future<void> speak(
    String text,
    AppLanguage language, {
    double volume = 1,
    bool slow = false,
    String? clip,
  });

  /// The voice of an animal, such as `cow`. Completes like [speak].
  Future<void> animal(String name, double volume);

  /// Ends speech and animals, and leaves the effects alone.
  Future<void> hush();

  /// Ends speech and effects. Touches are left alone: they are over in a
  /// moment, and are often what led here. Music has its own control.
  Future<void> stop();
  Future<void> play(SoundEffect effect, double volume);

  /// Plays the background music at [volume], or pauses it when null.
  Future<void> music(double? volume);
  Future<void> dispose();
}

typedef _Voice = ({
  String locale,
  String? name,
  VoiceMatch match,
  VoiceStyle style,
});

class DeviceAudioOutput implements AudioOutput {
  DeviceAudioOutput({SoundLibrary? library})
    : _library = library ?? SoundLibrary() {
    _tts
      ..setCompletionHandler(_finishSpeech)
      ..setErrorHandler((message) {
        // A browser reports every stop this way, often once the next word has
        // already begun.
        if (message != 'interrupted' && message != 'canceled') _finishSpeech();
      });
  }

  final SoundLibrary _library;
  final _tts = FlutterTts();

  /// The short sounds are kept ready, each in a player of its own. Null is for
  /// a sound the app does not have.
  final _players = <SoundEffect, Future<AudioPlayer?>>{};

  /// Prizes and tunes are never heard together, so they share one player, and
  /// only the one being heard is in memory. So do recorded words and animals.
  Future<AudioPlayer>? _stage;
  Future<AudioPlayer>? _narrator;
  Future<AudioPlayer>? _musicPlayer;
  double? _musicVolume;
  int _musicRequest = 0;

  /// Few phones have a Nepali voice. A Hindi voice can read Devanagari.
  static const _locales = {
    AppLanguage.nepali: ['ne-NP', 'hi-IN'],
    AppLanguage.english: ['en-IN', 'en-GB', 'en-US'],
  };
  static const _qualities = ['very low', 'low', 'normal', 'high', 'very high'];
  final _chosenVoice = <AppLanguage, _Voice>{};
  Completer<void>? _speaking;

  /// Rises with every request. Each step below waits for the phone, so a quick
  /// second tap could otherwise change the voice under the first word.
  int _latest = 0;

  /// The same, for effects that are still loading when they are cut off.
  int _stops = 0;
  SoundEffect? _lastTouch;

  /// Voices can take a moment to load, so a miss is checked again before it
  /// is believed.
  @override
  Future<VoiceMatch> findVoice(AppLanguage language) async {
    final hello = clipName(
      Strings(language).voiceSample,
      nepali: language == AppLanguage.nepali,
    );
    // With the app's own recordings, the phone needs no voice at all.
    if (await _library.find('narration/$hello', optional: true) != null) {
      return VoiceMatch.own;
    }
    for (var tries = 1; ; tries++) {
      final voice = await _voiceFor(language);
      if (voice != null) return voice.match;
      if (tries == 4) return VoiceMatch.none;
      await Future<void>.delayed(const Duration(milliseconds: 700));
    }
  }

  @override
  Future<void> speak(
    String text,
    AppLanguage language, {
    double volume = 1,
    bool slow = false,
    String? clip,
  }) async {
    final request = ++_latest;
    _finishSpeech();
    final nepali = language == AppLanguage.nepali;
    for (final name in [
      if (clip != null) SoundLibrary.narration(nepali ? 'ne' : 'en', clip),
      'narration/${clipName(text, nepali: nepali)}',
    ]) {
      final file = await _library.find(name, optional: true);
      if (request != _latest) return;
      if (file != null) {
        return _playRecording(file, volume, request, slow: slow);
      }
    }
    await _narrator?.then((player) => player.stop());
    if (request != _latest) return;
    final voice = await _voiceFor(language);
    if (voice == null || request != _latest) return;
    final rate = slow ? 0.3 : 0.37;
    for (final step in [
      _tts.stop,
      // A browser drops words that follow a stop too closely.
      if (kIsWeb) () => Future<void>.delayed(const Duration(milliseconds: 80)),
      () => _tts.setLanguage(voice.locale),
      if (voice.name case final name?)
        () => _tts.setVoice({'name': name, 'locale': voice.locale}),
      // Android doubles the rate it is given; browsers use it as it is.
      () => _tts.setSpeechRate(kIsWeb ? rate * 2 : rate),
      () => _tts.setPitch(voice.style.pitch),
      () => _tts.setVolume(volume),
    ]) {
      await step();
      if (request != _latest) return;
    }
    final done = _speaking = Completer<void>();
    await _tts.speak(text);
    // Some phones never report the end, and music must still come back.
    await done.future.timeout(
      Duration(seconds: 3, milliseconds: 200 * text.length),
      onTimeout: () {},
    );
  }

  @override
  Future<void> animal(String name, double volume) async {
    final request = ++_latest;
    _finishSpeech();
    final file = await _library.find(SoundLibrary.animal(name));
    if (file == null || request != _latest) return;
    await _playRecording(file, volume, request);
  }

  Future<void> _playRecording(
    String file,
    double volume,
    int request, {
    bool slow = false,
  }) async {
    await _tts.stop();
    final player = await (_narrator ??= _openNarrator());
    if (request != _latest) return;
    await player.stop();
    await player.setSource(AssetSource(file));
    await player.setVolume(volume);
    if (request != _latest) return;
    final done = _speaking = Completer<void>();
    await player.resume();
    if (player.playbackRate != (slow ? 0.8 : 1)) {
      await player.setPlaybackRate(slow ? 0.8 : 1);
    }
    await done.future.timeout(const Duration(seconds: 12), onTimeout: () {});
  }

  Future<AudioPlayer> _openNarrator() async {
    final player = await _newPlayer(ReleaseMode.stop);
    player.onPlayerComplete.listen((_) => _finishSpeech());
    return player;
  }

  void _finishSpeech() {
    final speaking = _speaking;
    _speaking = null;
    if (speaking != null && !speaking.isCompleted) speaking.complete();
  }

  /// Only successes are remembered: voices can finish loading, or be
  /// installed, after the first try.
  Future<_Voice?> _voiceFor(AppLanguage language) async {
    final known = _chosenVoice[language];
    if (known != null) return known;
    final found = await _bestOffline(language) ?? await _anyVoice(language);
    if (found != null) _chosenVoice[language] = found;
    return found;
  }

  static VoiceMatch _match(AppLanguage language, String locale) =>
      locale.split('-').first == _locales[language]!.first.split('-').first
      ? VoiceMatch.own
      : VoiceMatch.similar;

  /// The youngest-sounding installed voice that needs no internet, and then the
  /// clearest. Nepali still comes before any other language that can read it.
  Future<_Voice?> _bestOffline(AppLanguage language) async {
    final Object? voices;
    try {
      voices = await _tts.getVoices;
    } catch (_) {
      return null;
    }
    if (voices is! List) return null;
    final locales = _locales[language]!;
    final found = <(_Voice, int)>[
      for (final voice in voices.whereType<Map<Object?, Object?>>())
        if (locales.contains(voice['locale']) &&
            voice['network_required'] != '1' &&
            !'${voice['features']}'.contains('notInstalled'))
          (
            (
              locale: '${voice['locale']}',
              name: '${voice['name']}',
              match: _match(language, '${voice['locale']}'),
              style: VoiceStyle.of('${voice['name']}'),
            ),
            _qualities.indexOf('${voice['quality']}'),
          ),
    ];
    if (found.isEmpty) return null;
    // Lower is better at every step.
    List<int> rank((_Voice, int) v) => [
      v.$1.match.index,
      v.$1.style.index,
      locales.indexOf(v.$1.locale),
      -v.$2,
    ];
    return found.reduce((best, next) {
      final (a, b) = (rank(best), rank(next));
      for (var i = 0; i < a.length; i++) {
        if (a[i] != b[i]) return b[i] < a[i] ? next : best;
      }
      return best;
    }).$1;
  }

  Future<_Voice?> _anyVoice(AppLanguage language) async {
    for (final locale in _locales[language]!) {
      if (await _tts.isLanguageAvailable(locale) == true) {
        return (
          locale: locale,
          name: null,
          match: _match(language, locale),
          style: VoiceStyle.unknown,
        );
      }
    }
    return null;
  }

  @override
  Future<void> preload() async {
    for (final effect in SoundEffect.values) {
      // Names every missing sound in the log at once, not one by one.
      final file = await _library.find(effect.file);
      // A browser opens no sound before the first touch.
      if (file == null || kIsWeb || !_isOften(effect)) continue;
      try {
        await _playerFor(effect);
      } catch (error) {
        debugPrint('Could not prepare ${effect.file}: $error');
      }
    }
  }

  static bool _isOften(SoundEffect effect) =>
      effect.folder == 'ui' ||
      effect.folder == 'feedback' ||
      effect == SoundEffect.question ||
      effect == SoundEffect.select;

  Future<AudioPlayer?> _playerFor(SoundEffect effect) =>
      _players[effect] ??= _open(effect);

  Future<AudioPlayer?> _open(SoundEffect effect) async {
    try {
      final file = await _library.find(effect.file);
      if (file == null) return null;
      final player = await _newPlayer(ReleaseMode.stop, quick: true);
      await player.setSource(AssetSource(file));
      return player;
    } catch (_) {
      // Tried again at the next touch.
      _players.remove(effect)?.ignore();
      rethrow;
    }
  }

  @override
  Future<void> play(SoundEffect effect, double volume) async {
    final stops = _stops;
    final isTouch = effect.rank == SoundRank.touch;
    if (isTouch) {
      final last = _lastTouch;
      _lastTouch = effect;
      // A newer touch takes over from one that is still ringing.
      if (last != null && last != effect) {
        _players[last]?.then((player) => player?.stop()).ignore();
      }
    }
    bool isWanted() => isTouch ? _lastTouch == effect : stops == _stops;

    final AudioPlayer? player;
    if (effect.rank == SoundRank.reward) {
      final file = await _library.find(effect.file);
      if (file == null || !isWanted()) return;
      player = await (_stage ??= _newPlayer(ReleaseMode.stop));
      await player.stop();
      if (!isWanted()) return;
      await player.setSource(AssetSource(file));
    } else {
      player = await _playerFor(effect);
      // A quick player has to be stopped before it can be heard again.
      if (isWanted()) await player?.stop();
    }
    if (player == null || !isWanted()) return;
    await player.setVolume(volume);
    if (isWanted()) await player.resume();
  }

  /// On Android a player normally silences every other one when it starts. Ours
  /// play side by side, and [AudioService] decides who waits. [quick] ones are
  /// kept decoded, and start without a delay.
  Future<AudioPlayer> _newPlayer(ReleaseMode mode, {bool quick = false}) async {
    final player = AudioPlayer()
      // It would ask the phone for the position at every frame.
      ..positionUpdater = null;
    await player.setReleaseMode(mode);
    if (!kIsWeb) {
      if (quick) await player.setPlayerMode(PlayerMode.lowLatency);
      await player.setAudioContext(
        AudioContext(
          android: const AudioContextAndroid(
            audioFocus: AndroidAudioFocus.none,
          ),
        ),
      );
    }
    return player;
  }

  @override
  Future<void> music(double? volume) async {
    final request = ++_musicRequest;
    final wasPlaying = _musicVolume != null;
    _musicVolume = volume;
    if (volume == null) return (await _musicPlayer)?.pause();
    try {
      final file = await _library.find('music/background');
      if (file == null) return;
      // Kept as a future, so that two quick requests never open two players.
      final player = await (_musicPlayer ??= _newPlayer(ReleaseMode.loop));
      if (wasPlaying) return await player.setVolume(volume);
      await player.setVolume(0);
      await (player.source == null
          ? player.play(AssetSource(file))
          : player.resume());
      // Asked to pause while it was still starting.
      if (_musicVolume == null) return await player.pause();
      for (var step = 1; step <= 10 && request == _musicRequest; step++) {
        await player.setVolume(volume * step / 10);
        await Future<void>.delayed(const Duration(milliseconds: 150));
      }
      // Turned up or down while it was fading in.
      if (_musicVolume case final now? when request != _musicRequest) {
        await player.setVolume(now);
      }
    } catch (_) {
      if (request == _musicRequest) _musicVolume = null;
      rethrow;
    }
  }

  @override
  Future<void> hush() async {
    _latest++;
    _finishSpeech();
    await Future.wait<void>([
      _tts.stop(),
      ?_narrator?.then((player) => player.stop()),
    ]);
  }

  @override
  Future<void> stop() async {
    _stops++;
    // All asked at once: waiting between them would let a late stop cut off
    // the chime that comes next.
    await Future.wait<void>([
      hush(),
      ?_stage?.then((player) => player.stop()),
      for (final MapEntry(key: effect, value: player) in _players.entries)
        if (effect.rank != SoundRank.touch) player.then((p) => p?.stop()),
    ]);
  }

  @override
  Future<void> dispose() async {
    _latest++;
    _stops++;
    _musicRequest++;
    _lastTouch = null;
    _finishSpeech();
    final players = [..._players.values, ?_stage, ?_narrator, ?_musicPlayer];
    _players.clear();
    _stage = _narrator = _musicPlayer = null;
    await Future.wait<void>([
      _tts.stop(),
      for (final player in players) player.then((p) => p?.dispose()),
    ]);
  }
}
