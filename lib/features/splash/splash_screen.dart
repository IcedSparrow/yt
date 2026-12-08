import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/theme/app_colors.dart';
import '../../core/constants/app_constants.dart';
import '../../core/utils/localized_names.dart';
import '../../core/widgets/brand_logo.dart';
import '../../shared/providers/providers.dart';

/// Animated splash. Restores the download queue from the database and
/// starts (without awaiting) the consent/ads initialisation, so the user is
/// never blocked by ad loading.
class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen> with SingleTickerProviderStateMixin {
  late final AnimationController _c =
      AnimationController(vsync: this, duration: const Duration(milliseconds: 2400))..repeat();

  @override
  void initState() {
    super.initState();
    unawaited(_init());
  }

  Future<void> _init() async {
    final minDelay = Future<void>.delayed(AppConstants.minSplashDuration);
    try {
      // Opening the DB already happened in bootstrap; this restores the queue.
      await ref.read(downloadManagerProvider).restore();
    } catch (e) {
      debugPrint('queue restore failed: $e');
    }
    unawaited(ref.read(adManagerProvider).initialize());
    unawaited(ref.read(engineCapabilitiesProvider.future).then((_) {}, onError: (_) {}));
    final initialShare = await ref.read(platformBridgeProvider).initialShare().catchError((_) => null);
    await minDelay;
    if (!mounted) return;
    final settings = ref.read(settingsProvider);
    context.go(settings.onboardingDone ? Routes.home : Routes.onboarding);
    if (initialShare != null && settings.onboardingDone) {
      WidgetsBinding.instance.addPostFrameCallback((_) => handleSharedPayload(ref, initialShare));
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: AnimatedBuilder(
        animation: _c,
        builder: (context, _) {
          final t = _c.value;
          return Stack(
            fit: StackFit.expand,
            children: [
              // Slowly moving gradient glow
              Positioned(
                left: -120 + 60 * math.sin(t * 2 * math.pi),
                top: -80 + 40 * math.cos(t * 2 * math.pi),
                child: _Glow(color: AppColors.primary.withValues(alpha: 0.35), size: 380),
              ),
              Positioned(
                right: -140 + 50 * math.cos(t * 2 * math.pi),
                bottom: -100 + 50 * math.sin(t * 2 * math.pi),
                child: _Glow(color: AppColors.secondary.withValues(alpha: 0.25), size: 420),
              ),
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TweenAnimationBuilder<double>(
                      tween: Tween(begin: 0.6, end: 1),
                      duration: const Duration(milliseconds: 900),
                      curve: Curves.elasticOut,
                      builder: (_, s, child) => Transform.scale(scale: s, child: child),
                      child: BrandLogo(size: 96, rotation: t * 2 * math.pi, glow: true),
                    ),
                    const SizedBox(height: 28),
                    const Text('MediaConvert',
                        style: TextStyle(
                            color: Colors.white, fontSize: 30, fontWeight: FontWeight.w800, letterSpacing: -0.6)),
                    const SizedBox(height: 8),
                    Text(context.l10n.splashTagline,
                        style: const TextStyle(color: AppColors.textSecondary, fontSize: 15)),
                    const SizedBox(height: 36),
                    const SizedBox(
                      width: 120,
                      child: LinearProgressIndicator(minHeight: 3, backgroundColor: AppColors.surfaceHigh),
                    ),
                  ],
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}

class _Glow extends StatelessWidget {
  const _Glow({required this.color, required this.size});
  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) => Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(colors: [color, color.withValues(alpha: 0)]),
        ),
      );
}
