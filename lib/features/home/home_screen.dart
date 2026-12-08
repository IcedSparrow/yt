import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/theme/app_colors.dart';
import '../../core/security/url_validator.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/localized_names.dart';
import '../../core/widgets/adaptive_banner.dart';
import '../../core/widgets/brand_logo.dart';
import '../../core/widgets/ui_kit.dart';
import '../../shared/models/library_item.dart';
import '../../shared/models/media_models.dart';
import '../../shared/providers/providers.dart';
import '../library/widgets/library_thumbnail.dart';
import '../rewards/reward_flow.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  final _controller = TextEditingController();
  SourcePlatform? _detected;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_detect);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _detect() {
    SourcePlatform? p;
    final url = UrlValidator.extractFirstUrl(_controller.text) ?? _controller.text.trim();
    final uri = Uri.tryParse(url.contains('://') ? url : 'https://$url');
    if (uri != null && uri.host.contains('.')) {
      p = ref.read(adapterRegistryProvider).detect(uri)?.platform;
    }
    if (p != _detected) setState(() => _detected = p);
  }

  /// Reads the clipboard ONLY on explicit user action (never in background).
  Future<void> _paste() async {
    final data = await Clipboard.getData(Clipboard.kTextPlain);
    final text = data?.text;
    if (text == null) return;
    _controller.text = UrlValidator.extractFirstUrl(text) ?? text.trim();
    _controller.selection = TextSelection.collapsed(offset: _controller.text.length);
  }

  void _analyze() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;
    FocusScope.of(context).unfocus();
    context.push(Routes.preview, extra: UrlValidator.extractFirstUrl(text) ?? text);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final credits = ref.watch(creditsProvider).value;
    final recent = ref.watch(libraryProvider).value?.take(5).toList() ?? const <LibraryItem>[];
    final t = BrandTokens.of(context);

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: Column(
          children: [
            Expanded(
              child: CustomScrollView(
                slivers: [
                  SliverPadding(
                    padding: const EdgeInsets.fromLTRB(20, 12, 20, 24),
                    sliver: SliverList.list(children: [
                      Row(
                        children: [
                          const Expanded(child: Align(alignment: Alignment.centerLeft, child: BrandWordmark(size: 32))),
                          const SizedBox(width: 8),
                          _CreditsChip(
                            label: l.creditsCount(credits?.downloadsAvailable ?? 0),
                            onTap: () => context.push(Routes.rewards),
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      Text(l.homeHeadline, style: Theme.of(context).textTheme.displaySmall),
                      const SizedBox(height: 10),
                      Text(l.homeSubtitle, style: TextStyle(color: t.textSecondary, fontSize: 15)),
                      const SizedBox(height: 22),
                      GlassCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            TextField(
                              controller: _controller,
                              keyboardType: TextInputType.url,
                              textInputAction: TextInputAction.go,
                              autocorrect: false,
                              onSubmitted: (_) => _analyze(),
                              decoration: InputDecoration(
                                hintText: l.homePasteHint,
                                prefixIcon: const Icon(Icons.link_rounded),
                                suffixIcon: ValueListenableBuilder(
                                  valueListenable: _controller,
                                  builder: (_, v, _) => v.text.isEmpty
                                      ? TextButton.icon(
                                          onPressed: _paste,
                                          icon: const Icon(Icons.content_paste_rounded, size: 18),
                                          label: Text(l.homePaste),
                                        )
                                      : IconButton(
                                          tooltip: l.close,
                                          onPressed: _controller.clear,
                                          icon: const Icon(Icons.close_rounded),
                                        ),
                                ),
                              ),
                            ),
                            AnimatedSize(
                              duration: const Duration(milliseconds: 220),
                              child: _detected == null
                                  ? const SizedBox(height: 14)
                                  : Padding(
                                      padding: const EdgeInsets.symmetric(vertical: 12),
                                      child: Align(
                                        alignment: Alignment.centerLeft,
                                        child: InfoPill(
                                          icon: platformIcon(_detected!),
                                          color: platformTint(_detected!),
                                          label: l.homeDetected(l.platformName(_detected!)),
                                        ),
                                      ),
                                    ),
                            ),
                            ValueListenableBuilder(
                              valueListenable: _controller,
                              builder: (_, v, _) => GradientButton(
                                label: l.homeAnalyze,
                                icon: Icons.auto_awesome_rounded,
                                onPressed: v.text.trim().isEmpty ? null : _analyze,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 14),
                      if (credits != null)
                        Row(
                          children: [
                            Icon(Icons.today_rounded, size: 18, color: t.textSecondary),
                            const SizedBox(width: 8),
                            Expanded(
                              child: Text(l.homeFreeLimitInfo(credits.freeRemainingToday, credits.freePerDay),
                                  style: TextStyle(color: t.textSecondary)),
                            ),
                            TextButton.icon(
                              onPressed: credits.atMaximum ? null : () => runRewardFlow(context, ref),
                              icon: const Icon(Icons.play_circle_outline_rounded, size: 18),
                              label: Text(l.homeGetCredit),
                            ),
                          ],
                        ),
                      SectionHeader(l.homeSupportedPlatforms),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          for (final p in SourcePlatform.values.where((p) => p != SourcePlatform.local))
                            Chip(
                              avatar: Icon(platformIcon(p), size: 18, color: platformTint(p)),
                              label: Text(l.platformName(p)),
                            ),
                        ],
                      ),
                      const SizedBox(height: 20),
                      GlassCard(
                        gradient: AppColors.softGradient,
                        onTap: () => context.go(Routes.convert),
                        child: Row(
                          children: [
                            Container(
                              padding: const EdgeInsets.all(12),
                              decoration: BoxDecoration(gradient: AppColors.brandGradient, borderRadius: BorderRadius.circular(16)),
                              child: const Icon(Icons.transform_rounded, color: Colors.white),
                            ),
                            const SizedBox(width: 14),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(l.homeLocalConvertTitle, style: Theme.of(context).textTheme.titleMedium),
                                  const SizedBox(height: 2),
                                  Text(l.homeLocalConvertBody, style: TextStyle(color: t.textSecondary)),
                                ],
                              ),
                            ),
                            const Icon(Icons.chevron_right_rounded),
                          ],
                        ),
                      ),
                      SectionHeader(
                        l.homeRecent,
                        trailing: recent.isEmpty
                            ? null
                            : TextButton(onPressed: () => context.go(Routes.library), child: Text(l.seeAll)),
                      ),
                      if (recent.isEmpty)
                        Text(l.homeRecentEmpty, style: TextStyle(color: t.textSecondary))
                      else
                        for (final item in recent)
                          Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: GlassCard(
                              padding: const EdgeInsets.all(10),
                              onTap: () => context.push(Routes.player, extra: item),
                              child: Row(
                                children: [
                                  LibraryThumbnail(item: item, size: 48),
                                  const SizedBox(width: 12),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(item.displayName, maxLines: 1, overflow: TextOverflow.ellipsis,
                                            style: const TextStyle(fontWeight: FontWeight.w600)),
                                        Text('${item.extension.toUpperCase()} • ${Formatters.bytes(item.sizeBytes)}',
                                            style: TextStyle(color: t.textSecondary, fontSize: 12)),
                                      ],
                                    ),
                                  ),
                                  Icon(platformIcon(item.platform), size: 18, color: platformTint(item.platform)),
                                ],
                              ),
                            ),
                          ),
                    ]),
                  ),
                ],
              ),
            ),
            const AdaptiveBannerSlot(),
          ],
        ),
      ),
    );
  }
}

class _CreditsChip extends StatelessWidget {
  const _CreditsChip({required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => Semantics(
        button: true,
        child: InkWell(
          borderRadius: BorderRadius.circular(30),
          onTap: () {
            HapticFeedback.selectionClick();
            onTap();
          },
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
            decoration: BoxDecoration(
              gradient: AppColors.brandGradient,
              borderRadius: BorderRadius.circular(30),
              boxShadow: [BoxShadow(color: AppColors.secondary.withValues(alpha: 0.3), blurRadius: 14)],
            ),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              const Icon(Icons.bolt_rounded, color: Colors.white, size: 18),
              const SizedBox(width: 4),
              AnimatedSwitcher(
                duration: const Duration(milliseconds: 300),
                transitionBuilder: (c, a) => ScaleTransition(scale: a, child: c),
                child: Text(label, key: ValueKey(label),
                    style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w700)),
              ),
            ]),
          ),
        ),
      );
}
