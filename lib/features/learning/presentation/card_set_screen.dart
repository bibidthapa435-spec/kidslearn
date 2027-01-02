import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/strings_provider.dart';
import '../../../core/services/audio_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/child_widgets.dart';
import '../../../core/widgets/finished_view.dart';
import '../../content/data/number_names.dart';
import '../../content/domain/learning_item.dart';
import '../../progress/presentation/progress_notifier.dart';
import '../../settings/domain/app_settings.dart';
import '../../settings/presentation/settings_notifier.dart';
import 'item_visual_view.dart';
import 'lesson_scene.dart';
import 'lesson_words.dart';

/// Shows one set of cards, speaking each as it appears. Touching a card makes
/// the girl sing it among stars.
class CardSetScreen extends ConsumerStatefulWidget {
  const CardSetScreen({super.key, required this.set});

  final LearningSet set;

  @override
  ConsumerState<CardSetScreen> createState() => _CardSetScreenState();
}

class _CardSetScreenState extends ConsumerState<CardSetScreen> {
  int _index = 0;
  bool _finished = false;
  bool _singing = false;

  /// Keeps the stars up long enough to enjoy, even with the voice off.
  Timer? _stars;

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
  void didChangeDependencies() {
    super.didChangeDependencies();
    precacheImage(const AssetImage('assets/images/girl_sing.webp'), context);
  }

  @override
  void dispose() {
    _stars?.cancel();
    _audio.stop();
    super.dispose();
  }

  Future<void> _speak(AppLanguage language) => _audio.speak(
    language == AppLanguage.nepali ? _item.lessonNepali : _item.lessonEnglish,
    language,
    clip: _item.clip,
    animal: _item.animal,
  );

  void _sing() {
    _stars?.cancel();
    setState(() => _singing = true);
    final said = _speak(_mainLanguage);
    late final Timer mine;
    mine = _stars = Timer(const Duration(milliseconds: 1800), () async {
      await said;
      // The child may have touched again, or moved on.
      if (mounted && mine == _stars) setState(() => _singing = false);
    });
  }

  void _show(int index) {
    _stars?.cancel();
    _stars = null;
    setState(() {
      _index = index;
      _singing = false;
    });
    _speak(_mainLanguage);
  }

  void _next() {
    if (_index < _items.length - 1) return _show(_index + 1);
    _stars?.cancel();
    _stars = null;
    _singing = false;
    // Saved first, so that the celebration knows about a new badge.
    ref.read(progressProvider.notifier).completeSet(widget.set.id);
    setState(() => _finished = true);
  }

  void _restart() {
    _finished = false;
    _show(0);
  }

  String _nameIn(AppLanguage language) =>
      language == AppLanguage.nepali ? _item.nepali : _item.english;

  @override
  Widget build(BuildContext context) {
    if (_finished) return FinishedView(onAgain: _restart);
    final app = ref.watch(stringsProvider).language;
    final scene = LessonScene(
      words: _singing
          ? singingWords(_item, _mainLanguage)
          : showingWords(_item, app),
      singing: _singing,
    );
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        bottom: false,
        child: MediaQuery.withClampedTextScaling(
          maxScaleFactor: 1.2,
          child: LayoutBuilder(
            builder: (_, box) => box.maxWidth > box.maxHeight * 1.2
                ? Column(
                    children: [
                      _header(),
                      Expanded(
                        child: Row(
                          children: [
                            Expanded(child: _card()),
                            Expanded(child: _withControls(scene)),
                          ],
                        ),
                      ),
                    ],
                  )
                : Column(
                    children: [
                      _header(),
                      _banner(),
                      Expanded(flex: 58, child: _card()),
                      Expanded(flex: 42, child: _withControls(scene)),
                    ],
                  ),
          ),
        ),
      ),
    );
  }

  Widget _header() {
    final strings = ref.watch(stringsProvider);
    final stars = ref.watch(progressProvider.select((p) => p.stars));
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 12, 8),
      child: Row(
        children: [
          RoundButton(
            label: strings.home,
            icon: Icons.home_rounded,
            color: lessonBlue,
            filled: true,
            sound: SoundEffect.back,
            onPressed: () =>
                Navigator.popUntil(context, (route) => route.isFirst),
          ),
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 8),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  strings.appName,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: lessonInk,
                  ),
                ),
              ),
            ),
          ),
          Semantics(
            label: '$stars ${strings.stars}',
            excludeSemantics: true,
            child: _Pill(
              children: [
                const Icon(Icons.star_rounded, color: AppColors.star, size: 30),
                const SizedBox(width: 4),
                Text('$stars'),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _banner() => Container(
    width: double.infinity,
    margin: const EdgeInsets.symmetric(horizontal: 20),
    padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
    decoration: BoxDecoration(
      color: lessonBlue,
      borderRadius: BorderRadius.circular(18),
    ),
    child: FittedBox(
      fit: BoxFit.scaleDown,
      child: Text(
        ref.watch(stringsProvider).learnCategory(widget.set.category),
        style: const TextStyle(
          fontSize: 22,
          fontWeight: FontWeight.w700,
          color: Colors.white,
        ),
      ),
    ),
  );

  /// The letter, its picture and its name.
  Widget _card() {
    final strings = ref.watch(stringsProvider);
    final main = _mainLanguage;
    final color = AppColors.candy(_index);
    final symbol = switch (_item.visual) {
      LetterVisual(:final letter) => letter,
      NumberVisual(:final value) =>
        main == AppLanguage.nepali ? nepaliDigits(value) : '$value',
      _ => null,
    };
    final Widget? picture = switch (_item.visual) {
      LetterVisual(:final example) =>
        example == null
            ? null
            : ItemVisualView(visual: example, color: color, language: main),
      // Above ten, counting single objects stops helping.
      NumberVisual(:final value) => value > 10 ? null : ObjectCounters(value),
      _ => ItemVisualView(visual: _item.visual, color: color, language: main),
    };
    final name = _nameIn(main);
    final other = _nameIn(main.other);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 4),
      child: Stack(
        children: [
          Positioned.fill(
            child: Semantics(
              button: true,
              label: name,
              excludeSemantics: true,
              onTap: _sing,
              child: GestureDetector(
                key: const ValueKey('lessonCard'),
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  _audio.tap();
                  _sing();
                },
                child: Column(
                  children: [
                    if (symbol != null)
                      Expanded(
                        flex: picture == null ? 8 : 4,
                        child: FittedBox(
                          child: Text(
                            symbol,
                            key: const ValueKey('symbol'),
                            textScaler: TextScaler.noScaling,
                            style: TextStyle(
                              locale: const Locale('ne'),
                              fontSize: 120,
                              height: 1.25,
                              fontWeight: FontWeight.w900,
                              color: color,
                            ),
                          ),
                        ),
                      ),
                    if (picture != null || _singing)
                      Expanded(flex: 6, child: _picture(picture, color)),
                    if (name != symbol)
                      Visibility(
                        visible: !_singing,
                        maintainSize: true,
                        maintainState: true,
                        maintainAnimation: true,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            name,
                            style: const TextStyle(
                              fontSize: 32,
                              height: 1.3,
                              fontWeight: FontWeight.w800,
                              color: lessonInk,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            right: 0,
            top: 0,
            child: RoundButton(
              label: strings.listen,
              icon: null,
              color: const Color(0xFF6A35C9),
              filled: true,
              onPressed: _sing,
            ),
          ),
          // The same thing in the other language.
          if (other.isNotEmpty && other != name)
            Positioned(
              left: 0,
              top: 0,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 110),
                child: ActionChip(
                  avatar: const SpeakerIcon(size: 20),
                  label: Text(other, overflow: TextOverflow.ellipsis),
                  materialTapTargetSize: MaterialTapTargetSize.padded,
                  onPressed: () {
                    _audio.tap();
                    _speak(main.other);
                  },
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _picture(Widget? picture, Color color) => AnimatedSwitcher(
    duration: Duration(
      milliseconds: MediaQuery.disableAnimationsOf(context) ? 0 : 250,
    ),
    transitionBuilder: (child, animation) => FadeTransition(
      opacity: animation,
      child: ScaleTransition(
        scale: Tween(begin: 0.85, end: 1.0).animate(animation),
        child: child,
      ),
    ),
    child: _singing
        ? const SingingStars(key: ValueKey('stars'))
        : Center(
            key: ValueKey(_item.id),
            child: AspectRatio(
              aspectRatio: 1,
              child: DecoratedBox(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  color: color.withValues(alpha: 0.12),
                ),
                child: FractionallySizedBox(
                  widthFactor: 0.72,
                  heightFactor: 0.72,
                  child: picture,
                ),
              ),
            ),
          ),
  );

  Widget _withControls(Widget scene) {
    final strings = ref.watch(stringsProvider);
    final bottom = MediaQuery.paddingOf(context).bottom;
    return Stack(
      children: [
        const Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: 110,
          child: ColoredBox(color: Color(0xFF8FD14F)),
        ),
        Positioned.fill(bottom: 72 + bottom, child: scene),
        Positioned(
          left: 12,
          right: 12,
          bottom: 8 + bottom,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              RoundButton(
                label: strings.back,
                icon: Icons.arrow_back_rounded,
                color: lessonBlue,
                filled: true,
                sound: SoundEffect.previous,
                onPressed: _index == 0 ? null : () => _show(_index - 1),
              ),
              Flexible(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: _Pill(
                    children: [Text('${_index + 1} / ${_items.length}')],
                  ),
                ),
              ),
              RoundButton(
                label: strings.next,
                icon: _index == _items.length - 1
                    ? Icons.star_rounded
                    : Icons.arrow_forward_rounded,
                color: lessonBlue,
                filled: true,
                sound: SoundEffect.next,
                onPressed: _next,
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Pill extends StatelessWidget {
  const _Pill({required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) => Container(
    padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
    decoration: BoxDecoration(
      color: const Color(0xFFFFF8DF),
      borderRadius: BorderRadius.circular(30),
    ),
    child: DefaultTextStyle.merge(
      style: const TextStyle(
        fontSize: 22,
        fontWeight: FontWeight.w800,
        color: lessonInk,
      ),
      child: Row(mainAxisSize: MainAxisSize.min, children: children),
    ),
  );
}
