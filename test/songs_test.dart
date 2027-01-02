import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sano_sathi/core/services/audio_output.dart';
import 'package:sano_sathi/features/settings/domain/app_settings.dart';
import 'package:sano_sathi/features/songs/domain/songs.dart';
import 'package:sano_sathi/features/songs/presentation/song_screen.dart';

import 'support.dart';

void main() {
  test('every song stays on the eight bars', () {
    for (final song in songs) {
      for (final syllable in song.lines.expand((line) => line)) {
        expect(syllable.bar, inInclusiveRange(0, 7), reason: song.id);
        expect(syllable.beats, greaterThan(0));
        expect(syllable.text, isNotEmpty);
      }
    }
    expect(songs.map((s) => s.id).toSet(), hasLength(songs.length));
    expect({for (final s in songs) s.language}, {...AppLanguage.values});
    expect(Song.words(songs[1].lines.first), 'Twinkle, twinkle, little star,');
  });

  testWidgets('a song plays its tune, stops, and reads a touched line', (
    tester,
  ) async {
    useScreen(tester, const Size(320, 568), 1.5);
    final app = Harness(
      settings: const AppSettings(language: AppLanguage.english),
    );
    final song = songs.first;
    await tester.pumpWidget(
      app.wrap(
        MaterialApp(
          home: SongScreen(song: song, color: Colors.pink),
        ),
      ),
    );
    await tester.tap(find.text('Sing'));
    for (var i = 0; i < 6; i++) {
      await tester.pump(Song.beat);
    }
    const notes = SoundEffect.notes;
    expect(app.audio.effects.where(notes.contains), [
      for (final s in song.lines.first) notes[s.bar],
    ]);
    await tester.tap(find.text('Stop'));
    final heard = app.audio.effects.length;
    await tester.pump(const Duration(seconds: 5));
    expect(app.audio.effects, hasLength(heard));

    // Left to itself, the song ends and can be sung again.
    await tester.tap(find.text('Sing'));
    for (var i = 0; i < 200; i++) {
      await tester.pump(Song.beat);
    }
    expect(find.text('Sing'), findsOneWidget);

    await tapOn(tester, find.byKey(const ValueKey('line_0')));
    await tester.pump(const Duration(seconds: 1));
    expect(app.audio.spoken.last.$1, 'A B C D E F G');
    expect(tester.takeException(), isNull);
  });
}
