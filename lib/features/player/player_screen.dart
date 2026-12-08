import 'dart:async';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:just_audio/just_audio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:video_player/video_player.dart';

import '../../app/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/localized_names.dart';
import '../../core/widgets/ui_kit.dart';
import '../../shared/models/library_item.dart';
import '../../shared/models/media_models.dart';
import '../../shared/providers/providers.dart';

/// Preview / playback of a library file (video, audio or image).
class PlayerScreen extends ConsumerWidget {
  const PlayerScreen({super.key, required this.item});
  final LibraryItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final child = switch (item.kind) {
      MediaKind.video => _VideoView(item: item),
      MediaKind.audio => _AudioView(item: item),
      MediaKind.image => _ImageView(item: item),
      MediaKind.unknown => EmptyState(icon: Icons.insert_drive_file_rounded, message: context.l10n.playerError),
    };
    return Scaffold(
      appBar: AppBar(
        title: Text(item.displayName, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(
            tooltip: context.l10n.share,
            icon: const Icon(Icons.share_rounded),
            onPressed: () => ref.read(platformBridgeProvider).shareUris([item.uri], item.mimeType),
          ),
        ],
      ),
      body: SafeArea(child: child),
    );
  }
}

Uri _uri(String s) => Uri.parse(s);

class _VideoView extends StatefulWidget {
  const _VideoView({required this.item});
  final LibraryItem item;

  @override
  State<_VideoView> createState() => _VideoViewState();
}

class _VideoViewState extends State<_VideoView> {
  late final VideoPlayerController _c;
  bool _error = false;

  @override
  void initState() {
    super.initState();
    final u = _uri(widget.item.uri);
    _c = u.scheme == 'content' ? VideoPlayerController.contentUri(u) : VideoPlayerController.networkUrl(u);
    _c.initialize().then((_) {
      if (mounted) setState(() {});
      _c.play();
    }).catchError((Object _) {
      if (mounted) setState(() => _error = true);
    });
    _c.addListener(_tick);
  }

  void _tick() {
    if (mounted) setState(() {});
  }

  @override
  void dispose() {
    _c.removeListener(_tick);
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_error || _c.value.hasError) {
      return EmptyState(icon: Icons.error_outline_rounded, message: context.l10n.playerError);
    }
    if (!_c.value.isInitialized) return const Center(child: CircularProgressIndicator());
    final v = _c.value;
    return Column(children: [
      Expanded(child: Center(child: AspectRatio(aspectRatio: v.aspectRatio, child: VideoPlayer(_c)))),
      _Controls(
        playing: v.isPlaying,
        position: v.position,
        duration: v.duration,
        onToggle: () => v.isPlaying ? _c.pause() : _c.play(),
        onSeek: (d) => _c.seekTo(d),
      ),
    ]);
  }
}

class _AudioView extends StatefulWidget {
  const _AudioView({required this.item});
  final LibraryItem item;

  @override
  State<_AudioView> createState() => _AudioViewState();
}

class _AudioViewState extends State<_AudioView> {
  final _player = AudioPlayer();
  bool _error = false;
  final List<StreamSubscription<Object?>> _subs = [];

  @override
  void initState() {
    super.initState();
    _subs.add(_player.positionStream.listen((_) => mounted ? setState(() {}) : null));
    _subs.add(_player.playerStateStream.listen((_) => mounted ? setState(() {}) : null));
    _player.setAudioSource(AudioSource.uri(_uri(widget.item.uri))).then((_) => _player.play()).catchError((Object _) {
      if (mounted) setState(() => _error = true);
    });
  }

  @override
  void dispose() {
    for (final s in _subs) {
      s.cancel();
    }
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_error) return EmptyState(icon: Icons.error_outline_rounded, message: context.l10n.playerError);
    return Column(children: [
      Expanded(
        child: Center(
          child: Container(
            width: 220,
            height: 220,
            decoration: BoxDecoration(
              gradient: AppColors.brandGradient,
              borderRadius: BorderRadius.circular(48),
              boxShadow: [BoxShadow(color: AppColors.primary.withValues(alpha: 0.4), blurRadius: 50)],
            ),
            child: AnimatedScale(
              scale: _player.playing ? 1.08 : 1,
              duration: const Duration(milliseconds: 400),
              child: const Icon(Icons.graphic_eq_rounded, size: 110, color: Colors.white),
            ),
          ),
        ),
      ),
      _Controls(
        playing: _player.playing,
        position: _player.position,
        duration: _player.duration ?? Duration.zero,
        onToggle: () => _player.playing ? _player.pause() : _player.play(),
        onSeek: _player.seek,
      ),
    ]);
  }
}

class _ImageView extends ConsumerWidget {
  const _ImageView({required this.item});
  final LibraryItem item;

  @override
  Widget build(BuildContext context, WidgetRef ref) => FutureBuilder<Uint8List?>(
        future: ref.read(platformBridgeProvider).thumbnail(item.uri, size: 2048),
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) return const Center(child: CircularProgressIndicator());
          final bytes = snap.data;
          if (bytes == null) return EmptyState(icon: Icons.broken_image_rounded, message: context.l10n.playerError);
          return InteractiveViewer(child: Center(child: Image.memory(bytes)));
        },
      );
}

class _Controls extends StatelessWidget {
  const _Controls({
    required this.playing,
    required this.position,
    required this.duration,
    required this.onToggle,
    required this.onSeek,
  });

  final bool playing;
  final Duration position;
  final Duration duration;
  final VoidCallback onToggle;
  final ValueChanged<Duration> onSeek;

  @override
  Widget build(BuildContext context) {
    final max = duration.inMilliseconds.toDouble();
    final pos = position.inMilliseconds.clamp(0, duration.inMilliseconds).toDouble();
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 20),
      child: Column(children: [
        Slider(value: max <= 0 ? 0 : pos, max: max <= 0 ? 1 : max, onChanged: max <= 0 ? null : (v) => onSeek(Duration(milliseconds: v.round()))),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12),
          child: Row(children: [
            Text(Formatters.duration(position)),
            const Spacer(),
            Text(Formatters.duration(duration)),
          ]),
        ),
        const SizedBox(height: 8),
        IconButton.filled(
          iconSize: 40,
          onPressed: onToggle,
          icon: Icon(playing ? Icons.pause_rounded : Icons.play_arrow_rounded),
        ),
      ]),
    );
  }
}
