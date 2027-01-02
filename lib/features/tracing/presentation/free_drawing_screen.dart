import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/strings_provider.dart';
import '../../../core/services/audio_service.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/child_widgets.dart';
import '../../../core/widgets/menu_widgets.dart';
import '../../content/data/catalog.dart';
import '../../content/domain/learning_item.dart';
import '../../settings/domain/app_settings.dart';
import 'drawing_board.dart';

class FreeDrawingScreen extends ConsumerStatefulWidget {
  const FreeDrawingScreen({super.key});

  @override
  ConsumerState<FreeDrawingScreen> createState() => _FreeDrawingScreenState();
}

class _FreeDrawingScreenState extends ConsumerState<FreeDrawingScreen> {
  final _drawing = DrawingController();

  /// The first colours a child learns, so their names match the cards.
  static final _crayons = Catalog.sets
      .firstWhere((set) => set.category == LearningCategory.colors)
      .items;

  /// Null is the eraser.
  Color? _color = _colorOf(_crayons.first);

  static Color _colorOf(LearningItem item) =>
      Color((item.visual as ColorVisual).argb);

  @override
  void dispose() {
    _drawing.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final strings = ref.watch(stringsProvider);
    final nepali = strings.language == AppLanguage.nepali;
    final tools = Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final item in _crayons)
          _Crayon(
            key: ValueKey(item.id),
            label: nepali ? item.nepali : item.english,
            color: _colorOf(item),
            selected: _color == _colorOf(item),
            onTap: () {
              ref.read(audioServiceProvider).play(SoundEffect.crayon);
              setState(() => _color = _colorOf(item));
            },
          ),
        RoundButton(
          label: strings.eraser,
          icon: Icons.auto_fix_normal_rounded,
          sound: SoundEffect.eraser,
          filled: _color == null,
          onPressed: () => setState(() => _color = null),
        ),
        RoundButton(
          label: strings.undo,
          icon: Icons.undo_rounded,
          sound: SoundEffect.undo,
          onPressed: _drawing.undo,
        ),
        RoundButton(
          label: strings.clear,
          icon: Icons.delete_outline_rounded,
          sound: SoundEffect.clear,
          onPressed: _drawing.clear,
        ),
      ],
    );
    final board = DrawingBoard(
      controller: _drawing,
      color: _color,
      strokeWidth: _color == null ? 40 : 14,
    );
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(
              title: strings.freeDrawing,
              color: AppColors.category(LearningCategory.birds),
            ),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(12, 0, 12, 12),
                child: LayoutBuilder(
                  builder: (context, box) => box.maxWidth > box.maxHeight * 1.2
                      ? Row(
                          children: [
                            Expanded(child: board),
                            const SizedBox(width: 12),
                            SizedBox(
                              width: 216,
                              child: Center(
                                child: SingleChildScrollView(child: tools),
                              ),
                            ),
                          ],
                        )
                      : Column(
                          children: [
                            Expanded(child: board),
                            const SizedBox(height: 12),
                            tools,
                          ],
                        ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Crayon extends StatelessWidget {
  const _Crayon({
    super.key,
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
    button: true,
    selected: selected,
    label: label,
    child: InkResponse(
      onTap: onTap,
      radius: 32,
      child: SizedBox.square(
        dimension: 64,
        child: Center(
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 150),
            width: selected ? 60 : 46,
            height: selected ? 60 : 46,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: Border.all(
                color: selected ? AppColors.ink : Colors.white,
                width: 4,
              ),
            ),
          ),
        ),
      ),
    ),
  );
}
