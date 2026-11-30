import 'package:flutter_test/flutter_test.dart';
import 'package:puzzle_2048/game.dart';
class NoSpawnGame extends Game { @override void spawn() {} }
void main(){
 test('each tile merges once',(){final g=NoSpawnGame();g.board=[2,2,2,2,...List.filled(12,0)];expect(g.move(Direction.left),true);expect(g.board.take(4),[4,4,0,0]);expect(g.score,8);g.undo();expect(g.board.take(4),[2,2,2,2]);});
 test('no move does not spawn',(){final g=NoSpawnGame();g.board[0]=2;expect(g.move(Direction.left),false);});
 test('full alternating board is over',(){final g=NoSpawnGame();g.board=[2,4,2,4,4,2,4,2,2,4,2,4,4,2,4,2];expect(g.over,true);});
}
