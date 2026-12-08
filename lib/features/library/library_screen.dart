import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/theme/app_colors.dart';
import '../../core/security/file_name_sanitizer.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/localized_names.dart';
import '../../core/widgets/adaptive_banner.dart';
import '../../core/widgets/ui_kit.dart';
import '../../shared/models/library_item.dart';
import '../../shared/models/media_models.dart';
import '../../shared/providers/providers.dart';
import 'widgets/library_thumbnail.dart';

enum _Sort { newest, oldest, name, size }

class LibraryScreen extends ConsumerStatefulWidget {
  const LibraryScreen({super.key});

  @override
  ConsumerState<LibraryScreen> createState() => _LibraryScreenState();
}

class _LibraryScreenState extends ConsumerState<LibraryScreen> {
  final _search = TextEditingController();
  bool _grid = false;
  _Sort _sort = _Sort.newest;
  String? _format;
  SourcePlatform? _platform;
  final Set<int> _selected = {};

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  List<LibraryItem> _apply(List<LibraryItem> all) {
    final q = _search.text.trim().toLowerCase();
    final list = all.where((i) {
      if (q.isNotEmpty && !i.displayName.toLowerCase().contains(q)) return false;
      if (_format != null && i.extension != _format) return false;
      if (_platform != null && i.platform != _platform) return false;
      return true;
    }).toList();
    switch (_sort) {
      case _Sort.newest:
        list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
      case _Sort.oldest:
        list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
      case _Sort.name:
        list.sort((a, b) => a.displayName.toLowerCase().compareTo(b.displayName.toLowerCase()));
      case _Sort.size:
        list.sort((a, b) => b.sizeBytes.compareTo(a.sizeBytes));
    }
    return list;
  }

  void _toggle(LibraryItem i) {
    HapticFeedback.selectionClick();
    setState(() => _selected.contains(i.id) ? _selected.remove(i.id) : _selected.add(i.id));
  }

  Future<void> _delete(List<LibraryItem> items) async {
    final l = context.l10n;
    final ok = await showDialog<bool>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.libraryDeleteConfirm(items.length)),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(c, true), child: Text(l.delete)),
        ],
      ),
    );
    if (ok != true) return;
    final bridge = ref.read(platformBridgeProvider);
    final repo = ref.read(libraryRepositoryProvider);
    var failed = 0;
    for (final i in items) {
      final deleted = await bridge.deleteUri(i.uri);
      if (deleted || !await bridge.uriExists(i.uri)) {
        await repo.delete(i.id);
      } else {
        failed++;
      }
    }
    setState(_selected.clear);
    if (failed > 0 && mounted) showSnack(context, l.actionFailed);
  }

  Future<void> _rename(LibraryItem item) async {
    final l = context.l10n;
    final (base, ext) = FileNameSanitizer.split(item.displayName);
    final controller = TextEditingController(text: base);
    final name = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(l.libraryRenameTitle),
        content: TextField(controller: controller, autofocus: true, decoration: InputDecoration(suffixText: '.$ext')),
        actions: [
          TextButton(onPressed: () => Navigator.pop(c), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(c, controller.text), child: Text(l.save)),
        ],
      ),
    );
    controller.dispose();
    if (name == null || name.trim().isEmpty) return;
    final newName = FileNameSanitizer.build(name, ext);
    final result = await ref.read(platformBridgeProvider).renameUri(item.uri, newName);
    if (result == null) {
      if (mounted) showSnack(context, l.actionFailed);
      return;
    }
    await ref.read(libraryRepositoryProvider).rename(item.id, result.displayName, newUri: result.uri);
  }

  Future<void> _share(List<LibraryItem> items) async {
    final mimes = items.map((i) => i.mimeType).toSet();
    final mime = mimes.length == 1 ? mimes.first : '*/*';
    await ref.read(platformBridgeProvider).shareUris(items.map((i) => i.uri).toList(), mime);
  }

  void _info(LibraryItem item) {
    final l = context.l10n;
    final date = DateFormat.yMMMd(Localizations.localeOf(context).toString()).add_Hm().format(item.createdAt);
    showModalBottomSheet<void>(
      context: context,
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 20),
          child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
            Text(l.libraryInfo, style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            for (final (k, v) in [
              (l.infoName, item.displayName),
              (l.infoType, '${l.kindName(item.kind)} • ${item.mimeType}'),
              (l.infoSize, Formatters.bytes(item.sizeBytes)),
              if (item.durationMs != null) (l.infoDuration, Formatters.duration(Duration(milliseconds: item.durationMs!))),
              (l.infoDate, date),
              (l.infoSource, l.platformName(item.platform)),
              if (item.sourceUrl != null) ('URL', item.sourceUrl!),
              (l.infoLocation, item.uri),
            ])
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 6),
                child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                  SizedBox(width: 110, child: Text(k, style: TextStyle(color: BrandTokens.of(context).textSecondary))),
                  Expanded(child: SelectableText(v)),
                ]),
              ),
          ]),
        ),
      ),
    );
  }

  void _actions(LibraryItem item) {
    final l = context.l10n;
    showModalBottomSheet<void>(
      context: context,
      builder: (c) => SafeArea(
        child: Column(mainAxisSize: MainAxisSize.min, children: [
          ListTile(leading: const Icon(Icons.play_arrow_rounded), title: Text(l.open), onTap: () {
            Navigator.pop(c);
            context.push(Routes.player, extra: item);
          }),
          ListTile(leading: const Icon(Icons.share_rounded), title: Text(l.share), onTap: () {
            Navigator.pop(c);
            _share([item]);
          }),
          ListTile(leading: const Icon(Icons.drive_file_rename_outline_rounded), title: Text(l.rename), onTap: () {
            Navigator.pop(c);
            _rename(item);
          }),
          ListTile(leading: const Icon(Icons.info_outline_rounded), title: Text(l.libraryInfo), onTap: () {
            Navigator.pop(c);
            _info(item);
          }),
          ListTile(leading: const Icon(Icons.delete_outline_rounded), title: Text(l.delete), onTap: () {
            Navigator.pop(c);
            _delete([item]);
          }),
        ]),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final t = BrandTokens.of(context);
    final all = ref.watch(libraryProvider).value ?? const <LibraryItem>[];
    final items = _apply(all);
    final formats = all.map((i) => i.extension).where((e) => e.isNotEmpty).toSet().toList()..sort();
    final platforms = all.map((i) => i.platform).toSet().toList();
    final selecting = _selected.isNotEmpty;
    final selectedItems = all.where((i) => _selected.contains(i.id)).toList();

    return Scaffold(
      appBar: AppBar(
        leading: selecting ? IconButton(icon: const Icon(Icons.close_rounded), onPressed: () => setState(_selected.clear)) : null,
        title: Text(selecting ? l.librarySelected(_selected.length) : l.libraryTitle),
        actions: selecting
            ? [
                IconButton(tooltip: l.share, icon: const Icon(Icons.share_rounded), onPressed: () => _share(selectedItems)),
                IconButton(tooltip: l.delete, icon: const Icon(Icons.delete_outline_rounded), onPressed: () => _delete(selectedItems)),
              ]
            : [
                IconButton(
                  tooltip: _grid ? l.viewList : l.viewGrid,
                  icon: Icon(_grid ? Icons.view_list_rounded : Icons.grid_view_rounded),
                  onPressed: () => setState(() => _grid = !_grid),
                ),
                PopupMenuButton<_Sort>(
                  icon: const Icon(Icons.sort_rounded),
                  initialValue: _sort,
                  onSelected: (s) => setState(() => _sort = s),
                  itemBuilder: (_) => [
                    PopupMenuItem(value: _Sort.newest, child: Text(l.sortNewest)),
                    PopupMenuItem(value: _Sort.oldest, child: Text(l.sortOldest)),
                    PopupMenuItem(value: _Sort.name, child: Text(l.sortName)),
                    PopupMenuItem(value: _Sort.size, child: Text(l.sortSize)),
                  ],
                ),
              ],
      ),
      body: Column(children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
          child: TextField(
            controller: _search,
            onChanged: (_) => setState(() {}),
            decoration: InputDecoration(hintText: l.librarySearch, prefixIcon: const Icon(Icons.search_rounded)),
          ),
        ),
        if (all.isNotEmpty)
          SizedBox(
            height: 44,
            child: ListView(scrollDirection: Axis.horizontal, padding: const EdgeInsets.symmetric(horizontal: 16), children: [
              ChoiceChip(
                label: Text(l.filterAll),
                selected: _format == null && _platform == null,
                onSelected: (_) => setState(() {
                  _format = null;
                  _platform = null;
                }),
              ),
              const SizedBox(width: 8),
              for (final f in formats) ...[
                ChoiceChip(
                  label: Text(f.toUpperCase()),
                  selected: _format == f,
                  onSelected: (s) => setState(() => _format = s ? f : null),
                ),
                const SizedBox(width: 8),
              ],
              for (final p in platforms) ...[
                ChoiceChip(
                  avatar: Icon(platformIcon(p), size: 16, color: platformTint(p)),
                  label: Text(l.platformName(p)),
                  selected: _platform == p,
                  onSelected: (s) => setState(() => _platform = s ? p : null),
                ),
                const SizedBox(width: 8),
              ],
            ]),
          ),
        Expanded(
          child: items.isEmpty
              ? EmptyState(icon: Icons.video_library_rounded, message: l.libraryEmpty)
              : _grid
                  ? GridView.builder(
                      padding: const EdgeInsets.all(16),
                      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
                          maxCrossAxisExtent: 180, mainAxisSpacing: 12, crossAxisSpacing: 12, childAspectRatio: 0.82),
                      itemCount: items.length,
                      itemBuilder: (_, i) {
                        final item = items[i];
                        final sel = _selected.contains(item.id);
                        return GestureDetector(
                          onLongPress: () => _toggle(item),
                          onTap: () => selecting ? _toggle(item) : context.push(Routes.player, extra: item),
                          child: AnimatedScale(
                            scale: sel ? 0.94 : 1,
                            duration: const Duration(milliseconds: 150),
                            child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                              Expanded(
                                child: Stack(fit: StackFit.expand, children: [
                                  LibraryThumbnail(item: item, radius: 18),
                                  if (sel)
                                    Container(
                                      decoration: BoxDecoration(
                                        borderRadius: BorderRadius.circular(18),
                                        border: Border.all(color: Theme.of(context).colorScheme.primary, width: 3),
                                      ),
                                      alignment: Alignment.topRight,
                                      padding: const EdgeInsets.all(6),
                                      child: const Icon(Icons.check_circle_rounded),
                                    ),
                                ]),
                              ),
                              const SizedBox(height: 6),
                              Text(item.displayName, maxLines: 1, overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                              Text('${item.extension.toUpperCase()} • ${Formatters.bytes(item.sizeBytes)}',
                                  style: TextStyle(color: t.textSecondary, fontSize: 11)),
                            ]),
                          ),
                        );
                      },
                    )
                  : ListView.separated(
                      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 8),
                      itemBuilder: (_, i) {
                        final item = items[i];
                        final sel = _selected.contains(item.id);
                        return GlassCard(
                          padding: const EdgeInsets.all(10),
                          onTap: () => selecting ? _toggle(item) : context.push(Routes.player, extra: item),
                          child: GestureDetector(
                            onLongPress: () => _toggle(item),
                            child: Row(children: [
                              sel
                                  ? const SizedBox(width: 56, height: 56, child: Icon(Icons.check_circle_rounded, size: 32))
                                  : LibraryThumbnail(item: item, size: 56),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
                                  Text(item.displayName, maxLines: 1, overflow: TextOverflow.ellipsis,
                                      style: const TextStyle(fontWeight: FontWeight.w600)),
                                  const SizedBox(height: 2),
                                  Text(
                                    [
                                      item.extension.toUpperCase(),
                                      Formatters.bytes(item.sizeBytes),
                                      if (item.durationMs != null) Formatters.duration(Duration(milliseconds: item.durationMs!)),
                                    ].join(' • '),
                                    style: TextStyle(color: t.textSecondary, fontSize: 12),
                                  ),
                                ]),
                              ),
                              Icon(platformIcon(item.platform), size: 18, color: platformTint(item.platform)),
                              IconButton(icon: const Icon(Icons.more_vert_rounded), onPressed: () => _actions(item)),
                            ]),
                          ),
                        );
                      },
                    ),
        ),
        const AdaptiveBannerSlot(),
      ]),
    );
  }
}
