import 'dart:math';

import 'package:material_ui/material_ui.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/child_widgets.dart';
import '../../content/data/number_names.dart';
import '../../learning/presentation/item_visual_view.dart';
import '../../settings/domain/app_settings.dart';
import '../domain/face.dart';
import 'home_painter.dart';

/// Draws any [Face], scaled to the space it is given. Whoever shows it also
/// gives it a label, so the drawing itself is hidden from screen readers.
class FaceView extends StatelessWidget {
  const FaceView(
    this.face, {
    super.key,
    required this.color,
    required this.language,
  });

  final Face face;
  final Color color;
  final AppLanguage language;

  @override
  Widget build(BuildContext context) => ExcludeSemantics(
    child: switch (face) {
      PictureFace(:final visual, :final scale) => Center(
        child: FractionallySizedBox(
          widthFactor: scale,
          heightFactor: scale,
          child: ItemVisualView(
            visual: visual,
            color: color,
            language: language,
          ),
        ),
      ),
      ShadowFace(:final emoji) => ColorFiltered(
        colorFilter: const ColorFilter.mode(AppColors.ink, BlendMode.srcIn),
        child: SizedBox.expand(child: EmojiPicture(emoji)),
      ),
      ColorShapeFace(:final shape, :final argb, :final outline) => CustomPaint(
        painter: ShapePainter(
          shape,
          outline ? const Color(0x22000000) : Color(argb),
          outlined: outline,
        ),
        child: const SizedBox.expand(),
      ),
      HomeFace(:final kind) =>
        kind == HomeKind.web
            ? const SizedBox.expand(child: EmojiPicture('🕸️'))
            : CustomPaint(
                painter: HomePainter(kind),
                child: const SizedBox.expand(),
              ),
      TextFace(:final text) => SizedBox.expand(child: _text(text)),
      NumeralFace(:final value) => SizedBox.expand(
        child: _text(_digits(value)),
      ),
      QuantityFace(:final count, :final emoji) => SizedBox.expand(
        child: _Quantity(count, emoji),
      ),
      SumFace(:final left, :final right, :final emoji, :final subtract) =>
        Column(
          children: [
            Expanded(
              flex: 3,
              child: SizedBox.expand(
                child: subtract
                    ? _Quantity(left, emoji, crossed: right)
                    : Row(
                        children: [
                          Expanded(
                            child: SizedBox.expand(
                              child: _Quantity(left, emoji, beside: right),
                            ),
                          ),
                          SizedBox(width: 48, child: _text('+')),
                          Expanded(
                            child: SizedBox.expand(
                              child: _Quantity(right, emoji, beside: left),
                            ),
                          ),
                        ],
                      ),
              ),
            ),
            _line(
              '${_digits(left)} ${subtract ? '−' : '+'} ${_digits(right)} = ?',
            ),
          ],
        ),
      CompareFace(:final left, :final right, :final emoji) => Row(
        children: [
          Expanded(child: _side(left, right, emoji)),
          SizedBox(width: 56, child: _text('?')),
          Expanded(child: _side(right, left, emoji)),
        ],
      ),
      SequenceFace(:final cells, :final missing) => FittedBox(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var row = 0; row < cells.length; row += 6)
              Row(
                children: [
                  for (var i = row; i < min(row + 6, cells.length); i++)
                    Container(
                      width: 84,
                      height: 84,
                      margin: const EdgeInsets.all(4),
                      decoration: i == missing
                          ? BoxDecoration(
                              border: Border.all(color: color, width: 4),
                              borderRadius: BorderRadius.circular(16),
                            )
                          : null,
                      child: i == missing
                          ? _text('?')
                          : FaceView(
                              cells[i],
                              color: color,
                              language: language,
                            ),
                    ),
                ],
              ),
          ],
        ),
      ),
      final PuzzlePieceFace piece => _PuzzlePiece(piece),
    },
  );

  Widget _side(int count, int beside, String emoji) => Column(
    children: [
      Expanded(
        flex: 3,
        child: SizedBox.expand(child: _Quantity(count, emoji, beside: beside)),
      ),
      _line(_digits(count)),
    ],
  );

  Widget _line(String text) =>
      Flexible(child: SizedBox(height: 48, child: _text(text)));

  String _digits(int n) =>
      language == AppLanguage.nepali ? nepaliDigits(n) : '$n';

  Widget _text(String text) => FittedBox(
    child: Text(
      text,
      textScaler: TextScaler.noScaling,
      style: TextStyle(
        fontSize: 120,
        height: 1.3,
        fontWeight: FontWeight.w800,
        color: color,
      ),
    ),
  );
}

/// Up to ten objects in rows of five, or beads in bars of ten, so that large
/// amounts are counted in tens and ones.
class _Quantity extends StatelessWidget {
  const _Quantity(this.count, this.emoji, {this.crossed = 0, this.beside = 0});

  final int count;
  final String emoji;

  /// How many at the end are taken away.
  final int crossed;

  /// The amount shown next to this one. Both are then drawn at one size, so
  /// that fewer things never look bigger.
  final int beside;

  @override
  Widget build(BuildContext context) {
    final perRow = count > 10 ? 10 : 5;
    final most = max(count, beside);
    return FittedBox(
      child: _sameFrame(
        most,
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (var row = 0; row < count; row += perRow)
              Row(
                children: [
                  for (var i = row; i < min(row + perRow, count); i++)
                    if (count > 10)
                      Container(
                        width: 26,
                        height: 26,
                        margin: EdgeInsets.fromLTRB(
                          1,
                          3,
                          i % 10 == 4 ? 9 : 1,
                          3,
                        ),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: row ~/ 10 % 2 == 0
                              ? const Color(0xFFE08A00)
                              : const Color(0xFF2468B4),
                        ),
                      )
                    else if (i >= count - crossed)
                      Stack(
                        alignment: Alignment.center,
                        children: [
                          Opacity(
                            opacity: 0.3,
                            child: EmojiPicture(emoji, size: 48),
                          ),
                          const Icon(
                            Icons.close_rounded,
                            size: 44,
                            color: Color(0xFFB3382C),
                          ),
                        ],
                      )
                    else
                      EmojiPicture(emoji, size: 48),
                ],
              ),
          ],
        ),
      ),
    );
  }

  Widget _sameFrame(int most, Widget child) => beside == 0
      ? child
      : SizedBox(
          width: 48.0 * min(most, 5),
          height: 48.0 * (most / 5).ceil(),
          child: Center(
            child: FittedBox(fit: BoxFit.scaleDown, child: child),
          ),
        );
}

/// Cuts one rectangle out of a small scene. The corners differ, so no two
/// pieces look the same.
class _PuzzlePiece extends StatelessWidget {
  const _PuzzlePiece(this.face);

  static const _side = 300.0;
  final PuzzlePieceFace face;

  @override
  Widget build(BuildContext context) {
    double along(int place, int count) =>
        count == 1 ? 0 : -1 + 2 * place / (count - 1);
    return Opacity(
      opacity: face.hint,
      child: FittedBox(
        child: SizedBox(
          width: _side / face.columns,
          height: _side / face.rows,
          child: ClipRect(
            child: OverflowBox(
              maxWidth: _side,
              maxHeight: _side,
              minWidth: _side,
              minHeight: _side,
              alignment: Alignment(
                along(face.index % face.columns, face.columns),
                along(face.index ~/ face.columns, face.rows),
              ),
              child: _Scene(face.emoji),
            ),
          ),
        ),
      ),
    );
  }
}

class _Scene extends StatelessWidget {
  const _Scene(this.emoji);

  final String emoji;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      gradient: LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        stops: [0, 0.62, 0.62, 1],
        colors: [
          Color(0xFF8ED1F5),
          Color(0xFFDDF3FC),
          Color(0xFF9CD26B),
          Color(0xFF6DB33F),
        ],
      ),
    ),
    child: Stack(
      children: [
        const Positioned(left: 8, top: 8, child: EmojiPicture('☀️', size: 68)),
        const Positioned(right: 8, top: 8, child: EmojiPicture('☁️', size: 68)),
        const Positioned(
          left: 10,
          bottom: 8,
          child: EmojiPicture('🌷', size: 64),
        ),
        const Positioned(
          right: 10,
          bottom: 8,
          child: EmojiPicture('🍄', size: 56),
        ),
        Center(child: EmojiPicture(emoji, size: 210)),
      ],
    ),
  );
}
