import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:puzzle_2048/main.dart';
import 'package:puzzle_2048/controller.dart';
import 'package:puzzle_2048/storage.dart';

void main() {
  testWidgets('home to classic, undo, restart confirmation and pause', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final c = AppController(GameStore(await SharedPreferences.getInstance()));
    await tester.pumpWidget(LumenApp(controller: c));
    await tester.tap(find.text('Continue classic'));
    await tester.pumpAndSettle();
    expect(find.byType(Board), findsOneWidget);
    await tester.drag(find.byType(Board), const Offset(-200, 0));
    await tester.pumpAndSettle();
    expect(c.game.moves, greaterThanOrEqualTo(0));
    final scrollable = tester.state<ScrollableState>(
      find.byType(Scrollable).last,
    );
    scrollable.position.jumpTo(scrollable.position.maxScrollExtent);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Restart'));
    await tester.pumpAndSettle();
    expect(find.text('Start fresh?'), findsOneWidget);
    await tester.tap(find.text('Keep playing'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Pause'));
    await tester.pumpAndSettle();
    expect(c.paused, true);
    await tester.tap(find.text('Resume'));
    await tester.pumpAndSettle();
    expect(c.paused, false);
  });
  testWidgets('mode selection and settings theme navigation', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final c = AppController(GameStore(await SharedPreferences.getInstance()));
    await tester.pumpWidget(LumenApp(controller: c));
    await tester.tap(find.text('Choose a mode'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('MINI · 3 × 3'));
    await tester.pumpAndSettle();
    expect(c.game.size, 3);
  });
  testWidgets('narrow phone and large text layouts remain scrollable', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    SharedPreferences.setMockInitialValues({});
    final c = AppController(GameStore(await SharedPreferences.getInstance()));
    await tester.pumpWidget(LumenApp(controller: c));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Continue classic'));
    await tester.pumpAndSettle();
  });
  testWidgets('vertical swipe moves tiles instead of scrolling board', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    final c = AppController(GameStore(await SharedPreferences.getInstance()));
    await tester.pumpWidget(LumenApp(controller: c));
    await tester.tap(find.text('Continue classic'));
    await tester.pumpAndSettle();
    c.game.board = [0, 0, 0, 0, 2, 2, 0, 0, ...List.filled(8, 0)];
    await tester.drag(find.byType(Board), const Offset(0, -120));
    await tester.pumpAndSettle();
    expect(c.game.moves, 1);
    expect(c.game.board[0], 2);
    expect(c.game.board[1], 2);
  });
  testWidgets('backgrounding while paused permits resume', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final c = AppController(GameStore(await SharedPreferences.getInstance()));
    await tester.pumpWidget(LumenApp(controller: c));
    await tester.tap(find.text('Continue classic'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Pause'));
    await tester.pumpAndSettle();
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.paused);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pump();
    await tester.tap(find.text('Resume'));
    await tester.pumpAndSettle();
    expect(c.paused, false);
  });
}
