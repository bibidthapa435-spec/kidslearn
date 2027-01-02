import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/strings_provider.dart';
import '../../../core/services/audio_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/child_widgets.dart';
import '../../../core/widgets/menu_widgets.dart';
import '../domain/songs.dart';

/// The words of a song, lit one syllable at a time as its tune plays, so that a
/// child and a grown-up can sing along. Touching a line reads it aloud.
class SongScreen extends ConsumerStatefulWidget {
  const SongScreen({super.key, required this.song, required this.color});

  final Song song;
  final Color color;

  @override
  ConsumerState<SongScreen> createState() => _SongScreenState();
}

class _SongScreenState extends ConsumerState<SongScreen> {
  // Read in initState: dispose is too late to use ref for the first time.
  late final AudioService _audio;
  late final List<List<Syllable>> _lines = widget.song.lines;
  late final _keys = [for (final _ in _lines) GlobalKey()];
  Timer? _next;

  /// The line and syllable being sung.
  (int, int)? _at;

  @override
  void initState() {
    super.initState();
    _audio = ref.read(audioServiceProvider);
  }

  @override
  void dispose() {
    _next?.cancel();
    _audio
      ..makingMusic = false
      ..stop();
    super.dispose();
  }

  void _stop() {
    _next?.cancel();
    _audio.makingMusic = false;
    setState(() => _at = null);
  }

  void _sing(int line, int index) {
    if (line == _lines.length) return _stop();
    if (index == _lines[line].length) return _sing(line + 1, 0);
    final syllable = _lines[line][index];
    _audio.note(syllable.bar);
    setState(() => _at = (line, index));
    final place = _keys[line].currentContext;
    if (index == 0 && place != null) {
      Scrollable.ensureVisible(
        place,
        alignment: 0.4,
        duration: const Duration(milliseconds: 300),
      );
    }
    _next = Timer(Song.beat * syllable.beats, () => _sing(line, index + 1));
  }

  void _play() {
    if (_at != null) return _stop();
    // The background music would be a second tune.
    _audio
      ..stop()
      ..makingMusic = true;
    _sing(0, 0);
  }

  void _read(int line) {
    if (_at != null) _stop();
    _audio
      ..tap()
      ..speak(Song.words(_lines[line]), widget.song.language);
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final playing = _at != null;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.2,
              child: ScreenHeader(
                title: widget.song.title,
                color: widget.color,
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 640),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        EmojiPicture(widget.song.picture, size: 96),
                        for (var i = 0; i < _lines.length; i++) _line(i),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: BigButton(
                label: playing ? strings.stopPlaying : strings.sing,
                icon: playing ? Icons.stop_rounded : Icons.play_arrow_rounded,
                color: widget.color,
                sound: playing ? SoundEffect.tap : SoundEffect.play,
                onPressed: _play,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _line(int line) => Padding(
    key: _keys[line],
    padding: const EdgeInsets.only(top: 10),
    child: TapCard(
      key: ValueKey('line_$line'),
      sound: null,
      color: _at?.$1 == line ? const Color(0xFFFFF3C4) : Colors.white,
      onTap: () => _read(line),
      child: Text.rich(
        TextSpan(
          children: [
            for (final (i, s) in _lines[line].indexed) ...[
              TextSpan(
                text: s.text,
                style: _at == (line, i)
                    ? TextStyle(
                        color: Colors.white,
                        backgroundColor: widget.color,
                      )
                    : null,
              ),
              if (s.endsWord) const TextSpan(text: ' '),
            ],
          ],
        ),
        textAlign: TextAlign.center,
        style: const TextStyle(
          fontSize: 28,
          height: 1.5,
          fontWeight: FontWeight.w800,
          color: AppColors.navy,
        ),
      ),
    ),
  );
}
