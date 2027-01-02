import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sano_sathi/app/app.dart';
import 'package:sano_sathi/core/services/audio_output.dart';
import 'package:sano_sathi/core/services/sound_library.dart';
import 'package:sano_sathi/features/content/domain/learning_level.dart';
import 'package:sano_sathi/features/home/presentation/home_sections.dart';
import 'package:sano_sathi/features/profile/domain/child_profile.dart';
import 'package:sano_sathi/features/settings/domain/app_settings.dart';

import 'support.dart';

const _child = ChildProfile(
  nickname: '',
  avatar: '🐼',
  level: LearningLevel.nursery,
);

/// Without the app's recordings, so that the phone's own voice is used.
DeviceAudioOutput _output() =>
    DeviceAudioOutput(library: SoundLibrary(() async => []));

/// Stands in for the phone's speech engine, which answers after a delay.
class _Engine {
  _Engine(this.voices, {this.installed}) {
    for (final name in [
      'xyz.luan/audioplayers',
      'xyz.luan/audioplayers.global',
    ]) {
      _messenger.setMockMethodCallHandler(
        MethodChannel(name),
        (_) async => null,
      );
    }
    _messenger.setMockMethodCallHandler(const MethodChannel('flutter_tts'), (
      call,
    ) async {
      await Future<void>.delayed(const Duration(milliseconds: 5));
      switch (call.method) {
        case 'getVoices':
          return installed;
        case 'setPitch':
          pitch = call.arguments as double;
        case 'setVoice':
          chosen = (call.arguments as Map)['name'] as String;
        case 'isLanguageAvailable':
          return voices.contains(call.arguments);
        case 'setLanguage':
          _voice = call.arguments as String;
        case 'speak':
          final said = call.arguments;
          spoken.add((said is Map ? said['text'] as String : '$said', _voice));
          if (finishes) finishWord();
      }
      return 1;
    });
  }

  final Set<String> voices;

  /// What the phone lists in detail, when it can.
  final List<Map<String, String>>? installed;
  String? chosen;
  double pitch = 1;
  bool finishes = true;

  void finishWord() => _messenger.handlePlatformMessage(
    'flutter_tts',
    const StandardMethodCodec().encodeMethodCall(
      const MethodCall('speak.onComplete'),
    ),
    (_) {},
  );
  final spoken = <(String, String)>[];
  String _voice = '';

  static TestDefaultBinaryMessenger get _messenger =>
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('speech on the device', () {
    test('of two quick taps, the last is spoken in its own voice', () async {
      final engine = _Engine({'ne-NP', 'en-GB'});
      final output = _output();
      await Future.wait([
        output.speak('स्याउ', AppLanguage.nepali),
        output.speak('Apple', AppLanguage.english),
      ]);
      expect(engine.spoken, [('Apple', 'en-GB')]);
    });

    test('a stop cancels a word that is still being prepared', () async {
      final engine = _Engine({'en-IN'});
      final output = _output();
      await Future.wait([
        output.speak('Apple', AppLanguage.english),
        output.stop(),
      ]);
      expect(engine.spoken, isEmpty);
    });

    test('Nepali falls back to a Hindi voice, then to silence', () async {
      var engine = _Engine({'hi-IN'});
      var output = _output();
      expect(await output.findVoice(AppLanguage.nepali), VoiceMatch.similar);
      await output.speak('स्याउ', AppLanguage.nepali);
      expect(engine.spoken, [('स्याउ', 'hi-IN')]);

      engine = _Engine({'en-IN'});
      output = _output();
      expect(await output.findVoice(AppLanguage.nepali), VoiceMatch.none);
      await output.speak('स्याउ', AppLanguage.nepali);
      expect(engine.spoken, isEmpty);
    });

    test('the clearest voice that works offline is chosen', () async {
      Map<String, String> voice(
        String name,
        String quality, {
        String online = '0',
        String features = '',
      }) => {
        'name': name,
        'locale': 'ne-NP',
        'quality': quality,
        'network_required': online,
        'features': features,
      };
      final engine = _Engine(
        {'ne-NP'},
        installed: [
          voice('online', 'very high', online: '1'),
          voice('missing', 'very high', features: 'a\tnotInstalled'),
          voice('plain', 'normal'),
          voice('clear', 'high'),
        ],
      );
      final output = _output();
      expect(await output.findVoice(AppLanguage.nepali), VoiceMatch.own);
      await output.speak('स्याउ', AppLanguage.nepali);
      expect(engine.chosen, 'clear');
    });

    test('a child or woman is chosen before a man', () async {
      for (final (names, best) in [
        (
          ['Microsoft David - English', 'Microsoft Mark', 'Microsoft Zira'],
          'Microsoft Zira',
        ),
        (['Microsoft Zira', 'Microsoft Ana Online'], 'Microsoft Ana Online'),
        (
          ['Google UK English Male', 'Google UK English Female'],
          'Google UK English Female',
        ),
        (['en-us-x-iom-local', 'en-us-x-sfg-local'], 'en-us-x-sfg-local'),
        (['Microsoft David'], 'Microsoft David'),
      ]) {
        final engine = _Engine(
          {'en-US'},
          installed: [
            for (final name in names) {'name': name, 'locale': 'en-US'},
          ],
        );
        await _output().speak('Apple', AppLanguage.english);
        expect(engine.chosen, best);
        expect(engine.pitch, greaterThan(1.1));
      }
    });

    test('a man who speaks Nepali is chosen before a Hindi woman', () async {
      final engine = _Engine(
        {},
        installed: [
          {'name': 'Swara', 'locale': 'hi-IN'},
          {'name': 'Sagar', 'locale': 'ne-NP'},
        ],
      );
      await _output().speak('स्याउ', AppLanguage.nepali);
      expect(engine.chosen, 'Sagar');
    });

    test('speaking lasts until the phone has finished the word', () async {
      final engine = _Engine({'en-IN'})..finishes = false;
      var done = false;
      final word = _output()
          .speak('Apple', AppLanguage.english)
          .then((_) => done = true);
      await Future<void>.delayed(const Duration(milliseconds: 200));
      expect((engine.spoken.length, done), (1, false));
      engine.finishWord();
      await word;
      expect(done, isTrue);
    });
  });

  test('voices that load late are not reported as missing', () async {
    final engine = _Engine({});
    final check = _output().findVoice(AppLanguage.english);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    engine.voices.add('en-GB');
    expect(await check, VoiceMatch.own);
  });

  testWidgets('leaving the app stops speech until it returns', (tester) async {
    useScreen(tester, const Size(400, 850));
    final app = Harness(child: _child);
    await tester.pumpWidget(app.wrap(const SanoSathiApp()));
    await tapOn(tester, find.byKey(const ValueKey(HomeSection.numbers)));
    final stops = app.audio.stops;
    final words = app.audio.spoken.length;

    for (final state in [
      AppLifecycleState.inactive,
      AppLifecycleState.hidden,
      AppLifecycleState.paused,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    expect(app.audio.stops, stops + 1);
    await tapOn(tester, find.byTooltip('अर्को'));
    expect(app.audio.spoken, hasLength(words));

    for (final state in [
      AppLifecycleState.hidden,
      AppLifecycleState.inactive,
      AppLifecycleState.resumed,
    ]) {
      tester.binding.handleAppLifecycleStateChanged(state);
    }
    await tapOn(tester, find.byTooltip('अर्को'));
    expect(app.audio.spoken, hasLength(words + 1));
  });

  Future<void> openListening(WidgetTester tester, Harness app) async {
    useScreen(tester, const Size(320, 568));
    await tester.pumpWidget(app.wrap(const SanoSathiApp()));
    await tester.scrollUntilVisible(
      find.byKey(const ValueKey(HomeSection.phonics)),
      150,
    );
    await tapOn(tester, find.byKey(const ValueKey(HomeSection.phonics)));
    await tapOn(tester, find.byKey(const ValueKey('phonics_nepali')));
  }

  testWidgets('a listening game explains muted sound and can turn it on', (
    tester,
  ) async {
    final app = Harness(
      child: _child,
      settings: const AppSettings(
        language: AppLanguage.english,
        soundOn: false,
      ),
    );
    await openListening(tester, app);
    expect(find.text('Sound is off. Tap above.'), findsOneWidget);
    expect(app.audio.spoken, isEmpty);

    await tapOn(tester, find.byKey(const ValueKey('ask')));
    expect(app.settings.value.soundOn, isTrue);
    expect(app.audio.spoken, hasLength(1));
    expect(find.text('Sound is off. Tap above.'), findsNothing);
  });

  testWidgets('a listening game says when the phone has no voice', (
    tester,
  ) async {
    final app = Harness(
      child: _child,
      settings: const AppSettings(language: AppLanguage.english),
      audio: FakeAudio(hasVoice: false),
    );
    await openListening(tester, app);
    expect(find.text('This phone has no Nepali voice'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
