import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/theme/app_colors.dart';
import '../../core/ads/download_credit_service.dart';
import '../../core/errors/app_failure.dart';
import '../../core/media/conversion_engine.dart';
import '../../core/media/media_engine.dart';
import '../../core/media/media_source_adapter.dart';
import '../../core/security/file_name_sanitizer.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/localized_names.dart';
import '../../core/widgets/ui_kit.dart';
import '../../features/downloads/domain/download_manager.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/models/media_models.dart';
import '../../shared/providers/providers.dart';
import '../rewards/reward_flow.dart';

class _Analysis {
  const _Analysis(this.adapter, this.metadata, this.planner);
  final MediaSourceAdapter adapter;
  final MediaMetadata metadata;
  final ConversionPlanner planner;
}

final _analysisProvider = FutureProvider.autoDispose.family<_Analysis, String>((ref, url) async {
  final http = ref.read(httpClientProvider);
  final registry = ref.read(adapterRegistryProvider);
  final uri = http.validator.parse(url);
  final adapter = registry.detect(uri);
  if (adapter == null) throw const AppFailure(ErrorCode.unsupportedUrl);
  final source = await adapter.validateUrl(uri);
  final metadata = await adapter.fetchMetadata(source);
  final planner = await ref.read(conversionEngineProvider).planner();
  return _Analysis(adapter, metadata, planner);
});

class MediaPreviewScreen extends ConsumerWidget {
  const MediaPreviewScreen({super.key, required this.url});
  final String url;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final analysis = ref.watch(_analysisProvider(url));
    return Scaffold(
      appBar: AppBar(title: Text(l.previewTitle)),
      body: SafeArea(
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 300),
          child: analysis.when(
            loading: () => const _PreviewSkeleton(),
            error: (e, _) => EmptyState(
              icon: Icons.link_off_rounded,
              message: l.failureMessage(e),
              action: OutlinedButton.icon(
                onPressed: () => ref.invalidate(_analysisProvider(url)),
                icon: const Icon(Icons.refresh_rounded),
                label: Text(l.retry),
              ),
            ),
            data: (a) => _PreviewBody(analysis: a),
          ),
        ),
      ),
    );
  }
}

class _PreviewSkeleton extends StatelessWidget {
  const _PreviewSkeleton();

  @override
  Widget build(BuildContext context) => ListView(
        padding: const EdgeInsets.all(20),
        children: [
          const AspectRatio(aspectRatio: 16 / 9, child: Skeleton(radius: 22)),
          const SizedBox(height: 18),
          const Skeleton(height: 22, width: 260),
          const SizedBox(height: 10),
          const Skeleton(height: 14, width: 160),
          const SizedBox(height: 28),
          const Row(children: [
            Expanded(child: Skeleton(height: 40)),
            SizedBox(width: 10),
            Expanded(child: Skeleton(height: 40)),
          ]),
          const SizedBox(height: 18),
          const Skeleton(height: 54, radius: 18),
          const SizedBox(height: 16),
          Center(child: Text(context.l10n.previewAnalyzing)),
        ],
      );
}

class _PreviewBody extends ConsumerStatefulWidget {
  const _PreviewBody({required this.analysis});
  final _Analysis analysis;

  @override
  ConsumerState<_PreviewBody> createState() => _PreviewBodyState();
}

class _PreviewBodyState extends ConsumerState<_PreviewBody> {
  late MediaKind _target;
  MediaFormat? _format;
  MediaQuality? _quality;
  late final TextEditingController _name;
  bool _rightsConfirmed = false;
  bool _busy = false;

  MediaMetadata get _m => widget.analysis.metadata;
  ConversionPlanner get _planner => widget.analysis.planner;

  @override
  void initState() {
    super.initState();
    final settings = ref.read(settingsProvider);
    _name = TextEditingController(text: FileNameSanitizer.sanitizeBase(_m.title ?? 'media'));
    _target = _m.kind == MediaKind.video && settings.defaultMediaType == 'audio' ? MediaKind.audio : _m.kind;
    _selectDefaults();
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  List<MediaFormat> get _formats {
    final all = widget.analysis.adapter.getAvailableFormats(_m, _planner);
    return all.where((f) {
      if (f.isOriginal) return _m.kind == _target || _m.kind == MediaKind.image;
      return f.kind == _target;
    }).toList();
  }

  void _selectDefaults() {
    final s = ref.read(settingsProvider);
    final formats = _formats;
    if (formats.isEmpty) {
      _format = null;
      _quality = null;
      return;
    }
    final preferred = _target == MediaKind.audio ? s.defaultAudioFormat : s.defaultVideoFormat;
    _format = formats.where((f) => f.id == preferred).firstOrNull ?? formats.first;
    final qualities = widget.analysis.adapter.getAvailableQualities(_m, _format!, _planner);
    final prefQ = _target == MediaKind.audio ? '${s.defaultAudioBitrate}k' : (s.defaultVideoHeight == null ? 'original' : '${s.defaultVideoHeight}p');
    _quality = qualities.where((q) => q.id == prefQ).firstOrNull ?? qualities.firstOrNull;
  }

  ConversionOptions? _options() {
    final f = _format;
    if (f == null || f.isOriginal) return null;
    final out = OutputFormat.tryParse(f.id)!;
    final q = _quality;
    return ConversionOptions(
      format: out,
      audioBitrateKbps: q?.audioBitrateKbps,
      keepSourceQuality: q?.id == 'source',
      videoHeight: q?.videoHeight,
      title: _m.title,
      artist: _m.author,
    );
  }

  int? _estimatedSize() {
    final o = _options();
    if (o == null) return _m.sizeBytes;
    final probe = MediaProbe(
      duration: _m.duration,
      width: _m.width,
      height: _m.height,
      hasAudio: true,
      hasVideo: _m.kind == MediaKind.video,
      audioBitrateKbps: _m.audioBitrateKbps,
    );
    return _planner.estimateSize(o, probe);
  }

  Future<void> _download() async {
    if (_busy) return;
    setState(() => _busy = true);
    final l = context.l10n;
    try {
      final o = _options();
      final r = await ref.read(downloadManagerProvider).enqueueDownload(
            metadata: _m,
            fileBaseName: _name.text.trim().isEmpty ? (_m.title ?? 'media') : _name.text.trim(),
            formatId: _format?.id ?? 'original',
            options: o,
          );
      if (!mounted) return;
      showSnack(context, r.status == EnqueueStatus.queued ? l.previewQueued : l.previewWaitingForCredit);
      context.go(Routes.downloads);
    } catch (e) {
      if (mounted) showSnack(context, l.failureMessage(e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _importOfficial() async {
    final res = await FilePicker.pickFiles(type: FileType.media);
    final paths = res.map((f) => f.path).whereType<String>().toList();
    if (paths.isEmpty || !mounted) return;
    ref.read(pendingImportsProvider.notifier).add(paths);
    context.go(Routes.convert);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = BrandTokens.of(context);
    final credits = ref.watch(creditsProvider).value;
    final allowed = _m.permission.isAllowed;
    final needsRights = _m.source.platform == SourcePlatform.direct;
    final o = _options();
    final size = _estimatedSize();

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 28),
      children: [
        _Header(metadata: _m),
        const SizedBox(height: 18),
        if (!allowed)
          _RestrictedCard(metadata: _m, onImport: _importOfficial)
        else ...[
          if (_m.kind == MediaKind.video) ...[
            Text(l.previewType, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            SegmentedButton<MediaKind>(
              segments: [
                ButtonSegment(value: MediaKind.video, icon: const Icon(Icons.movie_rounded), label: Text(l.previewTypeVideo)),
                ButtonSegment(value: MediaKind.audio, icon: const Icon(Icons.graphic_eq_rounded), label: Text(l.previewTypeAudio)),
              ],
              selected: {_target},
              onSelectionChanged: (s) => setState(() {
                _target = s.first;
                _selectDefaults();
              }),
            ),
            const SizedBox(height: 16),
          ],
          if (_m.kind == MediaKind.image)
            Text(l.previewImageNoConversion, style: TextStyle(color: t.textSecondary))
          else if (!_planner.caps.available)
            Text(l.previewNoConversionEngine, style: TextStyle(color: t.textSecondary)),
          if (_formats.length > 1) ...[
            Text(l.previewFormat, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final f in _formats)
                ChoiceChip(
                  label: Text(f.isOriginal ? l.previewOriginal(f.extension.toUpperCase()) : f.extension.toUpperCase()),
                  selected: _format == f,
                  onSelected: (_) => setState(() {
                    _format = f;
                    final qs = widget.analysis.adapter.getAvailableQualities(_m, f, _planner);
                    _quality = qs.contains(_quality) ? _quality : qs.firstOrNull;
                  }),
                ),
            ]),
            const SizedBox(height: 16),
          ],
          if (_format != null && !_format!.isOriginal) ...[
            Text(l.previewQuality, style: Theme.of(context).textTheme.titleSmall),
            const SizedBox(height: 8),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final q in widget.analysis.adapter.getAvailableQualities(_m, _format!, _planner))
                ChoiceChip(label: Text(qualityLabel(l, q)), selected: _quality == q, onSelected: (_) => setState(() => _quality = q)),
            ]),
            if (o != null &&
                _planner.isUpsampling(o, MediaProbe(audioBitrateKbps: _m.audioBitrateKbps, hasAudio: true)))
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: InfoPill(icon: Icons.info_outline_rounded, color: t.warning, label: l.upsampleWarning),
              ),
            const SizedBox(height: 16),
          ],
          TextField(
            controller: _name,
            decoration: InputDecoration(
              labelText: l.previewFileName,
              prefixIcon: const Icon(Icons.drive_file_rename_outline_rounded),
              suffixText: '.${_format?.extension ?? ''}',
            ),
          ),
          const SizedBox(height: 10),
          if (size != null)
            Text(l.previewEstimatedSize('~${Formatters.bytes(size)}'), style: TextStyle(color: t.textSecondary)),
          if (needsRights)
            CheckboxListTile(
              contentPadding: EdgeInsets.zero,
              value: _rightsConfirmed,
              onChanged: (v) => setState(() => _rightsConfirmed = v ?? false),
              title: Text(l.previewRightsConfirm, style: const TextStyle(fontSize: 14)),
              controlAffinity: ListTileControlAffinity.leading,
            ),
          const SizedBox(height: 8),
          _CostInfo(credits: credits),
          const SizedBox(height: 14),
          if (credits == null || credits.canDownload)
            GradientButton(
              label: l.previewDownload,
              icon: Icons.download_rounded,
              busy: _busy,
              onPressed: (needsRights && !_rightsConfirmed) || credits == null ? null : _download,
            )
          else ...[
            GradientButton(
              label: l.previewUnlock,
              icon: Icons.play_circle_fill_rounded,
              onPressed: (needsRights && !_rightsConfirmed) ? null : () => runRewardFlow(context, ref),
            ),
            const SizedBox(height: 8),
            TextButton(
              onPressed: (needsRights && !_rightsConfirmed) || _busy ? null : _download,
              child: Text(l.previewWaitingForCredit, textAlign: TextAlign.center),
            ),
          ],
        ],
      ],
    );
  }
}

String qualityLabel(AppLocalizations l, MediaQuality q) {
  if (q.lossless) return l.qualityLossless;
  if (q.id == 'source') return l.qualitySource;
  if (q.isOriginal) return l.qualityOriginal;
  if (q.audioBitrateKbps != null) return l.qualityKbps(q.audioBitrateKbps!);
  if (q.videoHeight != null) return l.qualityHeight(q.videoHeight!);
  return q.id;
}

class _Header extends StatelessWidget {
  const _Header({required this.metadata});
  final MediaMetadata metadata;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = BrandTokens.of(context);
    final m = metadata;
    final p = m.source.platform;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        ClipRRect(
          borderRadius: BorderRadius.circular(22),
          child: AspectRatio(
            aspectRatio: 16 / 9,
            child: Container(
              decoration: const BoxDecoration(gradient: AppColors.softGradient),
              child: m.thumbnailUrl == null
                  ? Icon(kindIcon(m.kind), size: 56, color: AppColors.accent)
                  : Image.network(
                      m.thumbnailUrl.toString(),
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Icon(kindIcon(m.kind), size: 56, color: AppColors.accent),
                      loadingBuilder: (_, child, progress) => progress == null ? child : const Skeleton(radius: 0),
                    ),
            ),
          ),
        ),
        const SizedBox(height: 14),
        Wrap(spacing: 8, runSpacing: 6, children: [
          InfoPill(icon: platformIcon(p), color: platformTint(p), label: l.platformName(p)),
          InfoPill(label: l.contentTypeName(m.source.contentType)),
          if (m.duration != null) InfoPill(icon: Icons.schedule_rounded, label: Formatters.duration(m.duration)),
          if (m.sizeBytes != null) InfoPill(icon: Icons.sd_storage_rounded, label: Formatters.bytes(m.sizeBytes)),
          if (m.height != null && m.width != null) InfoPill(label: '${m.width}×${m.height}'),
        ]),
        const SizedBox(height: 12),
        if (m.title != null)
          Text(m.title!, maxLines: 3, overflow: TextOverflow.ellipsis, style: Theme.of(context).textTheme.titleLarge),
        if (m.author != null) ...[
          const SizedBox(height: 4),
          Text('${l.previewAuthor}: ${m.author}', style: TextStyle(color: t.textSecondary)),
        ],
      ],
    );
  }
}

class _RestrictedCard extends ConsumerWidget {
  const _RestrictedCard({required this.metadata, required this.onImport});
  final MediaMetadata metadata;
  final VoidCallback onImport;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = BrandTokens.of(context);
    final perm = metadata.permission;
    final platform = metadata.source.platform;
    final reason = switch (perm.reason) {
      PermissionReason.privateOrLogin => l.restrictedPrivate,
      PermissionReason.removed => l.restrictedRemoved,
      PermissionReason.unsupportedContent => l.restrictedUnsupportedContent,
      _ => l.restrictedTerms(l.platformName(platform)),
    };
    final hint = l.officialHint(platform);
    return GlassCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(children: [
            Icon(Icons.gpp_maybe_rounded, color: t.warning),
            const SizedBox(width: 10),
            Expanded(child: Text(l.previewRestrictedTitle, style: Theme.of(context).textTheme.titleMedium)),
          ]),
          const SizedBox(height: 10),
          Text(reason, style: const TextStyle(height: 1.4)),
          if (perm.canImportOfficialFile && hint.isNotEmpty) ...[
            const SizedBox(height: 10),
            Text(hint, style: TextStyle(color: t.textSecondary, height: 1.4)),
          ],
          const SizedBox(height: 16),
          if (perm.canImportOfficialFile)
            GradientButton(label: l.previewImportFile, icon: Icons.file_open_rounded, onPressed: onImport),
          if (perm.openInAppUri != null) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => ref.read(platformBridgeProvider).openUrl(perm.openInAppUri.toString()),
              icon: const Icon(Icons.open_in_new_rounded),
              label: Text(l.previewOpenInApp),
            ),
          ],
        ],
      ),
    );
  }
}

class _CostInfo extends StatelessWidget {
  const _CostInfo({required this.credits});
  final CreditSnapshot? credits;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final c = credits;
    if (c == null) return const SizedBox.shrink();
    final String text;
    final Color color;
    if (c.freeRemainingToday > 0) {
      text = l.previewCostFree;
      color = BrandTokens.of(context).success;
    } else if (c.canDownload) {
      text = l.previewCost(c.creditsPerDownload);
      color = AppColors.accent;
    } else {
      text = l.previewNoCredits;
      color = BrandTokens.of(context).warning;
    }
    return Row(children: [
      Icon(Icons.bolt_rounded, color: color, size: 20),
      const SizedBox(width: 8),
      Expanded(child: Text(text, style: TextStyle(color: color, fontWeight: FontWeight.w600))),
    ]);
  }
}
