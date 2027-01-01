import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:sano_sathi/features/content/data/catalog.dart';
import 'package:sano_sathi/features/content/domain/learning_item.dart';
import 'package:sano_sathi/features/content/domain/learning_level.dart';
import 'package:sano_sathi/features/games/domain/memory_game.dart';
import 'package:sano_sathi/features/games/presentation/memory_screen.dart';
import 'package:sano_sathi/features/quiz/presentation/quiz_screen.dart';

import 'support.dart';

final _animals = Catalog.setsFor(
  LearningCategory.animals,
  LearningLevel.nursery,
).single.items;

void main() {
  test('pairs match, misses turn back, and the game ends', () {
    final game = MemoryGame(_animals, pairs: 4, random: Random(1));
    expect(game.cards, hasLength(8));
    expect(game.cards.toSet(), hasLength(4));

    final other = game.cards.indexWhere((c) => c != game.cards[0]);
    expect(game.flip(0), Flip.first);
    expect(game.flip(0), Flip.ignored);
    expect(game.flip(other), Flip.mismatch);
    final third = [1, 2, 3].firstWhere((i) => i != other);
    expect(game.flip(third), Flip.ignored);
    game.hideMiss();
    expect(game.isFaceUp(0), isFalse);

    for (final item in game.cards.toSet()) {
      final first = game.cards.indexOf(item);
      expect(game.flip(first), Flip.first);
      expect(game.flip(game.cards.lastIndexOf(item)), Flip.match);
    }
    expect(game.isFinished, isTrue);
  });

  testWidgets('leaving right after the last match keeps the star', (
    tester,
  ) async {
    useScreen(tester, const Size(400, 850));
    final app = Harness();
    await tester.pumpWidget(
      app.wrap(
        MaterialApp(
          home: MemoryScreen(items: _animals, pairs: 1, color: Colors.purple),
        ),
      ),
    );
    await tester.tap(find.byKey(const ValueKey('card_0')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.byKey(const ValueKey('card_1')));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.pumpWidget(const SizedBox());
    expect(app.progress.value.stars, 1);
  });

  testWidgets('finishing a game earns a star, and it can be replayed', (
    tester,
  ) async {
    useScreen(tester, const Size(320, 568));
    final app = Harness();
    await tester.pumpWidget(
      app.wrap(
        ProviderScope(
          overrides: [randomProvider.overrideWithValue(Random(3))],
          child: MaterialApp(
            home: MemoryScreen(items: _animals, pairs: 6, color: Colors.purple),
          ),
        ),
      ),
    );

    // Look at every card once, remembering what was spoken, then match them.
    final seen = <String, List<int>>{};
    Future<void> flip(int i) async {
      await tester.tap(find.byKey(ValueKey('card_$i')));
      await tester.pump(const Duration(milliseconds: 1300));
      await tester.pumpAndSettle();
    }

    for (var i = 0; i < 12; i++) {
      await flip(i);
      seen.putIfAbsent(app.audio.spoken.last.$1, () => []).add(i);
    }
    expect(seen, hasLength(6));
    for (final index in seen.values.expand((pair) => pair)) {
      if (find.byKey(ValueKey('card_$index')).evaluate().isEmpty) break;
      await flip(index);
    }
    expect(find.text('एकदम राम्रो!'), findsOneWidget);
    expect(app.progress.value.completions, {'game_memory': 1});

    await tapOn(tester, find.text('फेरि'));
    expect(find.byKey(const ValueKey('card_11')), findsOneWidget);
    expect(tester.takeException(), isNull);
  });
}
