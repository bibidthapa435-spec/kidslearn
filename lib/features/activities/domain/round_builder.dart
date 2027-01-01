import 'dart:math';

import '../../content/domain/learning_item.dart';
import '../../content/domain/learning_level.dart';
import '../../quiz/domain/quiz.dart';
import 'activity_content.dart';
import 'face.dart';
import 'montessori_activity.dart';
import 'rounds.dart';

/// Makes the rounds of one activity. Later rounds are harder where the
/// activity allows it. Every round has exactly one right answer.
class RoundBuilder {
  RoundBuilder(this.content, this.random);

  final ActivityContent content;
  final Random random;

  static const questions = 6;

  /// [MontessoriActivity.mathsNumber] is played with the listening quiz.
  List<ActivityRound> build(MontessoriActivity activity, LearningLevel step) =>
      switch (activity) {
        MontessoriActivity.sortColor => _sortColor(step),
        MontessoriActivity.sortShape => _sortShape(step),
        MontessoriActivity.sortSize => _sortSize(step),
        MontessoriActivity.sortKind => _sortKind(step),
        MontessoriActivity.matchSame => _matchSame(step),
        MontessoriActivity.matchShadow => _matchShadow(step),
        MontessoriActivity.matchHome => _matchHome(step),
        MontessoriActivity.matchEnglish => _matchLetter(
          LearningCategory.englishLetters,
          step,
        ),
        MontessoriActivity.matchNepali => _matchLetter(
          LearningCategory.nepaliLetters,
          step,
        ),
        MontessoriActivity.matchQuantity => _matchQuantity(step),
        MontessoriActivity.patternColor => _patterns(step, [
          for (final name in const ['red', 'blue', 'yellow', 'green', 'purple'])
            PictureFace.item(content.item('colors_$name')),
        ]),
        MontessoriActivity.patternShape => _patterns(step, [
          for (final item in _shapes(5)) _shapeFace(item, _shapeBlue),
        ]),
        MontessoriActivity.patternObject => _patterns(step, [
          for (final item in _some(content.itemsOf(LearningCategory.fruits), 5))
            PictureFace.item(item),
        ]),
        MontessoriActivity.puzzlePicture => _jigsaws(step, [
          for (final id in content.scenes) content.item(id),
        ]),
        MontessoriActivity.puzzleAnimal => _jigsaws(
          step,
          content.itemsOf(LearningCategory.animals),
        ),
        MontessoriActivity.puzzleShape => _shapePuzzles(step),
        MontessoriActivity.mathsCount => _count(step),
        MontessoriActivity.mathsNumber => const [],
        MontessoriActivity.mathsAdd => _add(step),
        MontessoriActivity.mathsCompare => _compare(step),
        MontessoriActivity.mathsSubtract => _subtract(),
      };

  // Shared helpers.

  static const _shapeBlue = 0xFF2468B4;
  static const _bright = [0xFFE53935, 0xFF1E73E8, 0xFF2EA043, 0xFFFF8A00];
  static const _countables = ['🍎', '⭐', '🌸', '🐟', '🎈', '⚽'];

  List<T> _some<T>(Iterable<T> from, int count) =>
      (from.toList()..shuffle(random)).take(count).toList();

  T _one<T>(List<T> from) => from[random.nextInt(from.length)];

  /// Shapes that small children do not mix up, such as square and diamond.
  List<LearningItem> _shapes(int count) => _some([
    for (final name in const [
      'circle',
      'square',
      'triangle',
      'star',
      'heart',
      'hexagon',
    ])
      content.item('shapes_$name'),
  ], count);

  ColorShapeFace _shapeFace(
    LearningItem item,
    int argb, {
    bool outline = false,
  }) => ColorShapeFace(
    Say.item(item),
    (item.visual as ShapeVisual).shape,
    argb,
    outline: outline,
  );

  ChoiceRound _choice(
    Say instruction,
    Face prompt,
    Face answer,
    List<Face> others,
  ) {
    final choices = [answer, ...others]..shuffle(random);
    return ChoiceRound(
      instruction,
      prompt: prompt,
      choices: choices,
      answer: choices.indexOf(answer),
    );
  }

  NumeralFace _numeral(int n) => NumeralFace(content.numberName(n), n);

  /// Near misses, so the amount has to be counted and not guessed.
  List<int> _near(int answer, int count, {required int max}) {
    final steps = [
      1,
      -1,
      2,
      -2,
      3,
      -3,
      if (answer > 10) ...[10, -10],
    ];
    final possible = {
      for (final step in steps)
        if (answer + step >= 1 && answer + step <= max) answer + step,
    }.toList();
    return _some(possible.take(max > 20 ? 8 : 4), count);
  }

  /// Six different numbers from 1 to [max], growing as the rounds go on.
  List<int> _growing(int max) {
    final picked = <int>[];
    for (var i = 0; i < questions; i++) {
      final band = i ~/ 2;
      final low = 1 + max * band ~/ 3;
      final high = max * (band + 1) ~/ 3;
      final free = [
        for (var n = low; n <= high; n++)
          if (!picked.contains(n)) n,
      ];
      picked.add(free.isEmpty ? _one([low, high]) : _one(free));
    }
    return picked;
  }

  // Sorting.

  static const _sort = Say(
    'मिल्ने ठाउँमा राख',
    'Put each one where it belongs',
  );

  PlacementRound _sorting(List<Face> baskets, List<Piece> pieces) =>
      PlacementRound(_sort, targets: baskets, pieces: pieces..shuffle(random));

  int _baskets(LearningLevel step) => step == LearningLevel.nursery ? 2 : 3;

  List<ActivityRound> _sortColor(LearningLevel step) => [
    for (var round = 0; round < 2; round++)
      () {
        final colors = _some(content.coloredObjects.keys, _baskets(step));
        return _sorting(
          [for (final id in colors) PictureFace.item(content.item(id))],
          [
            for (final (i, id) in colors.indexed)
              for (final (name, emoji) in content.coloredObjects[id]!)
                Piece(PictureFace(name, EmojiVisual(emoji)), i),
          ],
        );
      }(),
  ];

  List<ActivityRound> _sortShape(LearningLevel step) => [
    for (var round = 0; round < 2; round++)
      () {
        final shapes = _shapes(_baskets(step));
        return _sorting(
          [
            for (final shape in shapes)
              _shapeFace(shape, _shapeBlue, outline: true),
          ],
          [
            for (final (i, shape) in shapes.indexed)
              // Different colours, so only the shape can decide.
              for (final argb in _some(_bright, 3))
                Piece(_shapeFace(shape, argb), i),
          ],
        );
      }(),
  ];

  List<ActivityRound> _sortSize(LearningLevel step) {
    final sizes = step == LearningLevel.nursery
        ? const [(Say('ठूलो', 'Big'), 1.0), (Say('सानो', 'Small'), 0.45)]
        : const [
            (Say('ठूलो', 'Big'), 1.0),
            (Say('मझौला', 'Medium'), 0.66),
            (Say('सानो', 'Small'), 0.36),
          ];
    final pool = [
      ...content.itemsOf(LearningCategory.animals).take(8),
      ...content.itemsOf(LearningCategory.fruits).take(7),
    ];
    return [
      for (var round = 0; round < 2; round++)
        () {
          final things = _some(pool, 3);
          final sample = things.first;
          return _sorting(
            [
              for (final (name, scale) in sizes)
                PictureFace(name, sample.visual, scale: scale),
            ],
            [
              for (final (i, (size, scale)) in sizes.indexed)
                for (final thing in things)
                  Piece(
                    PictureFace(
                      Say(
                        '${size.nepali} ${thing.nepali}',
                        '${size.english} ${thing.english.toLowerCase()}',
                      ),
                      thing.visual,
                      scale: scale,
                    ),
                    i,
                  ),
            ],
          );
        }(),
    ];
  }

  List<ActivityRound> _sortKind(LearningLevel step) {
    final kinds = [
      (Say('जनावर', 'Animals'), LearningCategory.animals, '🐘'),
      (Say('फलफूल', 'Fruits'), LearningCategory.fruits, '🍎'),
      if (step != LearningLevel.nursery)
        (Say('तरकारी', 'Vegetables'), LearningCategory.vegetables, '🥕'),
    ];
    return [
      for (var round = 0; round < 2; round++)
        _sorting(
          [
            for (final (name, _, emoji) in kinds)
              PictureFace(name, EmojiVisual(emoji)),
          ],
          [
            for (final (i, (_, category, emoji)) in kinds.indexed)
              for (final item in _some(
                content
                    .itemsOf(category)
                    .where((item) => pictureKey(item.visual) != emoji),
                3,
              ))
                Piece(PictureFace.item(item), i),
          ],
        ),
    ];
  }

  // Matching.

  List<ActivityRound> _matchSame(LearningLevel step) {
    const same = Say('उस्तै खोज', 'Find the same one');
    if (step == LearningLevel.ukg) return _sameColoredShape(same);
    final pool = [
      ...content.itemsOf(LearningCategory.animals).take(8),
      ...content.itemsOf(LearningCategory.fruits).take(7),
    ];
    return [
      for (final item in _some(pool, questions))
        _choice(same, PictureFace.item(item), PictureFace.item(item), [
          for (final other in _some(
            pool.where((other) => other != item),
            choicesFor(step) - 1,
          ))
            PictureFace.item(other),
        ]),
    ];
  }

  /// Every wrong choice shares the colour or the shape of the right one.
  List<ActivityRound> _sameColoredShape(Say instruction) {
    const colors = ['red', 'blue', 'yellow', 'green'];
    ColorShapeFace face(LearningItem shape, String color) {
      final item = content.item('colors_$color');
      return ColorShapeFace(
        Say(
          '${item.nepali} ${shape.nepali}',
          '${item.english} ${shape.english.toLowerCase()}',
        ),
        (shape.visual as ShapeVisual).shape,
        (item.visual as ColorVisual).argb,
      );
    }

    return [
      for (var i = 0; i < questions; i++)
        () {
          final [shape, other] = _shapes(2);
          final [color, second, third] = _some(colors, 3);
          return _choice(instruction, face(shape, color), face(shape, color), [
            face(shape, second),
            face(shape, third),
            face(other, color),
          ]);
        }(),
    ];
  }

  List<ActivityRound> _matchShadow(LearningLevel step) => [
    for (final id in _some(content.shadows, questions))
      () {
        ShadowFace shadow(String id) {
          final item = content.item(id);
          return ShadowFace(
            Say('${item.nepali}को छाया', 'Shadow of ${item.english}'),
            (item.visual as EmojiVisual).emoji,
          );
        }

        return _choice(
          const Say('यसको छाया खोज', 'Find its shadow'),
          PictureFace.item(content.item(id)),
          shadow(id),
          [
            for (final other in _some(
              content.shadows.where((other) => other != id),
              choicesFor(step) - 1,
            ))
              shadow(other),
          ],
        );
      }(),
  ];

  List<ActivityRound> _matchHome(LearningLevel step) => [
    for (final pair in _some(content.homes, questions))
      _choice(
        const Say('यो कहाँ बस्छ?', 'Where does it live?'),
        PictureFace(pair.animal, EmojiVisual(pair.emoji)),
        HomeFace(pair.home, pair.kind),
        [
          for (final other in _some(
            content.homes.where((other) => other != pair),
            choicesFor(step) - 1,
          ))
            HomeFace(other.home, other.kind),
        ],
      ),
  ];

  List<ActivityRound> _matchLetter(
    LearningCategory category,
    LearningLevel step,
  ) {
    // "X, Box" does not start with its letter. अं is heard as अ.
    const unfair = {'english_X', 'nepali_अं'};
    final pool = [
      for (final item in content.itemsOf(category))
        if (!unfair.contains(item.id) &&
            (item.visual as LetterVisual).example != null)
          item,
    ];
    Face picture(LearningItem item) =>
        PictureFace(Say.item(item), (item.visual as LetterVisual).example!);
    return [
      for (final item in _some(pool, questions))
        () {
          final letter = (item.visual as LetterVisual).letter;
          return _choice(
            Say(
              '$letter बाट कुन सुरु हुन्छ?',
              'Which one starts with $letter?',
            ),
            TextFace(Say(letter, letter), letter),
            picture(item),
            [
              for (final other in _some(
                pool.where((other) => other != item),
                choicesFor(step) - 1,
              ))
                picture(other),
            ],
          );
        }(),
    ];
  }

  List<ActivityRound> _matchQuantity(LearningLevel step) {
    final max = switch (step) {
      LearningLevel.nursery => 6,
      LearningLevel.lkg => 10,
      LearningLevel.ukg => 20,
    };
    return [
      for (final n in _growing(max))
        () {
          final emoji = _one(_countables);
          QuantityFace quantity(int n) =>
              QuantityFace(content.numberName(n), n, emoji);
          return _choice(
            const Say('यति वटा खोज', 'Find this many'),
            _numeral(n),
            quantity(n),
            [
              for (final other in _near(n, choicesFor(step) - 1, max: max))
                quantity(other),
            ],
          );
        }(),
    ];
  }

  // Patterns.

  static const _units = {
    LearningLevel.lkg: ['AB', 'AB', 'AAB', 'ABB', 'ABC', 'ABC'],
    LearningLevel.ukg: ['ABC', 'AABB', 'ABB', 'ABAC', 'AABC', 'ABCB'],
  };

  /// The unit repeats twice before the gap, or after it in the later rounds
  /// of the last step, so there is always enough to work it out.
  List<ActivityRound> _patterns(LearningLevel step, List<Face> symbols) => [
    for (final (i, unit) in _units[step]!.indexed)
      () {
        final faces = _some(symbols, symbols.length);
        Face at(int cell) =>
            faces[unit.codeUnitAt(cell % unit.length) - 'A'.codeUnitAt(0)];
        final inside = step == LearningLevel.ukg && i >= 3;
        final missing = inside
            ? random.nextInt(unit.length)
            : unit.length * 2 + random.nextInt(unit.length);
        final length = inside ? unit.length * 3 : missing + 1;
        final answer = at(missing);
        return _choice(
          inside
              ? const Say('के छुटेको छ?', 'What is missing?')
              : const Say('अब के आउँछ?', 'What comes next?'),
          SequenceFace(const Say('ढाँचा', 'Pattern'), [
            for (var cell = 0; cell < length; cell++) at(cell),
          ], missing),
          answer,
          faces
              .where((face) => face != answer)
              .take(choicesFor(step) - 1)
              .toList(),
        );
      }(),
  ];

  // Puzzles.

  List<ActivityRound> _jigsaws(LearningLevel step, List<LearningItem> pool) {
    final (rows, columns, hint) = switch (step) {
      LearningLevel.nursery => (1, 2, 0.35),
      LearningLevel.lkg => (2, 2, 0.25),
      LearningLevel.ukg => (3, 3, 0.15),
    };
    return [
      for (final item in _some(pool, step == LearningLevel.ukg ? 2 : 3))
        () {
          PuzzlePieceFace face(int i, double hint) => PuzzlePieceFace(
            Say('${item.nepali} ${i + 1}', '${item.english} ${i + 1}'),
            emoji: (item.visual as EmojiVisual).emoji,
            rows: rows,
            columns: columns,
            index: i,
            hint: hint,
          );
          return PlacementRound(
            const Say('चित्र जोड', 'Put the picture together'),
            boardColumns: columns,
            targets: [for (var i = 0; i < rows * columns; i++) face(i, hint)],
            pieces: [
              for (var i = 0; i < rows * columns; i++) Piece(face(i, 1), i),
            ]..shuffle(random),
          );
        }(),
    ];
  }

  List<ActivityRound> _shapePuzzles(LearningLevel step) => [
    for (var round = 0; round < 3; round++)
      () {
        final shapes = _shapes(switch (step) {
          LearningLevel.nursery => 2 + (round > 0 ? 1 : 0),
          LearningLevel.lkg => 4,
          LearningLevel.ukg => 6,
        });
        return PlacementRound(
          const Say('आकारलाई आफ्नो ठाउँमा राख', 'Put each shape in its place'),
          targets: [
            for (final shape in shapes)
              _shapeFace(shape, _shapeBlue, outline: true),
          ],
          pieces: [
            for (final (i, shape) in shapes.indexed)
              Piece(_shapeFace(shape, _bright[i % _bright.length]), i),
          ]..shuffle(random),
        );
      }(),
  ];

  // Maths.

  List<ActivityRound> _count(LearningLevel step) {
    final max = switch (step) {
      LearningLevel.nursery => 10,
      LearningLevel.lkg => 50,
      LearningLevel.ukg => 100,
    };
    return [
      for (final n in _growing(max))
        _choice(
          const Say('कति वटा छन्?', 'How many?'),
          QuantityFace(
            const Say('गन्ने वस्तु', 'Things to count'),
            n,
            _one(_countables),
          ),
          _numeral(n),
          [
            for (final other in _near(n, choicesFor(step) - 1, max: max))
              _numeral(other),
          ],
        ),
    ];
  }

  List<ActivityRound> _add(LearningLevel step) {
    final max = step == LearningLevel.lkg ? 10 : 20;
    return [
      for (final total in _growing(max).map((n) => n < 2 ? 2 : n))
        () {
          // Each group stays within ten, so it can be counted one by one.
          final least = total > 10 ? total - 10 : 1;
          final most = total > 10 ? 10 : total - 1;
          final left = least + random.nextInt(most - least + 1);
          return _choice(
            const Say('जम्मा कति?', 'How many altogether?'),
            SumFace(
              Say('$left + ${total - left}', '$left + ${total - left}'),
              left,
              total - left,
              _one(_countables),
              subtract: false,
            ),
            _numeral(total),
            [
              for (final other in _near(total, choicesFor(step) - 1, max: max))
                _numeral(other),
            ],
          );
        }(),
    ];
  }

  List<ActivityRound> _subtract() => [
    for (final from in _growing(10).map((n) => n < 2 ? 2 : n))
      () {
        final away = 1 + random.nextInt(from - 1);
        return _choice(
          const Say('कति बाँकी रह्यो?', 'How many are left?'),
          SumFace(
            Say('$from − $away', '$from - $away'),
            from,
            away,
            _one(_countables),
            subtract: true,
          ),
          _numeral(from - away),
          [
            for (final other in _near(
              from - away,
              choicesFor(LearningLevel.ukg) - 1,
              max: 10,
            ))
              _numeral(other),
          ],
        );
      }(),
  ];

  static const signs = [
    TextFace(Say('भन्दा बढी', 'Greater than'), '>'),
    TextFace(Say('बराबर', 'Equal to'), '='),
    TextFace(Say('भन्दा कम', 'Less than'), '<'),
  ];

  List<ActivityRound> _compare(LearningLevel step) {
    final max = step == LearningLevel.lkg ? 5 : 10;
    return [
      // Each sign is the answer twice.
      for (final sign in [0, 1, 2, 0, 1, 2]..shuffle(random))
        () {
          final more = 2 + random.nextInt(max - 1);
          final less = 1 + random.nextInt(more - 1);
          final (left, right) = switch (sign) {
            0 => (more, less),
            1 => (more, more),
            _ => (less, more),
          };
          return ChoiceRound(
            const Say('कुन चिन्ह मिल्छ?', 'Which sign fits?'),
            prompt: CompareFace(
              Say('$left, $right', '$left, $right'),
              left,
              right,
              _one(_countables),
            ),
            choices: signs,
            answer: sign,
          );
        }(),
    ];
  }
}
