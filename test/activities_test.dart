import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:sano_sathi/features/activities/data/montessori_content.dart';
import 'package:sano_sathi/features/activities/domain/face.dart';
import 'package:sano_sathi/features/activities/domain/montessori_activity.dart';
import 'package:sano_sathi/features/activities/domain/round_builder.dart';
import 'package:sano_sathi/features/activities/domain/rounds.dart';
import 'package:sano_sathi/features/content/domain/learning_level.dart';
import 'package:sano_sathi/features/quiz/domain/quiz.dart';

/// Every set of rounds for [activity] over many seeds.
Iterable<(LearningLevel, List<ActivityRound>)> _all(
  MontessoriActivity activity,
) sync* {
  for (final step in activity.steps) {
    for (var seed = 0; seed < 60; seed++) {
      yield (
        step,
        RoundBuilder(montessoriContent, Random(seed)).build(activity, step),
      );
    }
  }
}

/// What a child can see of a face, to prove that no two choices look alike.
String _look(Face face) => switch (face) {
  PictureFace(:final visual, :final scale) => '${pictureKey(visual)} $scale',
  ShadowFace(:final emoji) => emoji,
  ColorShapeFace(:final shape, :final argb) => '${shape.name} $argb',
  HomeFace(:final kind) => kind.name,
  TextFace(:final text) => text,
  NumeralFace(:final value) => '$value',
  QuantityFace(:final count) => '$count',
  PuzzlePieceFace(:final emoji, :final index) => '$emoji $index',
  SumFace() || CompareFace() || SequenceFace() => throw StateError('$face'),
};

int _value(Face face) => (face as NumeralFace).value;

void main() {
  test('ids are unique and steps fit the classes in the brief', () {
    final ids = [
      for (final a in MontessoriActivity.values)
        for (final step in a.steps) a.idFor(step),
    ];
    expect(ids.toSet(), hasLength(ids.length));

    Set<ActivityGroup> groups(LearningLevel level) => {
      for (final a in MontessoriActivity.values)
        if (a.stepsFor(level).isNotEmpty) a.group,
    };
    expect(
      groups(LearningLevel.nursery),
      isNot(contains(ActivityGroup.patterns)),
    );
    expect(groups(LearningLevel.lkg), ActivityGroup.values.toSet());
    bool offers(MontessoriActivity a, LearningLevel l) =>
        a.stepsFor(l).isNotEmpty;
    expect(offers(MontessoriActivity.mathsAdd, LearningLevel.nursery), isFalse);
    expect(
      offers(MontessoriActivity.mathsSubtract, LearningLevel.lkg),
      isFalse,
    );
    expect(MontessoriActivity.matchSame.stepsFor(LearningLevel.ukg), [
      LearningLevel.nursery,
      LearningLevel.lkg,
      LearningLevel.ukg,
    ]);
  });

  for (final activity in MontessoriActivity.values) {
    if (activity == MontessoriActivity.mathsNumber) continue;
    test('${activity.name} rounds are fair in every step', () {
      for (final (step, rounds) in _all(activity)) {
        expect(rounds, isNotEmpty);
        for (final round in rounds) {
          expect(round.instruction.nepali, isNotEmpty);
          expect(round.instruction.english, isNotEmpty);
          switch (round) {
            case ChoiceRound(:final choices):
              expect(round.answer, inInclusiveRange(0, choices.length - 1));
              expect(
                choices.length,
                activity == MontessoriActivity.mathsCompare
                    ? 3
                    : choicesFor(step),
              );
              expect(choices.map(_look).toSet(), hasLength(choices.length));
            case PlacementRound(:final targets, :final pieces):
              for (var t = 0; t < targets.length; t++) {
                expect(
                  pieces.where((p) => p.target == t),
                  hasLength(round.isPuzzle ? 1 : 3),
                );
              }
              expect(
                pieces.map((p) => _look(p.face)).toSet(),
                hasLength(pieces.length),
              );
          }
        }
      }
    });
  }

  test('counting reaches 10, 50 and 100 and grows', () {
    final highest = <LearningLevel, int>{};
    for (final (step, rounds) in _all(MontessoriActivity.mathsCount)) {
      final counts = [
        for (final round in rounds.cast<ChoiceRound>())
          () {
            final count = (round.prompt as QuantityFace).count;
            expect(_value(round.choices[round.answer]), count);
            return count;
          }(),
      ];
      expect(counts.last, greaterThan(counts.first));
      highest[step] = max(highest[step] ?? 0, counts.reduce(max));
    }
    expect(highest, {
      LearningLevel.nursery: 10,
      LearningLevel.lkg: 50,
      LearningLevel.ukg: 100,
    });
  });

  test('sums are right and stay in range', () {
    for (final activity in [
      MontessoriActivity.mathsAdd,
      MontessoriActivity.mathsSubtract,
    ]) {
      for (final (step, rounds) in _all(activity)) {
        for (final round in rounds.cast<ChoiceRound>()) {
          final sum = round.prompt as SumFace;
          final answer = _value(round.choices[round.answer]);
          expect(sum.left, inInclusiveRange(1, 10));
          expect(sum.right, inInclusiveRange(1, 10));
          expect(
            answer,
            sum.subtract ? sum.left - sum.right : sum.left + sum.right,
          );
          expect(
            answer,
            inInclusiveRange(1, step == LearningLevel.lkg ? 10 : 20),
          );
        }
      }
    }
  });

  test('the sign matches the two amounts, and each sign is used', () {
    for (final (_, rounds) in _all(MontessoriActivity.mathsCompare)) {
      final used = <String>[];
      for (final round in rounds.cast<ChoiceRound>()) {
        final CompareFace(:left, :right) = round.prompt as CompareFace;
        final sign = (round.choices[round.answer] as TextFace).text;
        expect(
          sign,
          left > right
              ? '>'
              : left < right
              ? '<'
              : '=',
        );
        used.add(sign);
      }
      expect(used..sort(), ['<', '<', '=', '=', '>', '>']);
    }
  });

  test('a pattern has one answer that continues it', () {
    for (final activity in MontessoriActivity.values) {
      if (activity.group != ActivityGroup.patterns) continue;
      for (final (_, rounds) in _all(activity)) {
        for (final round in rounds.cast<ChoiceRound>()) {
          final SequenceFace(:cells, :missing) = round.prompt as SequenceFace;
          final looks = [for (final cell in cells) _look(cell)];
          // Any choice that still repeats with some unit of 2 to 4 seen at
          // least twice would be defensible. Only the answer may be.
          final shortest = [2, 3, 4].firstWhere(
            (unit) => [
              for (var i = unit; i < looks.length; i++)
                if (i != missing && i - unit != missing)
                  looks[i] == looks[i - unit],
            ].every((same) => same),
          );
          final fits = [
            for (final (i, choice) in round.choices.indexed)
              if ([
                for (
                  var c = missing % shortest;
                  c < looks.length;
                  c += shortest
                )
                  if (c != missing) looks[c] == _look(choice),
              ].every((same) => same))
                i,
          ];
          expect(fits, [round.answer], reason: '$looks gap $missing');
        }
      }
    }
  });

  test('a piece only stays where it belongs', () {
    final round =
        RoundBuilder(
              montessoriContent,
              Random(1),
            ).build(MontessoriActivity.sortKind, LearningLevel.nursery).first
            as PlacementRound;
    final game = PlacementGame(round);
    expect(game.place(0, 1 - round.pieces[0].target), isFalse);
    expect(game.isPlaced(0), isFalse);
    for (final (i, piece) in round.pieces.indexed) {
      expect(game.isDone, isFalse);
      expect(game.place(i, piece.target), isTrue);
      expect(game.place(i, piece.target), isFalse);
    }
    expect(game.isDone, isTrue);
    expect(game.piecesIn(0), hasLength(3));
  });
}
