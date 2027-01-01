import 'package:material_ui/material_ui.dart';

import '../../../core/widgets/child_widgets.dart';

/// Shown while storage opens, before the saved language is known.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const EmojiPicture('🐼', size: 160),
          Text('सानो साथी', style: Theme.of(context).textTheme.headlineMedium),
          const SizedBox(height: 4),
          Text('Sano Sathi', style: Theme.of(context).textTheme.titleLarge),
        ],
      ),
    ),
  );
}
