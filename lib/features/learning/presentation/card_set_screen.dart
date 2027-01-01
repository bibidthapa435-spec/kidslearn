import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/strings_provider.dart';
import '../../../core/services/audio_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/child_widgets.dart';
import '../../../core/widgets/finished_view.dart';
import '../../content/domain/learning_item.dart';
import '../../progress/presentation/progress_notifier.dart';
import '../../settings/domain/app_settings.dart';
import '../../settings/presentation/settings_notifier.dart';
import 'item_visual_view.dart';

/// Shows one set of cards, speaking each as it appears.
class CardSetScreen extends ConsumerStatefulWidget {
  const CardSetScreen({super.key, required this.set});

  final LearningSet set;

  @override
  ConsumerState<CardSetScreen> createState() => _CardSetScreenState();
}

class _CardSetScreenState extends ConsumerState<CardSetScreen> {
  int _index = 0;
  bool _finished = false;

  late final AudioService _audio = ref.read(audioServiceProvider);

  List<LearningItem> get _items => widget.set.items;
  LearningItem get _item => _items[_index];

  /// Letters are spoken in their own language whatever the app language is.
  AppLanguage get _mainLanguage => switch (widget.set.category) {
    LearningCategory.englishLetters => AppLanguage.english,
    LearningCategory.nepaliLetters => AppLanguage.nepali,
    _ => ref.read(settingsProvider).language,
  };

  @override
  void initState() {
    super.initState();
    _speak(_mainLanguage);
  }

  @override
  void dispose() {
    _audio.stop();
    super.dispose();
  }

  void _speak(AppLanguage language) => _audio.speak(
    language == AppLanguage.nepali ? _item.spokenNepali : _item.spokenEnglish,
    language,
  );

  void _show(int index) {
    setState(() => _index = index);
    _speak(_mainLanguage);
  }

  void _next() {
    if (_index < _items.length - 1) return _show(_index + 1);
    // Saved first, so that the celebration knows about a new badge.
    ref.read(progressProvider.notifier).completeSet(widget.set.id);
    setState(() => _finished = true);
  }

  void _restart() {
    _finished = false;
    _show(0);
  }

  @override
  Widget build(BuildContext context) {
    if (_finished) return FinishedView(onAgain: _restart);
    final strings = ref.watch(stringsProvider);
    final color = AppColors.category(widget.set.category);
    // Each letter or number has a colour of its own. Shapes keep one, so that
    // only the shape changes.
    final pictureColor = switch (_item.visual) {
      LetterVisual() || NumberVisual() => AppColors.candy(_index),
      _ => color,
    };
    final main = _mainLanguage;
    final instant = MediaQuery.disableAnimationsOf(context);

    final picture = TapCard(
      onTap: () => _speak(main),
      padding: const EdgeInsets.all(24),
      child: AnimatedSwitcher(
        duration: Duration(milliseconds: instant ? 0 : 250),
        transitionBuilder: (child, animation) => FadeTransition(
          opacity: animation,
          child: ScaleTransition(
            scale: Tween(begin: 0.85, end: 1.0).animate(animation),
            child: child,
          ),
        ),
        child: SizedBox.expand(
          key: ValueKey(_item.id),
          child: ItemVisualView(
            visual: _item.visual,
            color: pictureColor,
            language: main,
          ),
        ),
      ),
    );

    final controls = Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final language in [main, main.other])
          if (_nameIn(language).isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: _NameButton(
                name: _nameIn(language),
                color: color,
                isMain: language == main,
                onTap: () => _speak(language),
              ),
            ),
        const SizedBox(height: 6),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            RoundButton(
              label: strings.back,
              icon: Icons.chevron_left_rounded,
              color: color,
              onPressed: _index == 0 ? null : () => _show(_index - 1),
            ),
            RoundButton(
              label: strings.next,
              icon: _index == _items.length - 1
                  ? Icons.star_rounded
                  : Icons.chevron_right_rounded,
              color: color,
              filled: true,
              onPressed: _next,
            ),
          ],
        ),
      ],
    );

    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(12),
          child: Column(
            children: [
              Row(
                children: [
                  RoundButton(
                    label: MaterialLocalizations.of(context).closeButtonLabel,
                    icon: Icons.close_rounded,
                    onPressed: () => Navigator.pop(context),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: LinearProgressIndicator(
                      value: (_index + 1) / _items.length,
                      minHeight: 16,
                      color: color,
                      backgroundColor: Colors.white,
                      borderRadius: BorderRadius.circular(8),
                      semanticsLabel: '${_index + 1} / ${_items.length}',
                    ),
                  ),
                  const SizedBox(width: 12),
                ],
              ),
              const SizedBox(height: 12),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, box) => box.maxWidth > box.maxHeight * 1.2
                      ? Row(
                          children: [
                            Expanded(child: SizedBox.expand(child: picture)),
                            const SizedBox(width: 20),
                            Expanded(
                              child: Center(
                                child: SingleChildScrollView(child: controls),
                              ),
                            ),
                          ],
                        )
                      : Column(
                          children: [
                            Expanded(child: SizedBox.expand(child: picture)),
                            const SizedBox(height: 16),
                            controls,
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _nameIn(AppLanguage language) =>
      language == AppLanguage.nepali ? _item.nepali : _item.english;
}

class _NameButton extends StatelessWidget {
  const _NameButton({
    required this.name,
    required this.color,
    required this.isMain,
    required this.onTap,
  });

  final String name;
  final Color color;
  final bool isMain;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => FilledButton.icon(
    style: FilledButton.styleFrom(
      backgroundColor: isMain ? color : Colors.white,
      foregroundColor: isMain ? Colors.white : color,
      minimumSize: const Size(220, 64),
      iconSize: 30,
      textStyle: TextStyle(
        fontSize: isMain ? 30 : 22,
        fontWeight: FontWeight.w700,
      ),
    ),
    onPressed: onTap,
    icon: const SpeakerIcon(),
    label: Text(name, textAlign: TextAlign.center),
  );
}
