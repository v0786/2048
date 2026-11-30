import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:puzzle_2048/monetization.dart';

class FakeStore implements InAppPurchase {
  int acknowledgements = 0;
  @override
  Future<void> completePurchase(PurchaseDetails p) async {
    acknowledgements++;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

PurchaseDetails receipt() => PurchaseDetails(
  productID: Purchases.productId,
  verificationData: PurchaseVerificationData(
    localVerificationData: 'untrusted',
    serverVerificationData: 'untrusted',
    source: 'test',
  ),
  transactionDate: '1',
  status: PurchaseStatus.purchased,
)..pendingCompletePurchase = true;
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('failed verification cannot acknowledge a purchase', () async {
    final store = FakeStore();
    final p = Purchases(store: store, verifier: (_) async => false);
    await p.process([receipt()]);
    expect(p.removed, false);
    expect(store.acknowledgements, 0);
    p.dispose();
  });
  test('only verified transaction is acknowledged', () async {
    final store = FakeStore();
    var valid = true;
    final p = Purchases(store: store, verifier: (_) async => valid);
    await p.process([receipt()]);
    expect(p.removed, true);
    expect(store.acknowledgements, 1);
    valid = false;
    await p.process([receipt()]);
    expect(store.acknowledgements, 1);
    p.dispose();
  });
  test('sandbox flag alone does not trust arbitrary receipt', () async {
    final p = Purchases(sandbox: true);
    await p.process([receipt()]);
    expect(p.removed, false);
    p.dispose();
  });
}
