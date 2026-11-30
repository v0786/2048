import 'dart:math';

enum Direction { left, right, up, down }

class Game {
  Game({Random? random}) : random = random ?? Random() { restart(); }
  final Random random;
  List<int> board = List.filled(16, 0);
  int score = 0, best = 0;
  List<int>? previous;
  int previousScore = 0;
  void restart() {
    board = List.filled(16, 0); score = 0; previous = null;
    spawn(); spawn();
  }
  void spawn() {
    final empty = [for (var i = 0; i < 16; i++) if (board[i] == 0) i];
    if (empty.isNotEmpty) board[empty[random.nextInt(empty.length)]] = random.nextDouble() < .9 ? 2 : 4;
  }
  int index(Direction d, int line, int step) => switch (d) {
    Direction.left => line * 4 + step,
    Direction.right => line * 4 + 3 - step,
    Direction.up => step * 4 + line,
    Direction.down => (3-step)*4 + line,
  };
  bool move(Direction d) {
    final next = List<int>.filled(16, 0); var gained = 0;
    for (var line = 0; line < 4; line++) {
      final values = [for (var s = 0; s < 4; s++) if (board[index(d,line,s)] != 0) board[index(d,line,s)]];
      final merged = <int>[];
      for (var i = 0; i < values.length; i++) {
        if (i+1 < values.length && values[i] == values[i+1]) {
          final v = values[i]*2; merged.add(v); gained += v; i++;
        } else { merged.add(values[i]); }
      }
      for (var s = 0; s < merged.length; s++) { next[index(d,line,s)] = merged[s]; }
    }
    if (List.generate(16,(i)=>next[i]==board[i]).every((v)=>v)) return false;
    previous = List.of(board); previousScore = score;
    board = next; score += gained; best = max(best,score); spawn(); return true;
  }
  void undo() { if (previous != null) { board = previous!; score = previousScore; previous = null; } }
  bool get over {
    if (board.contains(0)) return false;
    for (var i=0;i<16;i++) {
      if (i%4!=3 && board[i]==board[i+1]) return false;
      if (i<12 && board[i]==board[i+4]) return false;
    }
    return true;
  }
}
