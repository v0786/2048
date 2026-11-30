import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:puzzle_2048/controller.dart';
import 'package:puzzle_2048/game.dart';
import 'package:puzzle_2048/storage.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('fast mode switching retains boards and write keys', () async {
    SharedPreferences.setMockInitialValues({});
    final store = GameStore(await SharedPreferences.getInstance());
    final c = AppController(store);
    c.game.board = [2, 2, ...List.filled(14, 0)];
    c.move(Direction.left);
    final expected = List.of(c.game.board);
    c.select('mini');
    c.move(Direction.right);
    c.select('classic');
    expect(c.game.board, expected);
    await store.flush();
    expect(store.load('classic')!.board, expected);
    expect(store.load('mini')!.size, 3);
  });
  test(
    'completed game is counted once across restore and undo cycles',
    () async {
      SharedPreferences.setMockInitialValues({});
      final store = GameStore(await SharedPreferences.getInstance());
      final c = AppController(store);
      c.finish();
      c.finish();
      await c.persist();
      expect(c.stats['completed'], 1);
      final restored = AppController(store);
      restored.finish();
      expect(restored.stats['completed'], 1);
    },
  );
  test('undo budget persists separately from board snapshots', () async {
    SharedPreferences.setMockInitialValues({});
    final store = GameStore(await SharedPreferences.getInstance());
    final c = AppController(store);
    c.game.board = [2, 2, ...List.filled(14, 0)];
    c.move(Direction.left);
    c.undo();
    await c.persist();
    final restored = AppController(store);
    expect(restored.undos, 2);
    expect(restored.game.score, 0);
    expect(restored.game.best, 4);
  });
}
