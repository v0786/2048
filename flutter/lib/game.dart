// Modified 2026-11-30: variable-size engine with deterministic, restorable RNG.
import 'dart:math';

enum Direction { left, right, up, down }

class TileMotion {
  const TileMotion(this.from, this.to, this.value);
  final int from, to, value;
}

class Game {
  Game({this.size = 4, this.random, int? seed})
    : rng = seed ?? DateTime.now().microsecondsSinceEpoch % 2147483647 {
    if (size < 3 || size > 6) throw ArgumentError.value(size);
    restart();
  }
  final int size;
  final Random? random;
  int rng;
  late List<int> board;
  int score = 0, best = 0, moves = 0;
  List<int>? previous;
  int previousScore = 0, previousRng = 1, previousMoves = 0;
  bool celebrated = false, secondChanceUsed = false, completionCounted = false;
  int? spawned;
  List<TileMotion> motions = [];
  Set<int> merged = {};

  int nextInt(int limit) {
    if (random != null) return random!.nextInt(limit);
    rng = ((rng % 2147483646 + 1) * 48271) % 2147483647;
    return rng % limit;
  }

  void restart() {
    board = List.filled(size * size, 0);
    score = 0;
    moves = 0;
    previous = null;
    celebrated = false;
    completionCounted = false;
    secondChanceUsed = false;
    motions = [];
    merged = {};
    spawn();
    spawn();
  }

  void spawn() {
    final empty = [
      for (var i = 0; i < board.length; i++)
        if (board[i] == 0) i,
    ];
    spawned = null;
    if (empty.isNotEmpty) {
      spawned = empty[nextInt(empty.length)];
      board[spawned!] = nextInt(10) < 9 ? 2 : 4;
    }
  }

  int index(Direction d, int line, int step) => switch (d) {
    Direction.left => line * size + step,
    Direction.right => line * size + size - 1 - step,
    Direction.up => step * size + line,
    Direction.down => (size - 1 - step) * size + line,
  };

  bool move(Direction d) {
    final next = List<int>.filled(board.length, 0);
    final paths = <TileMotion>[];
    final merges = <int>{};
    var gained = 0;
    for (var line = 0; line < size; line++) {
      final sources = [
        for (var s = 0; s < size; s++)
          if (board[index(d, line, s)] != 0) index(d, line, s),
      ];
      var target = 0;
      for (var i = 0; i < sources.length; i++) {
        final source = sources[i];
        final to = index(d, line, target++);
        final value = board[source];
        paths.add(TileMotion(source, to, value));
        if (i + 1 < sources.length && value == board[sources[i + 1]]) {
          paths.add(TileMotion(sources[++i], to, value));
          next[to] = value * 2;
          gained += value * 2;
          merges.add(to);
        } else {
          next[to] = value;
        }
      }
    }
    if (List.generate(
      board.length,
      (i) => next[i] == board[i],
    ).every((v) => v)) {
      return false;
    }
    previous = List.of(board);
    previousScore = score;
    previousMoves = moves;
    previousRng = rng;
    board = next;
    score += gained;
    moves++;
    best = max(best, score);
    motions = paths;
    merged = merges;
    spawn();
    return true;
  }

  bool undo() {
    if (previous == null) return false;
    board = List.of(previous!);
    score = previousScore;
    moves = previousMoves;
    rng = previousRng;
    previous = null;
    motions = [];
    merged = {};
    spawned = null;
    return true;
  }

  bool secondChance() {
    if (!over || secondChanceUsed) return false;
    final smallest = board.reduce(min);
    board[board.indexOf(smallest)] = 0;
    secondChanceUsed = true;
    previous = null;
    motions = [];
    return true;
  }

  bool get won => board.any((v) => v >= 2048);
  bool get over {
    if (board.contains(0)) return false;
    for (var i = 0; i < board.length; i++) {
      if (i % size != size - 1 && board[i] == board[i + 1]) return false;
      if (i < board.length - size && board[i] == board[i + size]) return false;
    }
    return true;
  }

  Map<String, dynamic> toJson() => {
    'size': size,
    'board': board,
    'score': score,
    'best': best,
    'moves': moves,
    'rng': rng,
    'previous': previous,
    'previousScore': previousScore,
    'previousMoves': previousMoves,
    'previousRng': previousRng,
    'celebrated': celebrated,
    'completionCounted': completionCounted,
    'secondChanceUsed': secondChanceUsed,
  };

  static Game fromJson(Map<String, dynamic> data) {
    final size = data['size'];
    if (size is! int || size < 3 || size > 6) {
      throw const FormatException('Invalid size');
    }
    List<int> parseBoard(dynamic value) {
      if (value is! List ||
          value.length != size * size ||
          !value.every(
            (v) =>
                v is int &&
                v >= 0 &&
                (v == 0 || (v >= 2 && (v & (v - 1)) == 0)),
          )) {
        throw const FormatException('Invalid board');
      }
      return value.cast<int>().toList();
    }

    int nonnegative(String key, [int fallback = 0]) {
      final v = data[key] ?? fallback;
      if (v is! int || v < 0) throw FormatException('Invalid $key');
      return v;
    }

    final game = Game(size: size, seed: 1);
    game.board = parseBoard(data['board']);
    game.score = nonnegative('score');
    game.best = max(nonnegative('best'), game.score);
    game.moves = nonnegative('moves');
    game.rng = nonnegative('rng', 1);
    game.previous = data['previous'] == null
        ? null
        : parseBoard(data['previous']);
    game.previousScore = nonnegative('previousScore');
    game.previousMoves = nonnegative('previousMoves');
    game.previousRng = nonnegative('previousRng', 1);
    game.celebrated = data['celebrated'] == true;
    game.completionCounted = data['completionCounted'] == true;
    game.secondChanceUsed = data['secondChanceUsed'] == true;
    return game;
  }
}

String dailyKey(DateTime time) =>
    time.toUtc().toIso8601String().substring(0, 10);
int dailySeed(String day) =>
    day.codeUnits.fold(17, (seed, c) => (seed * 31 + c) % 2147483647);
