import 'package:flutter/widgets.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

/// Creates adaptive anchored banners. Refresh rate is NOT controlled by the
/// app – it follows the setting in the AdMob console.
class BannerAdService {
  const BannerAdService({required this.adUnitId});

  final String adUnitId;

  /// Adaptive size for the given available [width] in logical pixels.
  Future<AnchoredAdaptiveBannerAdSize?> sizeFor(Orientation orientation, int width) =>
      AdSize.getLargeAnchoredAdaptiveBannerAdSizeWithOrientation(orientation, width);

  BannerAd create({
    required AdSize size,
    required void Function(Ad ad) onLoaded,
    required void Function(Ad ad, LoadAdError error) onFailed,
  }) =>
      BannerAd(
        adUnitId: adUnitId,
        size: size,
        request: const AdRequest(),
        listener: BannerAdListener(
          onAdLoaded: onLoaded,
          onAdFailedToLoad: onFailed,
        ),
      );
}
