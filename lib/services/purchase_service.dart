import 'dart:async';
import 'package:in_app_purchase/in_app_purchase.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:flutter/foundation.dart';

class PurchaseService {
  static const String _premiumStatusKey = 'is_premium_active';
  final InAppPurchase _iap = InAppPurchase.instance;
  late StreamSubscription<List<PurchaseDetails>> _subscription;
  
  bool _isPremium = false;
  bool get isPremium => _isPremium;

  Function(bool)? onStatusChanged;

  Future<void> initialize() async {
    final prefs = await SharedPreferences.getInstance();
    _isPremium = prefs.getBool(_premiumStatusKey) ?? false;

    // IAP only supported on Mobile
    if (kIsWeb || (defaultTargetPlatform != TargetPlatform.android && 
                   defaultTargetPlatform != TargetPlatform.iOS)) {
      return;
    }

    final Stream<List<PurchaseDetails>> purchaseUpdated = _iap.purchaseStream;
    _subscription = purchaseUpdated.listen((purchaseDetailsList) {
      _listenToPurchaseUpdated(purchaseDetailsList);
    }, onDone: () {
      _subscription.cancel();
    }, onError: (error) {
      // Handle error here
    });
  }

  void dispose() {
    _subscription.cancel();
  }

  Future<void> _listenToPurchaseUpdated(List<PurchaseDetails> purchaseDetailsList) async {
    for (var purchaseDetails in purchaseDetailsList) {
      if (purchaseDetails.status == PurchaseStatus.pending) {
        // Show pending UI if needed
      } else {
        if (purchaseDetails.status == PurchaseStatus.error) {
          // Handle error
        } else if (purchaseDetails.status == PurchaseStatus.purchased ||
                   purchaseDetails.status == PurchaseStatus.restored) {
          
          _isPremium = true;
          final prefs = await SharedPreferences.getInstance();
          await prefs.setBool(_premiumStatusKey, true);
          
          if (onStatusChanged != null) onStatusChanged!(true);
        }
        
        if (purchaseDetails.pendingCompletePurchase) {
          await _iap.completePurchase(purchaseDetails);
        }
      }
    }
  }

  Future<void> buySubscription(String productId) async {
    final bool available = await _iap.isAvailable();
    if (!available) {
      debugPrint('Purchase Error: Store not available.');
      return;
    }

    final Set<String> kIds = <String>{productId};
    final ProductDetailsResponse response = await _iap.queryProductDetails(kIds);
    
    if (response.notFoundIDs.isNotEmpty) {
      debugPrint('Purchase Error: Product ID "${response.notFoundIDs.join(", ")}" not found in store.');
      return;
    }

    final PurchaseParam purchaseParam = PurchaseParam(productDetails: response.productDetails.first);
    await _iap.buyNonConsumable(purchaseParam: purchaseParam);
  }

  Future<void> restorePurchases() async {
    await _iap.restorePurchases();
  }
}
