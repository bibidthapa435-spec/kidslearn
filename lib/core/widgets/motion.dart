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

/// Grows and shrinks a few times to say "touch me". With less motion it is
/// simply a little larger.
class Beckon extends StatelessWidget {
  const Beckon({super.key, required this.active, required this.child});

  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final still = MediaQuery.disableAnimationsOf(context);
    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: active ? 1 : 0),
      duration: Duration(milliseconds: active && !still ? 2400 : 0),
      builder: (_, t, child) => Transform.scale(
        scale: active && still ? 1.06 : 1 + sin(t * pi * 4).abs() * 0.08,
        child: child,
      ),
      child: child,
    );
  }
}

/// Dips each time [count] changes, like something that has been hit.
class Strike extends StatelessWidget {
  const Strike({super.key, required this.count, required this.child});

  final int count;
  final Widget child;

  @override
  Widget build(BuildContext context) => TweenAnimationBuilder<double>(
    key: ValueKey(count),
    tween: Tween(
      begin: count == 0 || MediaQuery.disableAnimationsOf(context) ? 1 : 0.92,
      end: 1,
    ),
    duration: const Duration(milliseconds: 220),
    builder: (_, scale, child) => Transform.scale(scale: scale, child: child),
    child: child,
  );
}
