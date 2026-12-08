import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../core/platform/native_bridge.dart';
import '../core/security/url_validator.dart';
import '../core/utils/localized_names.dart';
import '../features/converter/converter_screen.dart';
import '../features/downloads/downloads_screen.dart';
import '../features/home/home_screen.dart';
import '../features/legal/legal_screen.dart';
import '../features/library/library_screen.dart';
import '../features/media_preview/media_preview_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/player/player_screen.dart';
import '../features/rewards/rewards_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/splash/splash_screen.dart';
import '../shared/models/library_item.dart';
import '../shared/providers/providers.dart';

abstract final class Routes {
  static const splash = '/splash';
  static const onboarding = '/onboarding';
  static const home = '/home';
  static const downloads = '/downloads';
  static const convert = '/convert';
  static const library = '/library';
  static const settings = '/settings';
  static const preview = '/preview';
  static const rewards = '/rewards';
  static const player = '/player';
  static String legal(String doc) => '/legal/$doc';
}

final routerProvider = Provider<GoRouter>((ref) {
  final router = GoRouter(
    initialLocation: Routes.splash,
    routes: [
      GoRoute(path: Routes.splash, builder: (_, _) => const SplashScreen()),
      GoRoute(path: Routes.onboarding, builder: (_, _) => const OnboardingScreen()),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(routes: [GoRoute(path: Routes.home, builder: (_, _) => const HomeScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: Routes.downloads, builder: (_, _) => const DownloadsScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: Routes.convert, builder: (_, _) => const ConverterScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: Routes.library, builder: (_, _) => const LibraryScreen())]),
          StatefulShellBranch(routes: [GoRoute(path: Routes.settings, builder: (_, _) => const SettingsScreen())]),
        ],
      ),
      GoRoute(
        path: Routes.preview,
        builder: (_, s) => MediaPreviewScreen(url: (s.extra as String?) ?? s.uri.queryParameters['url'] ?? ''),
      ),
      GoRoute(path: Routes.rewards, builder: (_, _) => const RewardsScreen()),
      GoRoute(path: Routes.player, builder: (_, s) => PlayerScreen(item: s.extra! as LibraryItem)),
      GoRoute(path: '/legal/:doc', builder: (_, s) => LegalScreen(doc: s.pathParameters['doc'] ?? 'privacy')),
    ],
  );
  ref.onDispose(router.dispose);
  return router;
});

/// Routes content shared from other apps (Android Share Intent).
void handleSharedPayload(WidgetRef ref, SharedPayload payload) {
  final router = ref.read(routerProvider);
  if (payload.isFile) {
    ref.read(pendingImportsProvider.notifier).add([payload.path!]);
    router.go(Routes.convert);
    return;
  }
  final url = UrlValidator.extractFirstUrl(payload.text);
  if (url != null) router.push(Routes.preview, extra: url);
}

/// Bottom navigation shell. Tabs keep their state (IndexedStack).
class AppShell extends StatelessWidget {
  const AppShell({super.key, required this.shell});
  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final items = [
      (Icons.home_outlined, Icons.home_rounded, l.navHome),
      (Icons.downloading_outlined, Icons.downloading_rounded, l.navDownloads),
      (Icons.transform_outlined, Icons.transform_rounded, l.navConvert),
      (Icons.video_library_outlined, Icons.video_library_rounded, l.navLibrary),
      (Icons.settings_outlined, Icons.settings_rounded, l.navSettings),
    ];
    return Scaffold(
      body: shell,
      bottomNavigationBar: NavigationBar(
        selectedIndex: shell.currentIndex,
        animationDuration: const Duration(milliseconds: 450),
        onDestinationSelected: (i) {
          HapticFeedback.selectionClick();
          shell.goBranch(i, initialLocation: i == shell.currentIndex);
        },
        destinations: [
          for (final (outlined, filled, label) in items)
            NavigationDestination(
              icon: Icon(outlined),
              selectedIcon: TweenAnimationBuilder<double>(
                tween: Tween(begin: 0.7, end: 1),
                duration: const Duration(milliseconds: 350),
                curve: Curves.elasticOut,
                builder: (_, v, child) => Transform.scale(scale: v, child: child),
                child: Icon(filled),
              ),
              label: label,
            ),
        ],
      ),
    );
  }
}
