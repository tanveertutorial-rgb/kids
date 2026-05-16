import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:flutter/foundation.dart';

class AdService {
  static String get bannerAdUnitId {
    if (kIsWeb) return ''; // Ads not supported on Web
    
    // TODO: Replace with your PRODUCTION AdMob Ad Unit IDs
    // Android: ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX
    // iOS: ca-app-pub-XXXXXXXXXXXXXXXX/XXXXXXXXXX
    
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        // Currently using Google Test ID
        return 'ca-app-pub-3940256099942544/6300978111';
      case TargetPlatform.iOS:
        // Currently using Google Test ID
        return 'ca-app-pub-3940256099942544/2934735716';
      default:
        return '';
    }
  }

  static Future<void> initialize() async {
    if (kIsWeb) return;
    
    if (defaultTargetPlatform == TargetPlatform.android || 
        defaultTargetPlatform == TargetPlatform.iOS) {
      await MobileAds.instance.initialize();
    }
  }

  static BannerAd createBannerAd({
    required void Function(Ad) onAdLoaded,
    required void Function(Ad, LoadAdError) onAdFailedToLoad,
  }) {
    return BannerAd(
      adUnitId: bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: onAdLoaded,
        onAdFailedToLoad: onAdFailedToLoad,
      ),
    );
  }
}
