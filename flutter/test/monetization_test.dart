import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:puzzle_2048/monetization.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('frequency requires 3 completions and a 3 minute cooldown', () {
    final f = AdFrequency();
    final now = DateTime(2026, 11, 30);
    expect(f.eligible(now), false);
    f.completed = 3;
    expect(f.eligible(now), true);
    f.shown(now);
    f.completed = 3;
    expect(f.eligible(now.add(const Duration(minutes: 2))), false);
    expect(f.eligible(now.add(const Duration(minutes: 3))), true);
  });
  test('reward callback delivers at most once', () {
    final gate = RewardGate();
    var undos = 0;
    expect(undos, 0);
    gate.grant(() => undos++);
    gate.grant(() => undos++);
    expect(undos, 1);
  });
  test('ad failure/unavailable does not grant reward or block game', () async {
    final ads = Ads();
    var rewards = 0;
    expect(await ads.reward(() => rewards++), false);
    expect(rewards, 0);
    await ads.completedGame();
    expect(ads.busy, false);
    ads.dispose();
  });
  PurchaseDetails purchase(PurchaseStatus status) => PurchaseDetails(
    productID: Purchases.productId,
    verificationData: PurchaseVerificationData(
      localVerificationData: '',
      serverVerificationData: 'receipt',
      source: 'test',
    ),
    transactionDate: '1',
    status: status,
  );
  test(
    'purchase pending cancelled failed and unverified never grant',
    () async {
      final p = Purchases();
      await p.process([purchase(PurchaseStatus.pending)]);
      expect(p.pending, true);
      await p.process([purchase(PurchaseStatus.canceled)]);
      expect(p.pending, false);
      expect(p.removed, false);
      await p.process([purchase(PurchaseStatus.error)]);
      expect(p.removed, false);
      await p.process([purchase(PurchaseStatus.purchased)]);
      expect(p.removed, false);
      p.dispose();
    },
  );
  test(
    'only injected successful verifier grants/restores entitlement',
    () async {
      final p = Purchases(verifier: (_) async => true);
      await p.process([purchase(PurchaseStatus.restored)]);
      expect(p.removed, true);
      p.dispose();
      final rejected = Purchases(verifier: (_) async => false);
      await rejected.process([purchase(PurchaseStatus.purchased)]);
      expect(rejected.removed, false);
      rejected.dispose();
    },
  );
}
