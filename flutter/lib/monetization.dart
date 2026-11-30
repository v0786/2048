import 'dart:async';
import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:in_app_purchase/in_app_purchase.dart';

/// Ads are always Google sample units until an explicit production configuration.
class AdIds {
  static String get banner => Platform.isIOS
      ? 'ca-app-pub-3940256099942544/2934735716'
      : 'ca-app-pub-3940256099942544/6300978111';
  static String get interstitial => Platform.isIOS
      ? 'ca-app-pub-3940256099942544/4411468910'
      : 'ca-app-pub-3940256099942544/1033173712';
  static String get rewarded => Platform.isIOS
      ? 'ca-app-pub-3940256099942544/1712485313'
      : 'ca-app-pub-3940256099942544/5224354917';
}

class AdFrequency {
  int completed = 0;
  DateTime? last;
  bool eligible(DateTime now) =>
      completed >= 3 && (last == null || now.difference(last!).inMinutes >= 3);
  void shown(DateTime now) {
    completed = 0;
    last = now;
  }
}

class RewardGate {
  bool _granted = false;
  void grant(VoidCallback reward) {
    if (!_granted) {
      _granted = true;
      reward();
    }
  }
}

class Ads extends ChangeNotifier {
  bool allowed = false, removed = false, busy = false;
  InterstitialAd? _interstitial;
  RewardedAd? _rewarded;
  final frequency = AdFrequency();
  bool get supported => !kIsWeb && (Platform.isAndroid || Platform.isIOS);
  Future<void> initialize() async {
    if (!supported) return;
    try {
      ConsentInformation.instance.requestConsentInfoUpdate(
        ConsentRequestParameters(),
        () async {
          ConsentForm.loadAndShowConsentFormIfRequired((error) async {
            if (error != null) return;
            allowed = await ConsentInformation.instance.canRequestAds();
            if (allowed) {
              await MobileAds.instance.initialize();
              preload();
              notifyListeners();
            }
          });
        },
        (error) {
          allowed = false;
        },
      );
    } catch (_) {
      allowed = false;
    }
  }

  Future<void> privacyOptions() async {
    if (!supported) return;
    allowed = false;
    _interstitial?.dispose();
    _interstitial = null;
    _rewarded?.dispose();
    _rewarded = null;
    notifyListeners();
    try {
      await ConsentForm.showPrivacyOptionsForm((error) async {
        allowed =
            error == null && await ConsentInformation.instance.canRequestAds();
        if (allowed) preload();
        notifyListeners();
      });
    } catch (_) {
      allowed = false;
    }
  }

  void setRemoved(bool value) {
    removed = value;
    if (value) {
      _interstitial?.dispose();
      _interstitial = null;
    }
    notifyListeners();
  }

  void preload() {
    if (!allowed || busy) return;
    if (!removed && _interstitial == null) {
      InterstitialAd.load(
        adUnitId: AdIds.interstitial,
        request: const AdRequest(nonPersonalizedAds: true),
        adLoadCallback: InterstitialAdLoadCallback(
          onAdLoaded: (ad) => _interstitial = ad,
          onAdFailedToLoad: (_) => _interstitial = null,
        ),
      );
    }
    if (_rewarded == null) {
      RewardedAd.load(
        adUnitId: AdIds.rewarded,
        request: const AdRequest(nonPersonalizedAds: true),
        rewardedAdLoadCallback: RewardedAdLoadCallback(
          onAdLoaded: (ad) {
            _rewarded = ad;
            notifyListeners();
          },
          onAdFailedToLoad: (_) {
            _rewarded = null;
            notifyListeners();
          },
        ),
      );
    }
  }

  bool get rewardReady => allowed && _rewarded != null && !busy;
  Future<bool> reward(VoidCallback onReward) async {
    if (!rewardReady) return false;
    final ad = _rewarded!;
    _rewarded = null;
    busy = true;
    final completion = Completer<bool>();
    final gate = RewardGate();
    void finish(bool ok) {
      ad.dispose();
      busy = false;
      if (!completion.isCompleted) completion.complete(ok);
      preload();
      notifyListeners();
    }

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (_) => finish(true),
      onAdFailedToShowFullScreenContent: (_, _) => finish(false),
    );
    try {
      await ad.show(onUserEarnedReward: (_, reward) => gate.grant(onReward));
    } catch (_) {
      finish(false);
    }
    return completion.future;
  }

  Future<void> completedGame() async {
    frequency.completed++;
    final now = DateTime.now();
    if (!allowed ||
        removed ||
        busy ||
        !frequency.eligible(now) ||
        _interstitial == null) {
      return;
    }
    final ad = _interstitial!;
    _interstitial = null;
    busy = true;
    final done = Completer<void>();
    void finish() {
      ad.dispose();
      busy = false;
      if (!done.isCompleted) done.complete();
      preload();
    }

    ad.fullScreenContentCallback = FullScreenContentCallback(
      onAdDismissedFullScreenContent: (_) => finish(),
      onAdFailedToShowFullScreenContent: (_, _) => finish(),
    );
    try {
      frequency.shown(now);
      await ad.show();
    } catch (_) {
      finish();
    }
    return done.future;
  }

  @override
  void dispose() {
    _interstitial?.dispose();
    _rewarded?.dispose();
    super.dispose();
  }
}

typedef PurchaseVerifier = Future<bool> Function(PurchaseDetails purchase);

/// Native purchase lifecycle; release checkout stays disabled until a verifier
/// has been supplied. No locally persisted boolean grants an entitlement.
class Purchases extends ChangeNotifier {
  Purchases({this.verifier, this.sandbox = false, InAppPurchase? store})
    : _store = store;
  static const productId = 'lumen_remove_ads';
  final InAppPurchase? _store;
  InAppPurchase get store => _store ?? InAppPurchase.instance;
  final PurchaseVerifier? verifier;
  final bool sandbox;
  ProductDetails? product;
  bool removed = false, pending = false, available = false;
  String message = 'Connect to the store to check availability.';
  StreamSubscription<List<PurchaseDetails>>? subscription;
  bool get canBuy =>
      available && !removed && product != null && !pending && verifier != null;
  Future<void> initialize() async {
    subscription = store.purchaseStream.listen(
      process,
      onError: (Object error) {
        pending = false;
        message = 'Store connection failed. Try restore again.';
        notifyListeners();
      },
    );
    try {
      available = await store.isAvailable();
      if (!available) {
        message = 'Store unavailable. Offline gameplay is ready.';
        notifyListeners();
        return;
      }
      final response = await store.queryProductDetails({productId});
      if (response.productDetails.isNotEmpty) {
        product = response.productDetails.first;
      }
      message = product == null
          ? 'Remove ads is not configured in this store.'
          : verifier == null && !sandbox
          ? 'Purchases are not enabled in this preview.'
          : 'One purchase. A quieter space.';
      await store.restorePurchases();
      notifyListeners();
    } catch (_) {
      message = 'Store unavailable. Try again later.';
      notifyListeners();
    }
  }

  Future<void> process(List<PurchaseDetails> updates) async {
    for (final p in updates) {
      if (p.productID != productId) continue;
      var verifiedThisPurchase = false;
      pending = p.status == PurchaseStatus.pending;
      if (pending) {
        message = 'Waiting for store approval…';
        notifyListeners();
        continue;
      }
      if (p.status == PurchaseStatus.canceled) {
        message = 'Purchase cancelled. You were not charged by this app.';
      }
      if (p.status == PurchaseStatus.error) {
        message = 'Purchase failed. Please try again in the store.';
      }
      if (p.status == PurchaseStatus.purchased ||
          p.status == PurchaseStatus.restored) {
        try {
          final valid = verifier != null ? await verifier!(p) : false;
          if (valid) {
            verifiedThisPurchase = true;
            removed = true;
            message = 'Ads removed. Thank you!';
          } else {
            message =
                'Purchase could not be verified. Please contact store support.';
          }
        } catch (_) {
          message = 'Verification unavailable. Restore again later.';
          notifyListeners();
          continue;
        }
      }
      if (verifiedThisPurchase &&
          (p.status == PurchaseStatus.purchased ||
              p.status == PurchaseStatus.restored) &&
          p.pendingCompletePurchase) {
        try {
          await store.completePurchase(p);
        } catch (_) {
          message = 'Store completion pending. Restore again later.';
        }
      }
      notifyListeners();
    }
  }

  Future<void> buy() async {
    if (!canBuy) return;
    pending = true;
    notifyListeners();
    try {
      final started = await store.buyNonConsumable(
        purchaseParam: PurchaseParam(productDetails: product!),
      );
      if (!started) {
        pending = false;
        message = 'Purchase did not start.';
      }
    } catch (_) {
      pending = false;
      message = 'Purchase unavailable. Please try again.';
    }
    notifyListeners();
  }

  Future<void> restore() async {
    try {
      await store.restorePurchases();
      message = 'Restore requested. The store will return eligible purchases.';
    } catch (_) {
      message = 'Restore failed. Check your connection.';
    }
    notifyListeners();
  }

  @override
  void dispose() {
    subscription?.cancel();
    super.dispose();
  }
}
