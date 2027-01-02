import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../services/audio_service.dart';

enum FriendMove {
  /// Breathes and sways a little.
  sway,

  /// Two happy hops.
  hop,

  /// Shakes the head kindly.
  shake,

  /// Bobs along with the words.
  talk,
}

/// A cartoon friend who is never quite still: it sways now and then, makes
/// [move] each time [count] changes, and hops when it is touched.
class Friend extends ConsumerStatefulWidget {
  const Friend({
    super.key,
    required this.picture,
    this.happyPicture,
    this.move = FriendMove.talk,
    this.count = 0,
    this.late = false,
    this.alignment = Alignment.bottomCenter,
    this.touchable = true,
  });

  final String picture;

  /// Shown while it hops.
  final String? happyPicture;
  final FriendMove move;
  final int count;

  /// Sways later than the others, so that friends do not move as one.
  final bool late;
  final Alignment alignment;
  final bool touchable;

  @override
  ConsumerState<Friend> createState() => _FriendState();
}

class _FriendState extends ConsumerState<Friend>
    with SingleTickerProviderStateMixin {
  late final _motion = AnimationController(vsync: this);
  FriendMove _move = FriendMove.sway;
  Timer? _first;
  Timer? _again;

  static const _every = Duration(seconds: 4);

  @override
  void initState() {
    super.initState();
    _first = Timer(Duration(milliseconds: widget.late ? 2300 : 300), () {
      _sway();
      _again = Timer.periodic(_every, (_) => _sway());
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (widget.happyPicture case final picture?) {
      precacheImage(AssetImage(picture), context);
    }
  }

  @override
  void didUpdateWidget(Friend old) {
    super.didUpdateWidget(old);
    if (old.count != widget.count) _start(widget.move);
  }

  @override
  void dispose() {
    _first?.cancel();
    _again?.cancel();
    _motion.dispose();
    super.dispose();
  }

  void _sway() {
    if (!_motion.isAnimating) _start(FriendMove.sway);
  }

  void _start(FriendMove move) {
    if (MediaQuery.disableAnimationsOf(context)) return;
    setState(() => _move = move);
    _motion
      ..duration = Duration(
        milliseconds: switch (move) {
          FriendMove.sway => 1500,
          FriendMove.hop => 1000,
          FriendMove.shake => 600,
          FriendMove.talk => 900,
        },
      )
      ..forward(from: 0);
  }

  /// How far it leans, how high it is, and how tall, at [t] from 0 to 1.
  (double, double, double) _pose(double t) {
    // Every move ends as it began, so none of them stops with a jerk.
    final fade = sin(pi * t);
    return switch (_move) {
      FriendMove.sway => (0.05 * sin(2 * pi * t), 0, 1 + 0.025 * fade),
      FriendMove.hop => (
        0.06 * sin(4 * pi * t) * fade,
        -0.09 * sin(2 * pi * t).abs(),
        1 + 0.07 * sin(4 * pi * t - pi / 2) * fade,
      ),
      FriendMove.shake => (0.08 * sin(6 * pi * t) * fade, 0, 1),
      FriendMove.talk => (
        0.03 * sin(2 * pi * t),
        0,
        1 + 0.035 * sin(3 * pi * t).abs(),
      ),
    };
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    excludeFromSemantics: true,
    onTap: widget.touchable
        ? () {
            ref.read(audioServiceProvider).boing();
            _start(FriendMove.hop);
          }
        : null,
    child: AnimatedBuilder(
      animation: _motion,
      builder: (_, _) {
        final moving = _motion.isAnimating;
        final (lean, height, stretch) = moving
            ? _pose(_motion.value)
            : (0.0, 0.0, 1.0);
        return FractionalTranslation(
          translation: Offset(0, height),
          child: Transform(
            alignment: Alignment.bottomCenter,
            transform: Matrix4.rotationZ(lean)
              ..scaleByDouble(2 - stretch, stretch, 1, 1),
            child: Image.asset(
              moving && _move == FriendMove.hop
                  ? widget.happyPicture ?? widget.picture
                  : widget.picture,
              alignment: widget.alignment,
              gaplessPlayback: true,
              excludeFromSemantics: true,
            ),
          ),
        );
      },
    ),
  );
}
