import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:puzzle_2048/main.dart';
import 'package:puzzle_2048/controller.dart';
import 'package:puzzle_2048/storage.dart';

void main() {
  IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  testWidgets('offline game survives reconstruction', (tester) async {
    final store = GameStore(await SharedPreferences.getInstance());
    final c = AppController(store);
    await tester.pumpWidget(LumenApp(controller: c));
    await tester.tap(find.text('Continue classic'));
    await tester.pumpAndSettle();
    await tester.drag(find.byType(Board), const Offset(-180, 0));
    await tester.pumpAndSettle();
    await c.persist();
    final restored = AppController(store);
    expect(restored.game.board, c.game.board);
    expect(restored.game.score, c.game.score);
  });
}
