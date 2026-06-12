import 'package:google_mobile_ads/google_mobile_ads.dart';

class AdService {
  static final AdService _instance = AdService._internal();
  factory AdService() => _instance;
  AdService._internal();

  // Tu AdMob IDs reales
  static const String _bannerAdUnitId = 'ca-app-pub-4888490528261324/4028625364';
  static const String _interstitialAdUnitId = 'ca-app-pub-4888490528261324/1106948554';

  InterstitialAd? _interstitialAd;
  int _actionCount = 0;

  Future<void> init() async {
    await MobileAds.instance.initialize();
    _loadInterstitial();
  }

  // === BANNER ===

  BannerAd createBanner({
    required Function() onLoaded,
    required Function() onFailed,
  }) {
    return BannerAd(
      adUnitId: _bannerAdUnitId,
      size: AdSize.banner,
      request: const AdRequest(),
      listener: BannerAdListener(
        onAdLoaded: (_) => onLoaded(),
        onAdFailedToLoad: (ad, error) {
          ad.dispose();
          onFailed();
        },
      ),
    )..load();
  }

  // === INTERSTITIAL ===

  void _loadInterstitial() {
    InterstitialAd.load(
      adUnitId: _interstitialAdUnitId,
      request: const AdRequest(),
      adLoadCallback: InterstitialAdLoadCallback(
        onAdLoaded: (ad) {
          _interstitialAd = ad;
          ad.fullScreenContentCallback = FullScreenContentCallback(
            onAdDismissedFullScreenContent: (ad) {
              ad.dispose();
              _loadInterstitial(); // Pre-load next one
            },
            onAdFailedToShowFullScreenContent: (ad, error) {
              ad.dispose();
              _loadInterstitial();
            },
          );
        },
        onAdFailedToLoad: (_) {},
      ),
    );
  }

  /// Shows interstitial every 3 actions (not on every tap)
  void trackActionAndShowAd() {
    _actionCount++;
    if (_actionCount >= 3) {
      _actionCount = 0;
      showInterstitial();
    }
  }

  void showInterstitial() {
    if (_interstitialAd != null) {
      _interstitialAd!.show();
      _interstitialAd = null;
    }
  }
}
