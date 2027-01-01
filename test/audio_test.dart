import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sano_sathi/app/app.dart';
import 'package:sano_sathi/core/services/app_audio.dart';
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

/// Stands in for the phone's speech engine, which answers after a delay.
class _Engine {
  _Engine(this.voices) {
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
        case 'isLanguageAvailable':
          return voices.contains(call.arguments);
        case 'setLanguage':
          _voice = call.arguments as String;
        case 'speak':
          final said = call.arguments;
          spoken.add((said is Map ? said['text'] as String : '$said', _voice));
      }
      return 1;
    });
  }

  final Set<String> voices;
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
      final output = DeviceAudioOutput();
      await Future.wait([
        output.speak('स्याउ', AppLanguage.nepali),
        output.speak('Apple', AppLanguage.english),
      ]);
      expect(engine.spoken, [('Apple', 'en-GB')]);
    });

    test('a stop cancels a word that is still being prepared', () async {
      final engine = _Engine({'en-IN'});
      final output = DeviceAudioOutput();
      await Future.wait([
        output.speak('Apple', AppLanguage.english),
        output.stop(),
      ]);
      expect(engine.spoken, isEmpty);
    });

    test('Nepali falls back to a Hindi voice, then to silence', () async {
      var engine = _Engine({'hi-IN'});
      var output = DeviceAudioOutput();
      expect(await output.canSpeak(AppLanguage.nepali), isTrue);
      await output.speak('स्याउ', AppLanguage.nepali);
      expect(engine.spoken, [('स्याउ', 'hi-IN')]);

      engine = _Engine({'en-IN'});
      output = DeviceAudioOutput();
      expect(await output.canSpeak(AppLanguage.nepali), isFalse);
      await output.speak('स्याउ', AppLanguage.nepali);
      expect(engine.spoken, isEmpty);
    });
  });

  test('voices that load late are not reported as missing', () async {
    final engine = _Engine({});
    final check = DeviceAudioOutput().canSpeak(AppLanguage.english);
    await Future<void>.delayed(const Duration(milliseconds: 300));
    engine.voices.add('en-GB');
    expect(await check, isTrue);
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
