import 'dart:io';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:puzzle_2048/controller.dart';
import 'package:puzzle_2048/storage.dart';
import 'package:puzzle_2048/main.dart';
import 'package:puzzle_2048/auth/auth_service.dart';
import 'package:puzzle_2048/auth/auth_screens.dart';

void main() {
  testWidgets('render unconfigured social login for review', (t) async {
    t.view.physicalSize = const Size(430, 932);
    t.view.devicePixelRatio = 1;
    final font = FontLoader('sans')
      ..addFont(
        Future.value(
          ByteData.sublistView(
            File(
              '/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf',
            ).readAsBytesSync(),
          ),
        ),
      );
    await font.load();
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
    // This file is executed explicitly with flutter test as a screenshot harness.
    // ignore: invalid_use_of_visible_for_testing_member
    SharedPreferences.setMockInitialValues({});
    final auth = SocialGameAuth(
      null,
      configurationError: 'Sign-in setup required in this development build.',
    );
    await t.pumpWidget(
      RepaintBoundary(
        child: LumenApp(
          controller: AppController(
            GameStore(await SharedPreferences.getInstance()),
          ),
          auth: auth,
          entry: SignInScreen(auth: auth),
        ),
      ),
    );
    await t.pumpAndSettle();
    await expectLater(
      find.byType(LumenApp),
      matchesGoldenFile('../../docs/store/phone-login-preview.png'),
    );
  });
}
