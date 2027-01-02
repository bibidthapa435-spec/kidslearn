import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:sano_sathi/core/services/audio_output.dart';
import 'package:sano_sathi/core/services/clip_name.dart';
import 'package:sano_sathi/core/services/sound_library.dart';
import 'package:sano_sathi/features/content/data/catalog.dart';
import 'package:sano_sathi/features/settings/domain/app_settings.dart';

import '../tool/nepali_letters.dart';
import '../tool/spoken_words.dart';

void main() {
  for (final language in AppLanguage.values) {
    test('everything said in ${language.name} is recorded', () {
      final names = <String>{};
      for (final text in spokenWords(language)) {
        final name = clipName(text, nepali: language == AppLanguage.nepali);
        expect(names.add(name), isTrue, reason: 'two texts share $name');
        expect(
          File('assets/audio/narration/$name.mp3').existsSync(),
          isTrue,
          reason: '$text: run tool/make_voice.py again',
        );
      }
    });
  }

  test('the list for recording the letters is up to date', () {
    expect(
      File('tool/nepali_letters.json').readAsStringSync().trim(),
      nepaliLettersJson(),
      reason: 'dart run tool/nepali_letters.dart',
    );
  });

  test('every animal recording belongs to a card and is credited', () {
    final animals = {
      for (final set in Catalog.sets)
        for (final item in set.items) ?item.animal,
    };
    final credits = File('assets/audio/animals/README.md').readAsStringSync();
    for (final file in Directory('assets/audio/animals').listSync()) {
      final name = file.uri.pathSegments.last;
      if (!name.endsWith('.mp3')) continue;
      expect(animals, contains(name.split('.').first));
      expect(credits, contains('`$name`'));
    }
  });

  test('with recordings, the phone needs no voice', () async {
    TestWidgetsFlutterBinding.ensureInitialized();
    final folder = Directory('assets/audio/narration');
    final output = DeviceAudioOutput(
      library: SoundLibrary(
        () async => [
          for (final file in folder.listSync()) file.path.replaceAll(r'\', '/'),
        ],
      ),
    );
    for (final language in AppLanguage.values) {
      expect(await output.findVoice(language), VoiceMatch.own);
    }
  });
}
