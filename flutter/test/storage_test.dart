import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:puzzle_2048/storage.dart';
import 'package:puzzle_2048/game.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('save/restore mode isolation and ordered writes', () async {
    SharedPreferences.setMockInitialValues({});
    final store = GameStore(await SharedPreferences.getInstance());
    final game = Game(seed: 2);
    game.move(Direction.left);
    await store.save('classic', game);
    expect(store.load('classic')!.board, game.board);
    expect(store.load('mini'), null);
    expect(store.load('classic')!.previous, game.previous);
  });
  test('corrupt JSON gracefully falls back', () async {
    SharedPreferences.setMockInitialValues({'game.classic': '{broken'});
    final store = GameStore(await SharedPreferences.getInstance());
    expect(store.load('classic'), null);
  });
}
