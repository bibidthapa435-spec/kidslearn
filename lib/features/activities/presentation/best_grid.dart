import 'dart:math';

import 'package:material_ui/material_ui.dart';

/// Lays out [count] things as large as they can be, without scrolling.
class BestGrid extends StatelessWidget {
  const BestGrid({super.key, required this.count, required this.builder});

  final int count;

  /// [size] is the space for one thing.
  final Widget Function(int index, Size size) builder;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) {
      Size cell(int columns) => Size(
        box.maxWidth / columns,
        box.maxHeight / (count / columns).ceil(),
      );
      final columns =
          [for (var columns = 1; columns <= count; columns++) columns].reduce(
            (a, b) => cell(b).shortestSide > cell(a).shortestSide + 1 ? b : a,
          );
      final size = cell(columns);
      return Column(
        children: [
          for (var row = 0; row < count; row += columns)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (var i = row; i < min(row + columns, count); i++)
                  SizedBox.fromSize(size: size, child: builder(i, size)),
              ],
            ),
        ],
      );
    },
  );
}

/// The question beside the answers when wide, above them when tall.
class TwoParts extends StatelessWidget {
  const TwoParts({super.key, required this.first, required this.second});

  final Widget first;
  final Widget second;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, box) => Flex(
      direction: box.maxWidth > box.maxHeight * 1.2
          ? Axis.horizontal
          : Axis.vertical,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Expanded(child: first),
        const SizedBox.square(dimension: 8),
        Expanded(child: second),
      ],
    ),
  );
}
