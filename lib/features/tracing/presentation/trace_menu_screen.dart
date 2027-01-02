import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/strings_provider.dart';
import '../../../core/services/sound_effect.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/child_widgets.dart';
import '../../../core/widgets/menu_widgets.dart';
import '../../content/domain/learning_item.dart';
import '../../progress/presentation/progress_notifier.dart';
import '../../settings/presentation/settings_notifier.dart';
import '../domain/trace_items.dart';
import 'glyph.dart';
import 'trace_screen.dart';

/// Every letter or number this child can trace, with a star on finished ones.
class TraceMenuScreen extends ConsumerWidget {
  const TraceMenuScreen({
    super.key,
    required this.title,
    required this.color,
    required this.items,
  });

  final String title;
  final Color color;
  final List<LearningItem> items;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final progress = ref.watch(progressProvider);
    final language = ref.watch(settingsProvider.select((s) => s.language));
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(title: title, color: color),
            Expanded(
              child: GridView.builder(
                padding: const EdgeInsets.all(16),
                gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                  maxCrossAxisExtent: 120,
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                ),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  final done = progress.isCompleted(traceProgressId(item));
                  final glyph = glyphOf(item, language);
                  return Semantics(
                    label: done ? '$glyph, ${strings.done}' : glyph,
                    child: TapCard(
                      key: ValueKey(item.id),
                      sound: SoundEffect.navigate,
                      onTap: () => openScreen(
                        context,
                        (_) => TraceScreen(
                          items: items,
                          startAt: index,
                          color: color,
                        ),
                      ),
                      child: Stack(
                        children: [
                          Positioned.fill(
                            child: EmojiPicture(
                              glyph,
                              color: AppColors.candy(index),
                              sticker: true,
                            ),
                          ),
                          if (done)
                            const Positioned(
                              right: 0,
                              top: 0,
                              child: Icon(
                                Icons.star_rounded,
                                size: 28,
                                color: AppColors.star,
                              ),
                            ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
