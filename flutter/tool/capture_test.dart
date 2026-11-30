// Run explicitly: flutter test --update-goldens tool/capture_test.dart
// Uses a host font for review screenshots; these are widget renders, not devices.
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:puzzle_2048/controller.dart';
import 'package:puzzle_2048/storage.dart';
import 'package:puzzle_2048/main.dart';

void main() {
  testWidgets('capture phone home and gameplay previews', (tester) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    final loader = FontLoader('sans')
      ..addFont(
        Future.value(
          ByteData.sublistView(
            File(
              '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',
            ).readAsBytesSync(),
          ),
        ),
      );
    await loader.load();
    final icons = FontLoader('MaterialIcons')
      ..addFont(
        Future.value(
          ByteData.sublistView(
            File(
              '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
            ).readAsBytesSync(),
          ),
        ),
      );
    await icons.load();
    SharedPreferences.setMockInitialValues({});
    final c = AppController(GameStore(await SharedPreferences.getInstance()));
    await tester.pumpWidget(RepaintBoundary(child: LumenApp(controller: c)));
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(LumenApp),
      matchesGoldenFile('../../docs/store/phone-home-preview.png'),
    );
    c.game.board = [2, 4, 8, 16, 4, 8, 16, 32, 8, 16, 32, 64, 0, 32, 0, 128];
    await tester.tap(find.text('Continue classic'));
    await tester.pumpAndSettle();
    c.game.board = [2, 4, 8, 16, 4, 8, 16, 32, 8, 16, 32, 64, 0, 32, 0, 128];
    c.game.score = 1580;
    c.game.best = 2460;
    c.notifyListeners();
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(LumenApp),
      matchesGoldenFile('../../docs/store/phone-game-preview.png'),
    );
    tester.view.physicalSize = const Size(1024, 1366);
    c.setOption('theme', 'light');
    await tester.pumpAndSettle();
    await expectLater(
      find.byType(LumenApp),
      matchesGoldenFile('../../docs/store/tablet-light-preview.png'),
    );
  });
}
