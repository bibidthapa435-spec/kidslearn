import 'package:material_ui/material_ui.dart';

/// Shown while storage opens, before the saved language is known.
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  /// Long enough to see the logo and the bar fill.
  static const time = Duration(milliseconds: 2600);

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return Scaffold(
      backgroundColor: Colors.white,
      body: SafeArea(
        child: Align(
          alignment: const Alignment(0, -0.5),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                children: [
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: still ? 1 : 0.7, end: 1),
                    duration: const Duration(milliseconds: 900),
                    curve: Curves.elasticOut,
                    builder: (_, scale, child) =>
                        Transform.scale(scale: scale, child: child),
                    child: Image.asset(
                      'assets/images/logo.png',
                      width: 170,
                      excludeFromSemantics: true,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Sano Sathi',
                    style: TextStyle(
                      fontSize: 36,
                      fontWeight: FontWeight.w800,
                      color: Color(0xFF12326E),
                    ),
                  ),
                  const SizedBox(height: 44),
                  TweenAnimationBuilder<double>(
                    tween: Tween(begin: 0, end: 1),
                    duration: time - const Duration(milliseconds: 200),
                    curve: Curves.easeInOut,
                    builder: (_, filled, _) => _Bar(filled: filled),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// A rounded bar, with a star that rides along its end.
class _Bar extends StatelessWidget {
  const _Bar({required this.filled});

  final double filled;

  static const _width = 220.0;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: _width,
    height: 36,
    child: Stack(
      alignment: Alignment.centerLeft,
      children: [
        Container(
          height: 16,
          decoration: BoxDecoration(
            color: const Color(0xFFE6F0FB),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        Container(
          width: 18 + (_width - 18) * filled,
          height: 16,
          decoration: BoxDecoration(
            color: const Color(0xFF2F8DF5),
            borderRadius: BorderRadius.circular(8),
          ),
        ),
        Positioned(
          left: (_width - 36) * filled,
          child: Transform.rotate(
            angle: filled * 6.283,
            child: const Icon(
              Icons.star_rounded,
              size: 36,
              color: Color(0xFFFFB800),
            ),
          ),
        ),
      ],
    ),
  );
}
