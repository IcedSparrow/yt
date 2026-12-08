import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../core/ads/ad_state.dart';
import '../../core/utils/localized_names.dart';
import '../../core/widgets/ui_kit.dart';
import '../../shared/providers/providers.dart';

bool _flowActive = false;

/// Voluntary rewarded-ad flow:
/// 1. transparent consent dialog ("Unlock an extra download"),
/// 2. only after "Watch ad" the ad is requested/shown,
/// 3. the credit is granted exclusively by `onUserEarnedReward`.
/// Returns null when the user declined.
Future<RewardOutcome?> runRewardFlow(BuildContext context, WidgetRef ref) async {
  if (_flowActive) return RewardOutcome.busy; // double tap protection
  _flowActive = true;
  try {
    final l = context.l10n;
    unawaited(ref.read(adManagerProvider).preloadRewarded());
    final agreed = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        icon: Container(
          padding: const EdgeInsets.all(14),
          decoration: const BoxDecoration(gradient: AppColors.brandGradient, shape: BoxShape.circle),
          child: const Icon(Icons.lock_open_rounded, color: Colors.white, size: 28),
        ),
        title: Text(l.rewardDialogTitle, textAlign: TextAlign.center),
        content: Text(l.rewardDialogBody, textAlign: TextAlign.center),
        actionsAlignment: MainAxisAlignment.center,
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.notNow)),
          FilledButton.icon(
            onPressed: () => Navigator.pop(ctx, true),
            icon: const Icon(Icons.play_circle_fill_rounded),
            label: Text(l.rewardDialogWatch),
          ),
        ],
      ),
    );
    if (agreed != true || !context.mounted) return null;

    final outcomeFuture = ref.read(adManagerProvider).watchAdForCredit();
    // Small non-dismissible loader while the ad loads (max ~12 s).
    showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => PopScope(
        canPop: false,
        child: Center(
          child: Container(
            padding: const EdgeInsets.all(22),
            decoration: BoxDecoration(color: Theme.of(context).colorScheme.surface, borderRadius: BorderRadius.circular(20)),
            child: const CircularProgressIndicator(),
          ),
        ),
      ),
    );
    final outcome = await outcomeFuture;
    if (context.mounted) {
      Navigator.of(context, rootNavigator: true).pop();
      showSnack(context, l.rewardOutcomeMessage(outcome));
    }
    return outcome;
  } finally {
    _flowActive = false;
  }
}

