import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/strings_provider.dart';
import '../../../core/services/audio_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/child_widgets.dart';
import '../../../core/widgets/menu_widgets.dart';
import '../../content/data/catalog.dart';
import '../../content/domain/learning_item.dart';
import '../../content/domain/learning_level.dart';
import '../../settings/domain/app_settings.dart';
import 'item_visual_view.dart';

/// The name of the whole alphabet, or null for a subject that is not letters.
String? letterChartTitle(LearningCategory category) => switch (category) {
  LearningCategory.englishLetters => 'A – Z',
  LearningCategory.nepaliLetters => 'क – ज्ञ',
  _ => null,
};

String _letterOf(LearningItem item) => (item.visual as LetterVisual).letter;

/// A whole alphabet on one screen, for every class. Touching a letter shows it
/// large and says it. There is nothing to finish, so it gives no star.
class LetterChartScreen extends ConsumerStatefulWidget {
  const LetterChartScreen({super.key, required this.category});

  final LearningCategory category;

  @override
  ConsumerState<LetterChartScreen> createState() => _LetterChartScreenState();
}

class _LetterChartScreenState extends ConsumerState<LetterChartScreen> {
  // Read in initState: dispose is too late to use ref for the first time.
  late final AudioService _audio;
  late final List<(String?, List<LearningItem>)> _sections;
  late LearningItem _item;
  bool _playing = false;
  int _run = 0;

  Color _colorOf(LearningItem item) => AppColors.candy(
    _sections.expand((section) => section.$2).toList().indexOf(item),
  );

  bool get _nepali => widget.category == LearningCategory.nepaliLetters;

  @override
  void initState() {
    super.initState();
    _audio = ref.read(audioServiceProvider);
    final sets = Catalog.setsFor(widget.category, LearningLevel.ukg);
    List<LearningItem> items(Iterable<LearningSet> sets) => [
      for (final set in sets) ...set.items,
    ];
    _sections = _nepali
        ? [
            ('व्यञ्जन', items(sets.where((s) => s.id != 'nepali_vowels'))),
            ('स्वर', items(sets.where((s) => s.id == 'nepali_vowels'))),
          ]
        : [(null, items(sets))];
    _item = _sections.first.$2.first;
    _speak();
  }

  @override
  void dispose() {
    _audio.stop();
    super.dispose();
  }

  Future<void> _speak() => _audio.speak(
    _nepali ? _item.lessonNepali : _item.lessonEnglish,
    _nepali ? AppLanguage.nepali : AppLanguage.english,
    clip: _item.clip,
  );

  void _choose(LearningItem item) {
    setState(() {
      _playing = false;
      _item = item;
    });
    _speak();
  }

  /// Goes through the alphabet by itself, from the letter on show. Touching
  /// anything takes over.
  Future<void> _playAll() async {
    if (_playing) {
      _audio.stop();
      return setState(() => _playing = false);
    }
    final all = [for (final (_, items) in _sections) ...items];
    final from = _item == all.last ? 0 : all.indexOf(_item);
    final run = ++_run;
    setState(() => _playing = true);
    for (final item in all.skip(from)) {
      setState(() => _item = item);
      final tile = GlobalObjectKey(item).currentContext;
      if (tile != null && tile.mounted) {
        Scrollable.ensureVisible(
          tile,
          alignment: 0.5,
          duration: const Duration(milliseconds: 300),
        );
      }
      // A letter stays long enough to look at, even with the voice off.
      await Future.wait([
        _speak(),
        Future<void>.delayed(const Duration(milliseconds: 1800)),
      ]);
      if (!mounted || !_playing || run != _run) return;
    }
    setState(() => _playing = false);
  }

  @override
  Widget build(BuildContext context) {
    final color = AppColors.category(widget.category);
    final strings = ref.watch(stringsProvider);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.2,
              child: Row(
                children: [
                  Expanded(
                    child: ScreenHeader(
                      title: letterChartTitle(widget.category)!,
                      color: color,
                    ),
                  ),
                  RoundButton(
                    label: _playing ? strings.stopPlaying : strings.playAll,
                    icon: _playing
                        ? Icons.stop_rounded
                        : Icons.play_arrow_rounded,
                    color: color,
                    filled: true,
                    sound: _playing ? SoundEffect.tap : SoundEffect.play,
                    onPressed: _playAll,
                  ),
                  const SizedBox(width: 16),
                ],
              ),
            ),
            Expanded(
              child: LayoutBuilder(
                builder: (context, box) => Flex(
                  direction: box.maxWidth > box.maxHeight * 1.2
                      ? Axis.horizontal
                      : Axis.vertical,
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      flex: 2,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                        child: _preview(_colorOf(_item)),
                      ),
                    ),
                    Expanded(flex: 3, child: _letters()),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _preview(Color color) {
    final word = _nepali ? _item.nepali : _item.english;
    final letter = _letterOf(_item);
    return Semantics(
      label: word == letter ? letter : '$letter, $word',
      excludeSemantics: true,
      button: true,
      onTap: _speak,
      child: TapCard(
        key: const ValueKey('chosenLetter'),
        onTap: _speak,
        child: Column(
          children: [
            Expanded(
              child: SizedBox.expand(
                child: ItemVisualView(
                  visual: _item.visual,
                  color: color,
                  language: _nepali ? AppLanguage.nepali : AppLanguage.english,
                ),
              ),
            ),
            const SizedBox(height: 4),
            SizedBox(
              height: 44,
              child: FittedBox(
                child: Row(
                  children: [
                    IconTheme(
                      data: IconThemeData(color: color),
                      child: const SpeakerIcon(size: 32),
                    ),
                    // A letter with no common word is already shown above.
                    if (word != letter) ...[
                      const SizedBox(width: 8),
                      Text(
                        word,
                        style: Theme.of(context).textTheme.headlineMedium
                            ?.copyWith(color: color),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _letters() => CustomScrollView(
    // Every tile is kept ready, so that playing can scroll to it.
    scrollCacheExtent: const ScrollCacheExtent.pixels(4000),
    slivers: [
      for (final (title, items) in _sections) ...[
        if (title != null)
          SliverPadding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            sliver: SliverToBoxAdapter(
              child: Text(title, style: Theme.of(context).textTheme.titleLarge),
            ),
          ),
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
          sliver: SliverGrid.builder(
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 88,
              mainAxisSpacing: 10,
              crossAxisSpacing: 10,
            ),
            itemCount: items.length,
            itemBuilder: (_, i) => _tile(items[i], _colorOf(items[i])),
          ),
        ),
      ],
    ],
  );

  Widget _tile(LearningItem item, Color color) {
    final chosen = item == _item;
    return Semantics(
      key: GlobalObjectKey(item),
      label: _letterOf(item),
      selected: chosen,
      child: TapCard(
        key: ValueKey('letter_${_letterOf(item)}'),
        sound: SoundEffect.select,
        padding: const EdgeInsets.all(6),
        color: chosen ? color : Colors.white,
        onTap: () => _choose(item),
        child: EmojiPicture(
          _letterOf(item),
          color: chosen ? Colors.white : color,
          sticker: !chosen,
        ),
      ),
    );
  }
}
