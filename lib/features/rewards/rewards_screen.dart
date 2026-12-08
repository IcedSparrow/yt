import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/theme/app_colors.dart';
import '../../core/ads/reward_repository.dart';
import '../../core/utils/localized_names.dart';
import '../../core/widgets/ui_kit.dart';
import '../../shared/providers/providers.dart';
import 'reward_flow.dart';

class RewardsScreen extends ConsumerStatefulWidget {
  const RewardsScreen({super.key});

  @override
  ConsumerState<RewardsScreen> createState() => _RewardsScreenState();
}

class _RewardsScreenState extends ConsumerState<RewardsScreen> {
  @override
  void initState() {
    super.initState();
    // Prepare an ad in advance so the voluntary flow starts quickly.
    ref.read(adManagerProvider).preloadRewarded();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = BrandTokens.of(context);
    final credits = ref.watch(creditsProvider).value;
    final history = ref.watch(creditHistoryProvider).value ?? const <LedgerEntry>[];
    final config = ref.watch(adConfigProvider);
    final adState = ref.watch(adStateProvider);
    final earned = history.where((e) => e.type == 'earned').toList();
    final used = history.where((e) => e.type != 'earned').toList();
    final fmt = DateFormat.yMMMd(Localizations.localeOf(context).toString()).add_Hm();

    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(title: Text(l.rewardsTitle)),
        body: ListView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
          children: [
            Container(
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                gradient: AppColors.brandGradient,
                borderRadius: BorderRadius.circular(26),
                boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.35), blurRadius: 30, offset: const Offset(0, 12))],
              ),
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(l.rewardsAvailable, style: const TextStyle(color: Colors.white70)),
                const SizedBox(height: 6),
                TweenAnimationBuilder<double>(
                  tween: Tween(end: (credits?.downloadsAvailable ?? 0).toDouble()),
                  duration: const Duration(milliseconds: 600),
                  builder: (_, v, _) => Text('${v.round()}',
                      style: const TextStyle(color: Colors.white, fontSize: 56, fontWeight: FontWeight.w800, height: 1)),
                ),
                const SizedBox(height: 16),
                Row(children: [
                  Expanded(child: _Stat(label: l.rewardsBonus, value: '${credits?.bonusCredits ?? 0} / ${config.maxBonusCredits}')),
                  Expanded(
                    child: _Stat(
                      label: l.rewardsFreeToday,
                      value: l.rewardsFreeTodayValue(credits?.freeRemainingToday ?? 0, config.freeDownloadsPerDay),
                    ),
                  ),
                ]),
              ]),
            ),
            const SizedBox(height: 18),
            if (credits?.atMaximum ?? false)
              Center(child: InfoPill(icon: Icons.check_circle_rounded, color: t.success, label: l.rewardsAtMax))
            else
              GradientButton(
                label: l.rewardsWatch,
                icon: Icons.play_circle_fill_rounded,
                onPressed: adState.adsEnabled ? () => runRewardFlow(context, ref) : null,
              ),
            const SizedBox(height: 8),
            Center(child: Text(l.rewardsMax(config.maxBonusCredits), style: TextStyle(color: t.textSecondary, fontSize: 12))),
            if (config.isTestMode && adState.adsEnabled)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Center(child: InfoPill(icon: Icons.science_rounded, color: t.warning, label: l.adsTestMode)),
              ),
            if (config.problems.isNotEmpty)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(l.adsMisconfigured, textAlign: TextAlign.center, style: TextStyle(color: t.warning)),
              ),
            SectionHeader(l.rewardsRulesTitle),
            GlassCard(
              child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Text(
                  l.rewardsRules(config.freeDownloadsPerDay, config.creditsPerRewardedAd, config.maxBonusCredits,
                      config.creditsPerDownload),
                  style: const TextStyle(height: 1.55),
                ),
                const SizedBox(height: 10),
                Text(l.rewardsLocalNote, style: TextStyle(color: t.textSecondary, fontSize: 12.5, height: 1.4)),
              ]),
            ),
            const SizedBox(height: 12),
            TabBar(tabs: [Tab(text: l.rewardsEarnedHistory), Tab(text: l.rewardsUsedHistory)]),
            SizedBox(
              height: 320,
              child: TabBarView(children: [
                _HistoryList(entries: earned, fmt: fmt),
                _HistoryList(entries: used, fmt: fmt),
              ]),
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(label, style: const TextStyle(color: Colors.white70, fontSize: 12)),
        Text(value, style: const TextStyle(color: Colors.white, fontSize: 18, fontWeight: FontWeight.w700)),
      ]);
}

class _HistoryList extends StatelessWidget {
  const _HistoryList({required this.entries, required this.fmt});
  final List<LedgerEntry> entries;
  final DateFormat fmt;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = BrandTokens.of(context);
    if (entries.isEmpty) {
      return Center(child: Text(l.rewardsHistoryEmpty, style: TextStyle(color: t.textSecondary)));
    }
    return ListView.builder(
      itemCount: entries.length,
      itemBuilder: (_, i) {
        final e = entries[i];
        final (icon, label, color) = switch (e.type) {
          'earned' => (Icons.add_circle_rounded, l.ledgerEarned, t.success),
          'refunded' => (Icons.undo_rounded, l.ledgerRefunded, AppColors.accent),
          _ => (Icons.remove_circle_rounded, e.source == 'free' ? l.ledgerSpentFree : l.ledgerSpentBonus, t.warning),
        };
        return ListTile(
          contentPadding: EdgeInsets.zero,
          leading: Icon(icon, color: color),
          title: Text(label),
          subtitle: Text(fmt.format(e.createdAt)),
          trailing: Text(e.amount > 0 ? '+${e.amount}' : '${e.amount}',
              style: TextStyle(color: color, fontWeight: FontWeight.w700)),
        );
      },
    );
  }
}
