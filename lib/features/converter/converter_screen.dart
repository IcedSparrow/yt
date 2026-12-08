import 'dart:io';

import 'package:file_picker/file_picker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/theme/app_colors.dart';
import '../../core/media/conversion_engine.dart';
import '../../core/media/media_engine.dart';
import '../../core/security/file_name_sanitizer.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/localized_names.dart';
import '../../core/widgets/adaptive_banner.dart';
import '../../core/widgets/ui_kit.dart';
import '../../l10n/generated/app_localizations.dart';
import '../../shared/models/media_models.dart';
import '../../shared/providers/providers.dart';

class _Input {
  _Input(this.path) : name = path.split('/').last;
  final String path;
  final String name;
  MediaProbe? probe;
  bool probing = true;

  MediaKind get kind => probe == null
      ? MediaKind.unknown
      : (probe!.hasVideo ? MediaKind.video : (probe!.hasAudio ? MediaKind.audio : MediaKind.unknown));
}

class ConverterScreen extends ConsumerStatefulWidget {
  const ConverterScreen({super.key});

  @override
  ConsumerState<ConverterScreen> createState() => _ConverterScreenState();
}

class _ConverterScreenState extends ConsumerState<ConverterScreen> {
  final List<_Input> _inputs = [];
  MediaKind _target = MediaKind.audio;
  OutputFormat? _format;
  int? _bitrate = 192;
  bool _keepSource = false;
  int? _height;
  VideoCodec? _codec;
  CompressionLevel _compression = CompressionLevel.balanced;
  final _trimStart = TextEditingController();
  final _trimEnd = TextEditingController();
  final _title = TextEditingController();
  final _artist = TextEditingController();
  final _album = TextEditingController();
  final _fileName = TextEditingController();
  bool _busy = false;

  static const _extensions = [
    'mp4', 'm4v', 'mov', 'webm', 'mkv', '3gp', 'avi', 'mp3', 'm4a', 'aac', 'wav', 'flac', 'ogg', 'opus', 'amr',
  ];

  @override
  void initState() {
    super.initState();
    final s = ref.read(settingsProvider);
    _bitrate = s.defaultAudioBitrate;
    _height = s.defaultVideoHeight;
  }

  @override
  void dispose() {
    for (final c in [_trimStart, _trimEnd, _title, _artist, _album, _fileName]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _addPaths(List<String> paths) async {
    final engine = ref.read(conversionEngineProvider);
    final added = [for (final p in paths) _Input(p)];
    setState(() => _inputs.addAll(added));
    for (final i in added) {
      i.probe = await engine.probe(i.path);
      i.probing = false;
      if (mounted) setState(_normalise);
    }
    if (_inputs.length == 1 && _fileName.text.isEmpty) {
      _fileName.text = FileNameSanitizer.split(_inputs.first.name).$1;
    }
  }

  Future<void> _pick() async {
    final res = await FilePicker.pickFiles(type: FileType.custom, allowedExtensions: _extensions);
    final paths = res.map((f) => f.path).whereType<String>().toList();
    if (paths.isNotEmpty) await _addPaths(paths);
  }

  /// Keeps selections valid for the current inputs and engine.
  void _normalise() {
    final caps = ref.read(engineCapabilitiesProvider).value ?? EngineCapabilities.none;
    final allVideo = _inputs.isNotEmpty && _inputs.every((i) => i.kind == MediaKind.video);
    if (!allVideo) _target = MediaKind.audio;
    final formats = _target == MediaKind.audio ? caps.audioOutputs : caps.videoOutputs;
    if (!formats.contains(_format)) {
      final s = ref.read(settingsProvider);
      final pref = OutputFormat.tryParse(_target == MediaKind.audio ? s.defaultAudioFormat : s.defaultVideoFormat);
      _format = formats.contains(pref) ? pref : formats.firstOrNull;
    }
    if (_format != null && !_format!.isAudio) {
      final codecs = caps.codecsFor(_format!);
      if (!codecs.contains(_codec)) _codec = codecs.firstOrNull;
      final heights = ConversionPlanner(caps).heightsForSource(_minProbe());
      if (_height != null && !heights.contains(_height)) _height = null;
    }
  }

  /// The smallest input decides the max resolution offered.
  MediaProbe? _minProbe() {
    MediaProbe? min;
    for (final i in _inputs) {
      final s = i.probe?.shortSide;
      if (s == null) continue;
      if (min == null || s < min.shortSide!) min = i.probe;
    }
    return min;
  }

  ConversionOptions? _options(AppLocalizations l) {
    final f = _format;
    if (f == null) return null;
    final start = _trimStart.text.trim().isEmpty ? null : Formatters.parseClock(_trimStart.text);
    final end = _trimEnd.text.trim().isEmpty ? null : Formatters.parseClock(_trimEnd.text);
    return ConversionOptions(
      format: f,
      audioBitrateKbps: f.isAudio && !f.isLossless && !_keepSource ? _bitrate : null,
      keepSourceQuality: _keepSource,
      videoHeight: f.isAudio ? null : _height,
      videoCodec: f.isAudio ? null : _codec,
      compression: _compression,
      trimStart: start,
      trimEnd: end,
      title: _title.text,
      artist: _artist.text,
      album: _album.text,
    );
  }

  bool _trimValid() {
    final s = _trimStart.text.trim(), e = _trimEnd.text.trim();
    final start = s.isEmpty ? Duration.zero : Formatters.parseClock(s);
    final end = e.isEmpty ? null : Formatters.parseClock(e);
    if ((s.isNotEmpty && start == null) || (e.isNotEmpty && end == null)) return false;
    if (end != null && end <= start!) return false;
    return true;
  }

  Future<void> _start() async {
    final l = context.l10n;
    final o = _options(l);
    if (o == null || _busy) return;
    if (!_trimValid()) {
      showSnack(context, l.invalidTime);
      return;
    }
    setState(() => _busy = true);
    final manager = ref.read(downloadManagerProvider);
    var count = 0;
    for (final i in _inputs) {
      if (o.format.isAudio && i.probe != null && !i.probe!.hasAudio) continue;
      final base = _inputs.length == 1 && _fileName.text.trim().isNotEmpty
          ? _fileName.text.trim()
          : FileNameSanitizer.split(i.name).$1;
      await manager.enqueueConversion(
        inputPath: i.path,
        title: i.name,
        fileBaseName: base,
        sourceKind: i.kind,
        options: o,
      );
      count++;
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _inputs.clear();
      _fileName.clear();
    });
    showSnack(context, l.converterQueued(count));
    context.go(Routes.downloads);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = BrandTokens.of(context);
    final pending = ref.watch(pendingImportsProvider);
    if (pending.isNotEmpty) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final paths = ref.read(pendingImportsProvider.notifier).take();
        if (paths.isNotEmpty) _addPaths(paths);
      });
    }
    final capsAsync = ref.watch(engineCapabilitiesProvider);
    final caps = capsAsync.value ?? EngineCapabilities.none;
    final planner = ConversionPlanner(caps);
    final tall = MediaQuery.sizeOf(context).height > 700;

    Widget body;
    if (capsAsync.isLoading) {
      body = const Center(child: CircularProgressIndicator());
    } else if (!caps.available) {
      body = EmptyState(icon: Icons.block_rounded, message: l.converterEngineUnavailable);
    } else if (_inputs.isEmpty) {
      body = EmptyState(
        icon: Icons.library_music_rounded,
        message: l.converterEmpty,
        action: GradientButton(label: l.converterPick, icon: Icons.folder_open_rounded, expand: false, onPressed: _pick),
      );
    } else {
      final allVideo = _inputs.every((i) => i.kind == MediaKind.video);
      final formats = _target == MediaKind.audio ? caps.audioOutputs : caps.videoOutputs;
      final o = _options(l);
      final single = _inputs.length == 1 ? _inputs.first : null;
      final estimate = (single != null && o != null) ? planner.estimateSize(o, single.probe) : null;
      body = ListView(
        padding: const EdgeInsets.fromLTRB(16, 0, 16, 24),
        children: [
          for (final i in _inputs)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: GlassCard(
                padding: const EdgeInsets.all(12),
                child: Row(children: [
                  Icon(kindIcon(i.kind)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                      Text(i.name, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontWeight: FontWeight.w600)),
                      Text(
                        i.probing
                            ? l.converterAnalyzing
                            : [
                                l.kindName(i.kind),
                                if (i.probe?.duration != null) Formatters.duration(i.probe!.duration),
                                if (i.probe?.displayHeight != null) '${i.probe!.displayWidth}×${i.probe!.displayHeight}',
                                Formatters.bytes(File(i.path).existsSync() ? File(i.path).lengthSync() : null),
                              ].join(' • '),
                        style: TextStyle(color: t.textSecondary, fontSize: 12),
                      ),
                    ]),
                  ),
                  IconButton(
                    tooltip: l.delete,
                    onPressed: () => setState(() {
                      _inputs.remove(i);
                      _normalise();
                    }),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ]),
              ),
            ),
          Align(
            alignment: Alignment.centerLeft,
            child: TextButton.icon(onPressed: _pick, icon: const Icon(Icons.add_rounded), label: Text(l.converterAddMore)),
          ),
          if (_inputs.length > 1) Text(l.converterBatchNote, style: TextStyle(color: t.textSecondary, fontSize: 12)),
          SectionHeader(l.converterOutput),
          if (allVideo)
            SegmentedButton<MediaKind>(
              segments: [
                ButtonSegment(value: MediaKind.audio, icon: const Icon(Icons.graphic_eq_rounded), label: Text(l.kindAudio)),
                ButtonSegment(value: MediaKind.video, icon: const Icon(Icons.movie_rounded), label: Text(l.kindVideo)),
              ],
              selected: {_target},
              onSelectionChanged: (s) => setState(() {
                _target = s.first;
                _format = null;
                _normalise();
              }),
            ),
          const SizedBox(height: 12),
          Wrap(spacing: 8, runSpacing: 8, children: [
            for (final f in formats)
              ChoiceChip(
                label: Text(f.extension.toUpperCase()),
                selected: _format == f,
                onSelected: (_) => setState(() {
                  _format = f;
                  _normalise();
                }),
              ),
          ]),
          if (_format != null && _format!.isAudio && !_format!.isLossless) ...[
            const SizedBox(height: 14),
            Wrap(spacing: 8, runSpacing: 8, children: [
              ChoiceChip(label: Text(l.qualitySource), selected: _keepSource, onSelected: (_) => setState(() => _keepSource = true)),
              for (final b in kAudioBitrates)
                ChoiceChip(
                  label: Text(l.qualityKbps(b)),
                  selected: !_keepSource && _bitrate == b,
                  onSelected: (_) => setState(() {
                    _keepSource = false;
                    _bitrate = b;
                  }),
                ),
            ]),
            if (single != null && o != null && planner.isUpsampling(o, single.probe))
              Padding(
                padding: const EdgeInsets.only(top: 10),
                child: InfoPill(icon: Icons.info_outline_rounded, color: t.warning, label: l.upsampleWarning),
              ),
          ],
          if (_format != null && _format!.isLossless) ...[
            const SizedBox(height: 10),
            InfoPill(icon: Icons.high_quality_rounded, label: l.qualityLossless),
          ],
          if (_format != null && !_format!.isAudio) ...[
            SectionHeader(l.converterResolution),
            Wrap(spacing: 8, runSpacing: 8, children: [
              ChoiceChip(label: Text(l.qualityOriginal), selected: _height == null, onSelected: (_) => setState(() => _height = null)),
              for (final h in planner.heightsForSource(_minProbe()))
                ChoiceChip(label: Text(l.qualityHeight(h)), selected: _height == h, onSelected: (_) => setState(() => _height = h)),
            ]),
            SectionHeader(l.converterCodec),
            Wrap(spacing: 8, runSpacing: 8, children: [
              for (final c in caps.codecsFor(_format!))
                ChoiceChip(label: Text(_codecName(c)), selected: _codec == c, onSelected: (_) => setState(() => _codec = c)),
            ]),
            SectionHeader(l.converterCompression),
            SegmentedButton<CompressionLevel>(
              showSelectedIcon: false,
              segments: [
                ButtonSegment(value: CompressionLevel.high, label: Text(l.compressionHigh)),
                ButtonSegment(value: CompressionLevel.balanced, label: Text(l.compressionBalanced)),
                ButtonSegment(value: CompressionLevel.small, label: Text(l.compressionSmall)),
              ],
              selected: {_compression},
              onSelectionChanged: (s) => setState(() => _compression = s.first),
            ),
          ],
          SectionHeader(l.converterTrim),
          Row(children: [
            Expanded(
              child: TextField(
                controller: _trimStart,
                keyboardType: TextInputType.datetime,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(labelText: l.trimStart, hintText: l.trimHint),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: TextField(
                controller: _trimEnd,
                keyboardType: TextInputType.datetime,
                onChanged: (_) => setState(() {}),
                decoration: InputDecoration(labelText: l.trimEnd, hintText: l.trimHint),
              ),
            ),
          ]),
          if (!_trimValid())
            Padding(
              padding: const EdgeInsets.only(top: 6),
              child: Text(l.invalidTime, style: TextStyle(color: Theme.of(context).colorScheme.error)),
            ),
          if (single != null) ...[
            SectionHeader(l.previewFileName),
            TextField(
              controller: _fileName,
              decoration: InputDecoration(suffixText: '.${_format?.extension ?? ''}'),
            ),
          ],
          if (_format?.isAudio ?? false)
            ExpansionTile(
              tilePadding: EdgeInsets.zero,
              title: Text(l.converterMetadata, style: Theme.of(context).textTheme.titleMedium),
              children: [
                TextField(controller: _title, decoration: InputDecoration(labelText: l.metaTitle)),
                const SizedBox(height: 8),
                TextField(controller: _artist, decoration: InputDecoration(labelText: l.metaArtist)),
                const SizedBox(height: 8),
                TextField(controller: _album, decoration: InputDecoration(labelText: l.metaAlbum)),
              ],
            ),
          const SizedBox(height: 16),
          if (estimate != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: Text(l.previewEstimatedSize('~${Formatters.bytes(estimate)}'), style: TextStyle(color: t.textSecondary)),
            ),
          GradientButton(
            label: l.converterStart(_inputs.length),
            icon: Icons.auto_fix_high_rounded,
            busy: _busy,
            onPressed: _format == null || _inputs.any((i) => i.probing) || !_trimValid() ? null : _start,
          ),
        ],
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.converterTitle),
          Text(l.converterSubtitle, style: TextStyle(fontSize: 12, color: t.textSecondary, fontWeight: FontWeight.w400)),
        ]),
      ),
      body: Column(children: [
        Expanded(child: body),
        if (tall) const AdaptiveBannerSlot(),
      ]),
    );
  }

  static String _codecName(VideoCodec c) => switch (c) {
        VideoCodec.h264 => 'H.264',
        VideoCodec.hevc => 'H.265 / HEVC',
        VideoCodec.vp9 => 'VP9',
        VideoCodec.vp8 => 'VP8',
        VideoCodec.mpeg4 => 'MPEG-4',
      };
}
