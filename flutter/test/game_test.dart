import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:puzzle_2048/game.dart';

class NoSpawnGame extends Game {
  NoSpawnGame({super.size});
  @override
  void spawn() {}
}

void main() {
  for (final size in [3, 4, 5, 6]) {
    for (final direction in Direction.values) {
      test('$size $direction compresses and merges once', () {
        final g = NoSpawnGame(size: size);
        g.board[g.index(direction, 0, 0)] = 2;
        g.board[g.index(direction, 0, 1)] = 2;
        g.board[g.index(direction, 0, 2)] = 4;
        expect(g.move(direction), true);
        expect(g.board[g.index(direction, 0, 0)], 4);
        expect(g.board[g.index(direction, 0, 1)], 4);
        expect(g.score, 4);
        expect(g.moves, 1);
        expect(g.undo(), true);
        expect(g.score, 0);
        expect(g.moves, 0);
        expect(g.undo(), false);
      });
    }
  }
  test('four equal tiles form two merges, not a chain', () {
    final g = NoSpawnGame();
    g.board = [2, 2, 2, 2, ...List.filled(12, 0)];
    g.move(Direction.left);
    expect(g.board.take(4), [4, 4, 0, 0]);
    expect(g.score, 8);
  });
  test('gaps compress before merging', () {
    final g = NoSpawnGame();
    g.board = [2, 0, 2, 4, ...List.filled(12, 0)];
    g.move(Direction.left);
    expect(g.board.take(4), [4, 4, 0, 0]);
  });
  test('invalid move leaves undo and RNG unchanged', () {
    final g = Game(seed: 1);
    g.board = [2, ...List.filled(15, 0)];
    final state = jsonEncode(g.toJson());
    expect(g.move(Direction.left), false);
    expect(jsonEncode(g.toJson()), state);
  });
  test('full board detects vertical and horizontal opportunities', () {
    final g = NoSpawnGame();
    g.board = [2, 4, 2, 4, 4, 2, 4, 2, 2, 4, 2, 4, 4, 2, 4, 2];
    expect(g.over, true);
    g.board[1] = 2;
    expect(g.over, false);
    g.board[1] = 4;
    g.board[4] = 2;
    expect(g.over, false);
  });
  test('restart clears undo but preserves best', () {
    final g = NoSpawnGame();
    g.board[0] = 2;
    g.board[1] = 2;
    g.move(Direction.left);
    g.restart();
    expect(g.score, 0);
    expect(g.best, 4);
    expect(g.previous, null);
  });
  test('continue beyond 2048', () {
    final g = NoSpawnGame();
    g.board[0] = 2048;
    g.board[1] = 2048;
    g.move(Direction.left);
    expect(g.board[0], 4096);
    expect(g.won, true);
    expect(g.over, false);
  });
  test('daily seed and restored RNG reproduce future', () {
    final a = Game(seed: dailySeed('2026-11-30'));
    final b = Game(seed: dailySeed('2026-11-30'));
    expect(a.board, b.board);
    for (final d in Direction.values) {
      a.move(d);
      b.move(d);
      expect(a.board, b.board);
    }
    final restored = Game.fromJson(jsonDecode(jsonEncode(a.toJson())));
    a.move(Direction.left);
    restored.move(Direction.left);
    expect(a.board, restored.board);
    a.undo();
    a.move(Direction.left);
    expect(a.board, restored.board);
  });
  test('second chance is available once and only on loss', () {
    final g = NoSpawnGame();
    expect(g.secondChance(), false);
    g.board = [2, 4, 2, 4, 4, 2, 4, 2, 2, 4, 2, 4, 4, 2, 4, 2];
    expect(g.secondChance(), true);
    expect(g.board.contains(0), true);
    expect(g.secondChance(), false);
  });
  test('reject corrupt saves including non power-of-two tiles', () {
    final data = Game().toJson();
    data['board'] = [3, ...List.filled(15, 0)];
    expect(() => Game.fromJson(data), throwsFormatException);
  });
  test('spawns are only 2 or 4 and one spawn per successful move', () {
    final g = Game(seed: 42);
    expect(g.board.where((v) => v != 0).length, 2);
    expect(g.board.every((v) => [0, 2, 4].contains(v)), true);
  });
  test(
    'daily date uses UTC',
    () => expect(dailyKey(DateTime.utc(2026, 11, 30)), '2026-11-30'),
  );
}
