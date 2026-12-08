import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../app/theme/app_colors.dart';
import '../../../core/utils/localized_names.dart';
import '../../../shared/models/library_item.dart';
import '../../../shared/models/media_models.dart';
import '../../../shared/providers/providers.dart';

/// Thumbnails are generated natively (MediaStore / ThumbnailUtils) and kept
/// in a small in-memory LRU cache.
final _thumbCache = <String, Uint8List?>{};

final thumbnailProvider = FutureProvider.family<Uint8List?, String>((ref, uri) async {
  if (_thumbCache.containsKey(uri)) return _thumbCache[uri];
  final bytes = await ref.read(platformBridgeProvider).thumbnail(uri, size: 320);
  if (_thumbCache.length > 150) _thumbCache.remove(_thumbCache.keys.first);
  return _thumbCache[uri] = bytes;
});

class LibraryThumbnail extends ConsumerWidget {
  const LibraryThumbnail({super.key, required this.item, this.size, this.radius = 14});
  final LibraryItem item;
  final double? size;
  final double radius;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final fallback = Container(
      decoration: const BoxDecoration(gradient: AppColors.softGradient),
      child: Center(child: Icon(kindIcon(item.kind), color: AppColors.accent, size: (size ?? 64) * 0.45)),
    );
    final thumb = item.kind == MediaKind.audio ? null : ref.watch(thumbnailProvider(item.uri)).value;
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: SizedBox(
        width: size,
        height: size,
        child: thumb == null
            ? fallback
            : Stack(fit: StackFit.expand, children: [
                Image.memory(thumb, fit: BoxFit.cover, gaplessPlayback: true),
                if (item.kind == MediaKind.video)
                  const Center(child: Icon(Icons.play_circle_fill_rounded, color: Colors.white70)),
              ]),
      ),
    );
  }
}
