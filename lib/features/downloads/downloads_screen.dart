import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/router.dart';
import '../../app/theme/app_colors.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/localized_names.dart';
import '../../core/widgets/adaptive_banner.dart';
import '../../core/widgets/ui_kit.dart';
import '../../shared/models/download_models.dart';
import '../../shared/providers/providers.dart';
import '../rewards/reward_flow.dart';
import 'domain/download_manager.dart';

class DownloadsScreen extends ConsumerWidget {
  const DownloadsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final tasks = ref.watch(tasksProvider).value ?? const <DownloadTask>[];
    final progress = ref.watch(progressProvider).value ?? const <String, DownloadProgress>{};

    final active = tasks.where((t) => t.status.isActive).toList();
    final queue = tasks.where((t) => t.status.isWaiting).toList();
    final completed = tasks.where((t) => t.status == DownloadStatus.completed).toList();
    final failed = tasks.where((t) => t.status == DownloadStatus.failed || t.status == DownloadStatus.cancelled).toList();

    return Scaffold(
      appBar: AppBar(
        title: Text(l.downloadsTitle),
        actions: [
          if (completed.isNotEmpty || failed.any((t) => t.status == DownloadStatus.cancelled))
            IconButton(
              tooltip: l.clearFinished,
              icon: const Icon(Icons.cleaning_services_rounded),
              onPressed: () => ref.read(taskRepositoryProvider).clearFinished(),
            ),
        ],
      ),
      body: Column(
        children: [
          Expanded(
            child: tasks.isEmpty
                ? EmptyState(icon: Icons.downloading_rounded, message: l.downloadsEmpty)
                : ListView(
                    padding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                    children: [
                      if (active.isNotEmpty) ...[
                        SectionHeader(l.sectionActive),
                        for (final t in active) _TaskCard(task: t, progress: progress[t.id]),
                      ],
                      if (queue.isNotEmpty) ...[
                        SectionHeader(l.sectionQueue),
                        for (final t in queue) _TaskCard(task: t),
                      ],
                      if (completed.isNotEmpty) ...[
                        SectionHeader(l.sectionCompleted),
                        for (final t in completed) _TaskCard(task: t),
                      ],
                      if (failed.isNotEmpty) ...[
                        SectionHeader(l.sectionFailed),
                        for (final t in failed) _TaskCard(task: t),
                      ],
                    ],
                  ),
          ),
          const AdaptiveBannerSlot(),
        ],
      ),
    );
  }
}

class _TaskCard extends ConsumerWidget {
  const _TaskCard({required this.task, this.progress});
  final DownloadTask task;
  final DownloadProgress? progress;

  Color _statusColor(BuildContext context) => switch (task.status) {
        DownloadStatus.completed => BrandTokens.of(context).success,
        DownloadStatus.failed => AppColors.error,
        DownloadStatus.waitingForReward || DownloadStatus.paused => BrandTokens.of(context).warning,
        DownloadStatus.cancelled => BrandTokens.of(context).textSecondary,
        _ => AppColors.accent,
      };

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l10n;
    final t = BrandTokens.of(context);
    final manager = ref.read(downloadManagerProvider);
    final p = progress;

    String? detail;
    double? fraction;
    if (task.status == DownloadStatus.downloading && p != null) {
      fraction = p.fraction;
      final done = Formatters.bytes(p.receivedBytes);
      final parts = <String>[
        p.totalBytes != null ? l.bytesOf(done, Formatters.bytes(p.totalBytes)) : done,
        if (p.bytesPerSecond != null) l.speedEta(Formatters.speed(p.bytesPerSecond), Formatters.duration(p.eta)),
      ];
      detail = parts.join(' • ');
    } else if (task.status == DownloadStatus.converting) {
      fraction = p?.fraction;
      detail = p?.phase == ProgressPhase.saving
          ? l.savingFile
          : l.convertingPercent(((p?.fraction ?? 0) * 100).round());
    } else if (task.status == DownloadStatus.paused && task.totalBytes != null && task.totalBytes! > 0) {
      fraction = task.receivedBytes / task.totalBytes!;
      detail = l.bytesOf(Formatters.bytes(task.receivedBytes), Formatters.bytes(task.totalBytes));
    } else if (task.status == DownloadStatus.failed && task.errorCode != null) {
      detail = l.errorMessage(task.errorCode!);
    } else if (task.status == DownloadStatus.completed) {
      detail = task.outputName;
    }

    final actions = <Widget>[
      if (task.status == DownloadStatus.downloading)
        _Action(icon: Icons.pause_rounded, label: l.actionPause, onTap: () => manager.pause(task.id)),
      if (task.status == DownloadStatus.queued && task.kind == TaskKind.download)
        _Action(icon: Icons.pause_rounded, label: l.actionPause, onTap: () => manager.pause(task.id)),
      if (task.status == DownloadStatus.paused)
        _Action(icon: Icons.play_arrow_rounded, label: l.actionResume, onTap: () => manager.resume(task.id)),
      if (task.status == DownloadStatus.waitingForReward)
        _Action(
          icon: Icons.lock_open_rounded,
          label: l.actionUnlock,
          onTap: () async {
            if (await manager.unlockWaiting(task.id)) return;
            if (!context.mounted) return;
            final outcome = await runRewardFlow(context, ref);
            if (outcome != null) await manager.unlockWaiting(task.id);
          },
        ),
      if (!task.status.isFinished)
        _Action(icon: Icons.close_rounded, label: l.actionCancel, onTap: () => manager.cancel(task.id)),
      if (task.status == DownloadStatus.failed || task.status == DownloadStatus.cancelled)
        _Action(icon: Icons.refresh_rounded, label: l.actionRetry, onTap: () => manager.retry(task.id)),
      if (task.status == DownloadStatus.completed)
        _Action(
          icon: Icons.play_circle_outline_rounded,
          label: l.open,
          onTap: () async {
            final items = await ref.read(libraryRepositoryProvider).all();
            final item = items.where((i) => i.taskId == task.id).firstOrNull;
            if (item != null && context.mounted) await context.push(Routes.player, extra: item);
          },
        ),
      if (task.status.isFinished)
        _Action(icon: Icons.delete_outline_rounded, label: l.actionRemove, onTap: () => manager.remove(task.id)),
    ];

    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: GlassCard(
        padding: const EdgeInsets.fromLTRB(14, 14, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(
                    color: platformTint(task.platform).withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: Icon(task.kind == TaskKind.conversion ? Icons.transform_rounded : platformIcon(task.platform),
                      color: platformTint(task.platform)),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(task.title, maxLines: 2, overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 6),
                      Wrap(spacing: 6, runSpacing: 4, children: [
                        InfoPill(label: l.statusName(task.status), color: _statusColor(context)),
                        InfoPill(label: task.formatId == 'original' ? l.qualityOriginal : task.formatId.toUpperCase()),
                        if (task.attempts > 0 && !task.status.isFinished) InfoPill(icon: Icons.replay_rounded, label: '${task.attempts}'),
                      ]),
                    ],
                  ),
                ),
              ],
            ),
            if (task.status.isActive || task.status == DownloadStatus.paused) ...[
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.only(right: 6),
                child: AnimatedProgressBar(value: fraction),
              ),
            ],
            if (detail != null) ...[
              const SizedBox(height: 8),
              Text(detail, style: TextStyle(color: t.textSecondary, fontSize: 12.5)),
            ],
            if (actions.isNotEmpty)
              Align(alignment: Alignment.centerRight, child: Wrap(children: actions)),
          ],
        ),
      ),
    );
  }
}

class _Action extends StatelessWidget {
  const _Action({required this.icon, required this.label, required this.onTap});
  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => TextButton.icon(
        onPressed: () {
          HapticFeedback.selectionClick();
          onTap();
        },
        icon: Icon(icon, size: 18),
        label: Text(label),
      );
}

// Re-exported so tests can reference the enum without importing the manager.
typedef DownloadsEnqueueStatus = EnqueueStatus;
