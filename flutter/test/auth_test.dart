import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:puzzle_2048/auth/auth_service.dart';
import 'package:puzzle_2048/auth/auth_screens.dart';
import 'package:puzzle_2048/auth/session_app.dart';
import 'package:puzzle_2048/controller.dart';
import 'package:puzzle_2048/storage.dart';
import 'package:puzzle_2048/game.dart';
import 'package:puzzle_2048/legal.dart';

class FakeAuth extends GameAuth {
  String? id;
  String? failure;
  int calls = 0;
  bool enabled = true, failDelete = false;
  @override
  bool get configured => enabled;
  @override
  String? get userId => id;
  @override
  String? get email => id == null ? null : 'player@example.invalid';
  @override
  String? get provider => id == null ? null : 'google';
  @override
  bool get busy => false;
  @override
  String? get error => failure;
  @override
  Future<void> signIn(String provider, {required bool acceptedTerms}) async {
    if (acceptedTerms && enabled) {
      calls++;
      id = 'player';
      notifyListeners();
    }
  }

  @override
  Future<void> signOut() async {
    id = null;
    notifyListeners();
  }

  @override
  Future<void> deleteAccount() async {
    if (failDelete) {
      failure = 'Deletion failed';
      notifyListeners();
      throw StateError('failed');
    }
    id = null;
    notifyListeners();
  }
}

void main() {
  testWidgets('legal pages work before login; consent gates provider buttons', (
    t,
  ) async {
    final auth = FakeAuth();
    t.view.physicalSize = const Size(390, 1100);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(MaterialApp(home: SignInScreen(auth: auth)));
    final button = t.widget<OutlinedButton>(
      find.widgetWithText(OutlinedButton, 'Continue with Google'),
    );
    expect(button.onPressed, isNull);
    await t.ensureVisible(find.text('Privacy Policy'));
    await t.tap(find.text('Privacy Policy'));
    await t.pumpAndSettle();
    expect(find.byType(LegalPage), findsOneWidget);
    await t.pageBack();
    await t.pumpAndSettle();
    await t.ensureVisible(find.byType(CheckboxListTile));
    await t.tap(find.byType(CheckboxListTile));
    await t.pumpAndSettle();
    await t.ensureVisible(find.text('Continue with Google'));
    await t.tap(find.text('Continue with Google'));
    await t.pumpAndSettle();
    expect(auth.calls, 1);
  });
  testWidgets('unconfigured auth cannot simulate a successful login', (
    t,
  ) async {
    final auth = FakeAuth()..enabled = false;
    t.view.physicalSize = const Size(390, 1100);
    t.view.devicePixelRatio = 1;
    addTearDown(t.view.resetPhysicalSize);
    addTearDown(t.view.resetDevicePixelRatio);
    await t.pumpWidget(MaterialApp(home: SignInScreen(auth: auth)));
    await t.tap(find.byType(CheckboxListTile));
    await t.pumpAndSettle();
    expect(
      t
          .widget<OutlinedButton>(
            find.widgetWithText(OutlinedButton, 'Continue with Facebook'),
          )
          .onPressed,
      isNull,
    );
    expect(auth.userId, isNull);
  });
  test('account progress and deletion are isolated', () async {
    SharedPreferences.setMockInitialValues({});
    final p = await SharedPreferences.getInstance();
    final a = GameStore(p, namespace: 'account.a.'),
        b = GameStore(p, namespace: 'account.b.');
    await a.save('classic', Game(seed: 1));
    await b.save('classic', Game(seed: 2));
    await p.setString('account.a.legalVersion', '2026-11-30');
    await a.clearAccount();
    expect(p.getString('account.a.legalVersion'), isNull);
    expect(a.load('classic'), isNull);
    expect(b.load('classic'), isNotNull);
  });
  testWidgets('sign-out replaces authenticated navigation with sign-in', (
    t,
  ) async {
    SharedPreferences.setMockInitialValues({
      'account.player.legalVersion': '2026-11-30',
    });
    final p = await SharedPreferences.getInstance(),
        auth = FakeAuth()..id = 'player';
    await t.pumpWidget(
      SessionApp(base: AppController(GameStore(p)), auth: auth, preferences: p),
    );
    await t.pumpAndSettle();
    expect(find.text('Continue classic'), findsOneWidget);
    await auth.signOut();
    await t.pumpAndSettle();
    expect(find.byType(SignInScreen), findsOneWidget);
    expect(find.text('Continue classic'), findsNothing);
  });
  testWidgets('failed account deletion does not erase local data', (t) async {
    final auth = FakeAuth()
      ..id = 'player'
      ..failDelete = true;
    var cleared = false;
    await t.pumpWidget(
      MaterialApp(
        home: AccountScreen(
          auth: auth,
          clearLocal: () async {
            cleared = true;
          },
        ),
      ),
    );
    await t.ensureVisible(find.text('Delete account & local progress'));
    await t.tap(find.text('Delete account & local progress'));
    await t.pumpAndSettle();
    await t.tap(find.widgetWithText(FilledButton, 'Delete account'));
    await t.pumpAndSettle();
    expect(cleared, false);
    expect(auth.userId, 'player');
    expect(find.text('Deletion failed'), findsOneWidget);
  });
}
