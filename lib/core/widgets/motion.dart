import 'dart:math';

import 'package:material_ui/material_ui.dart';

import 'scenery.dart';

/// Fades and lifts a tile into place. Later tiles start a little later.
class Entrance extends StatelessWidget {
  const Entrance({super.key, required this.index, required this.child});

  final int index;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    if (MediaQuery.disableAnimationsOf(context)) return child;
    final start = (index.clamp(0, 8)) * 0.08;
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 600),
      curve: Interval(start, 1, curve: Curves.easeOut),
      builder: (_, value, child) => Opacity(
        opacity: value,
        child: Transform.translate(
          offset: Offset(0, 24 * (1 - value)),
          child: child,
        ),
      ),
      child: child,
    );
  }
}

/// A gentle screen change, removed when the phone asks for less motion.
class FadePageTransitions extends PageTransitionsBuilder {
  const FadePageTransitions();

  @override
  Widget buildTransitions<T>(
    PageRoute<T> route,
    BuildContext context,
    Animation<double> animation,
    Animation<double> secondaryAnimation,
    Widget child,
  ) {
    final page = Stack(
      fit: StackFit.expand,
      children: [
        const RepaintBoundary(child: CustomPaint(painter: Scenery())),
        child,
      ],
    );
    return MediaQuery.disableAnimationsOf(context)
        ? page
        : FadeTransition(
            opacity: CurveTween(curve: Curves.easeOut).animate(animation),
            child: page,
          );
  }
}

/// A gentle shake that says "not that one" without any penalty.
class Wiggle extends StatelessWidget {
  const Wiggle({super.key, required this.active, required this.child});

  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    tween: Tween(begin: 0, end: active ? 1 : 0),
    duration: Duration(
      milliseconds: active && !MediaQuery.disableAnimationsOf(context)
          ? 400
          : 0,
    ),
    builder: (_, t, child) => Transform.translate(
      offset: Offset(sin(t * pi * 4) * 8 * (1 - t), 0),
      child: child,
    ),
    child: child,
  );
}
