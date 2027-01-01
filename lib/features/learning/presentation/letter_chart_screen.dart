import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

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

  void _speak() => _audio.speak(
    _nepali ? _item.spokenNepali : _item.spokenEnglish,
    _nepali ? AppLanguage.nepali : AppLanguage.english,
  );

  void _choose(LearningItem item) {
    setState(() => _item = item);
    _speak();
  }

  @override
  Widget build(BuildContext context) {
    final color = AppColors.category(widget.category);
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            MediaQuery.withClampedTextScaling(
              maxScaleFactor: 1.2,
              child: ScreenHeader(
                title: letterChartTitle(widget.category)!,
                color: color,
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
                        child: _preview(color),
                      ),
                    ),
                    Expanded(flex: 3, child: _letters(color)),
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

  Widget _letters(Color color) => CustomScrollView(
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
            itemBuilder: (_, i) => _tile(items[i], color),
          ),
        ),
      ],
    ],
  );

  Widget _tile(LearningItem item, Color color) {
    final chosen = item == _item;
    return Semantics(
      label: _letterOf(item),
      selected: chosen,
      child: TapCard(
        key: ValueKey('letter_${_letterOf(item)}'),
        padding: const EdgeInsets.all(6),
        color: chosen ? color : Colors.white,
        onTap: () => _choose(item),
        child: EmojiPicture(
          _letterOf(item),
          color: chosen ? Colors.white : color,
        ),
      ),
    );
  }
}
