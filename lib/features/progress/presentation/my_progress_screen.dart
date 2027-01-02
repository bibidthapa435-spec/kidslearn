import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../core/l10n/strings_provider.dart';
import '../../../core/services/clock.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/menu_widgets.dart';
import '../../parent/presentation/parent_strings.dart';
import '../../parent/presentation/parent_widgets.dart';
import '../../settings/presentation/settings_notifier.dart';
import 'progress_notifier.dart';
import 'progress_report_provider.dart';

/// The child's own view of what is done: stars, today, and a bar per subject.
class MyProgressScreen extends ConsumerWidget {
  const MyProgressScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final strings = ref.watch(stringsProvider);
    final words = ref.watch(parentStringsProvider);
    final report = ref.watch(progressReportProvider);
    final goal = ref.watch(settingsProvider.select((s) => s.dailyGoal));
    final streak = ref
        .watch(progressProvider)
        .streakOn(ref.watch(clockProvider)());
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            ScreenHeader(title: strings.myProgress, color: AppColors.navy),
            Expanded(
              child: Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 720),
                  child: ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    children: [
                      Row(
                        children: [
                          for (final (picture, value, label) in [
                            ('⭐', words.number(report.stars), strings.stars),
                            (
                              '🎯',
                              words.outOf((report.today, goal)),
                              strings.today,
                            ),
                            ('🔥', words.number(streak), strings.daysInARow),
                          ])
                            Expanded(
                              child: Padding(
                                padding: const EdgeInsets.all(4),
                                child: _Total(picture, value, label),
                              ),
                            ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      ParentCard(
                        child: Column(
                          children: [
                            for (final MapEntry(key: area, value: share)
                                in report.areas.entries)
                              ProgressRow(
                                picture: areaPicture(area),
                                label: words.area(area),
                                count: words.outOf((share.done, share.total)),
                                fraction: share.fraction,
                                color: areaColor(area),
                              ),
                          ],
                        ),
                      ),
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

class _Total extends StatelessWidget {
  const _Total(this.picture, this.value, this.label);

  final String picture;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) => MergeSemantics(
    child: Container(
      height: 116,
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
      ),
      child: FittedBox(
        fit: BoxFit.scaleDown,
        child: Column(
          children: [
            ExcludeSemantics(
              child: Text(picture, style: const TextStyle(fontSize: 32)),
            ),
            Text(
              value,
              style: const TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: AppColors.navy,
              ),
            ),
            Text(label),
          ],
        ),
      ),
    ),
  );
}
