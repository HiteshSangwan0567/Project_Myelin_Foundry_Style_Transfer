import '../models/store_item.dart';

class IapPurchaseResult {
  const IapPurchaseResult({
    required this.success,
    required this.message,
  });

  final bool success;
  final String message;
}

/// Abstract monetization interface so the game stays 100% Free-For-All today
/// while allowing seamless Google Play Billing / Apple StoreKit integration
/// via `in_app_purchase` in a future release.
abstract class IapService {
  bool get isStoreLive;

  Future<IapPurchaseResult> purchaseItem(StoreItem item);

  Future<void> restorePurchases();
}

class FreeForAllStubIapService implements IapService {
  @override
  bool get isStoreLive => false;

  @override
  Future<IapPurchaseResult> purchaseItem(StoreItem item) async {
    return IapPurchaseResult(
      success: false,
      message:
          '${item.name} is a future optional cosmetic. All 50 levels and tier rewards are 100% Free-For-All!',
    );
  }

  @override
  Future<void> restorePurchases() async {
    // Future: wire `InAppPurchase.instance.restorePurchases()` here.
  }
}
