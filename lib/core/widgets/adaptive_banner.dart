import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';
import 'package:material_ui/material_ui.dart';

import '../../shared/providers/providers.dart';

/// Anchored adaptive banner.
///
/// * requested only when consent allows it (`canRequestAds`) and the SDK is
///   initialised,
/// * sized to the available width (adaptive), placed inside the screen body
///   so it never overlaps the bottom navigation or content,
/// * collapses to zero height when not loaded or when the keyboard is open,
/// * never refreshed by the app – refresh follows the AdMob console setting.
class AdaptiveBannerSlot extends ConsumerStatefulWidget {
  const AdaptiveBannerSlot({super.key});

  @override
  ConsumerState<AdaptiveBannerSlot> createState() => _AdaptiveBannerSlotState();
}

class _AdaptiveBannerSlotState extends ConsumerState<AdaptiveBannerSlot> {
  BannerAd? _ad;
  bool _loaded = false;
  int? _requestedWidth;
  Orientation? _requestedOrientation;

  Future<void> _load(int width, Orientation orientation) async {
    final service = ref.read(adManagerProvider).bannerService;
    if (service == null) return;
    _requestedWidth = width;
    _requestedOrientation = orientation;
    final size = await service.sizeFor(orientation, width);
    if (!mounted || size == null) return;
    await _ad?.dispose();
    _loaded = false;
    final ad = service.create(
      size: size,
      onLoaded: (_) {
        if (mounted) setState(() => _loaded = true);
      },
      onFailed: (ad, _) {
        ad.dispose();
        if (mounted) {
          setState(() {
            _ad = null;
            _loaded = false;
          });
        }
      },
    );
    _ad = ad;
    await ad.load();
  }

  @override
  void dispose() {
    _ad?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final allowed = ref.watch(adStateProvider.select((s) => s.bannersAllowed));
    if (!allowed) return const SizedBox.shrink();
    final keyboardOpen = MediaQuery.viewInsetsOf(context).bottom > 0;
    final orientation = MediaQuery.orientationOf(context);
    return LayoutBuilder(builder: (context, constraints) {
      final width = constraints.maxWidth.truncate();
      if (width > 0 && (width != _requestedWidth || orientation != _requestedOrientation)) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) _load(width, orientation);
        });
      }
      final ad = _ad;
      if (!_loaded || ad == null || keyboardOpen) return const SizedBox.shrink();
      return Padding(
        padding: const EdgeInsets.only(top: 8),
        child: SizedBox(
          width: ad.size.width.toDouble(),
          height: ad.size.height.toDouble(),
          child: AdWidget(ad: ad),
        ),
      );
    });
  }
}
