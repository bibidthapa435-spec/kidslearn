import 'dart:async';

import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_tts/flutter_tts.dart';

import '../../features/settings/domain/app_settings.dart';
import 'voice_style.dart';

/// Each is a file in `assets/sounds/`.
enum SoundEffect {
  tap(Duration.zero),
  correct(Duration(milliseconds: 450)),
  wrong(Duration(milliseconds: 400)),
  star(Duration(milliseconds: 700)),
  badge(Duration(milliseconds: 1400)),
  finish(Duration(milliseconds: 1200)),
  boing(Duration(milliseconds: 600)),
  welcome(Duration(milliseconds: 1900)),
  // The bars of the xylophone, from the lowest.
  note1(Duration.zero),
  note2(Duration.zero),
  note3(Duration.zero),
  note4(Duration.zero),
  note5(Duration.zero),
  note6(Duration.zero),
  note7(Duration.zero),
  note8(Duration.zero);

  static const notes = [note1, note2, note3, note4, note5, note6, note7, note8];

  const SoundEffect(this.length);

  /// How long speech waits, so the two are never heard together.
  final Duration length;
}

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

  /// Completes when the words have been said, or were cut short.
  Future<void> speak(
    String text,
    AppLanguage language, {
    double volume = 1,
    bool slow = false,
  });

  /// Ends speech and effects. Music has its own control.
  Future<void> stop();
  Future<void> play(SoundEffect effect, double volume);

  /// Plays the background music at [volume], or pauses it when null.
  Future<void> music(double? volume);
}

typedef _Voice = ({
  String locale,
  String? name,
  VoiceMatch match,
  VoiceStyle style,
});

class DeviceAudioOutput implements AudioOutput {
  DeviceAudioOutput() {
    _tts
      ..setCompletionHandler(_finishSpeech)
      ..setErrorHandler((message) {
        // A browser reports every stop this way, often once the next word has
        // already begun.
        if (message != 'interrupted' && message != 'canceled') _finishSpeech();
      });
  }

  final _tts = FlutterTts();

  /// One player each, so a tap cannot cut off the chime that follows it.
  final _players = <SoundEffect, AudioPlayer>{};
  AudioPlayer? _musicPlayer;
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

  /// Voices can take a moment to load, so a miss is checked again before it
  /// is believed.
  @override
  Future<VoiceMatch> findVoice(AppLanguage language) async {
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
  }) async {
    final request = ++_latest;
    _finishSpeech();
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
  Future<void> play(SoundEffect effect, double volume) async {
    final player = _players[effect] ??= await _newPlayer(ReleaseMode.stop);
    await player.stop();
    await player.play(AssetSource('sounds/${effect.name}.wav'), volume: volume);
  }

  /// On Android a player normally silences every other one when it starts. Ours
  /// play side by side, and [AudioService] decides who waits.
  Future<AudioPlayer> _newPlayer(ReleaseMode mode) async {
    final player = AudioPlayer();
    await player.setReleaseMode(mode);
    if (!kIsWeb) {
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
    if (volume == null) return _musicPlayer?.pause();
    try {
      final player = _musicPlayer ??= await _newPlayer(ReleaseMode.loop);
      if (wasPlaying) return await player.setVolume(volume);
      await player.setVolume(0);
      await (player.source == null
          ? player.play(AssetSource('sounds/music.wav'))
          : player.resume());
      // Asked to pause while it was still starting.
      if (_musicVolume == null) return await player.pause();
      for (var step = 1; step <= 10 && request == _musicRequest; step++) {
        await player.setVolume(volume * step / 10);
        await Future<void>.delayed(const Duration(milliseconds: 150));
      }
    } catch (_) {
      if (request == _musicRequest) _musicVolume = null;
      rethrow;
    }
  }

  @override
  Future<void> stop() async {
    _latest++;
    _finishSpeech();
    // All asked at once: waiting between them would let a late stop cut off
    // the chime that comes next.
    await Future.wait<void>([
      _tts.stop(),
      for (final player in _players.values) player.stop(),
    ]);
  }
}
