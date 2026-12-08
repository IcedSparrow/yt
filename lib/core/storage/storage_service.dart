import 'dart:io';

import 'package:flutter/services.dart';

import '../../shared/models/media_models.dart';
import '../constants/app_constants.dart';
import '../errors/app_failure.dart';
import '../platform/native_bridge.dart';

/// File management: private working folders, publishing finished files to
/// shared storage (MediaStore / SAF – no broad storage permission needed),
/// free-space checks and cache cleanup.
class StorageService {
  StorageService({required this.bridge, required Directory workRoot, required Directory cacheRoot})
      : _workRoot = workRoot,
        _cacheRoot = cacheRoot;

  final PlatformBridge bridge;

  /// App-private folder for partial downloads & conversion output
  /// (survives restarts, so downloads can be resumed).
  final Directory _workRoot;

  /// System cache folder (file picker copies, shared files).
  final Directory _cacheRoot;

  Directory taskDir(String taskId) {
    final safe = taskId.replaceAll(RegExp(r'[^A-Za-z0-9_-]'), '');
    return Directory('${_workRoot.path}/$safe');
  }

  Future<void> cleanupTask(String taskId) async {
    final d = taskDir(taskId);
    if (await d.exists()) await d.delete(recursive: true);
  }

  static StorageCollection collectionFor(MediaKind kind) => switch (kind) {
        MediaKind.audio => StorageCollection.audio,
        MediaKind.video => StorageCollection.video,
        MediaKind.image => StorageCollection.image,
        MediaKind.unknown => StorageCollection.download,
      };

  /// Ensures at least [requiredBytes] (+ safety margin) are free.
  Future<void> ensureFreeSpace(int requiredBytes) async {
    await _workRoot.create(recursive: true);
    final free = await bridge.freeSpace(_workRoot.path);
    if (free != null && free < requiredBytes + AppConstants.freeSpaceSafetyMarginBytes) {
      throw AppFailure(ErrorCode.insufficientStorage, detail: 'free=$free required=$requiredBytes');
    }
  }

  /// Publishes [file] to user-visible storage and deletes the private copy.
  Future<SavedFile> publish({
    required File file,
    required String displayName,
    required String mimeType,
    required MediaKind kind,
    String? treeUri,
  }) async {
    try {
      final saved = await bridge.saveToStorage(
        path: file.path,
        displayName: displayName,
        mimeType: mimeType,
        collection: collectionFor(kind),
        treeUri: treeUri,
      );
      return saved;
    } on PlatformException catch (e) {
      if (e.code == 'no_space') throw AppFailure(ErrorCode.insufficientStorage, detail: e.message);
      throw AppFailure(ErrorCode.storageWriteFailed, detail: '${e.code}: ${e.message}');
    } catch (e) {
      throw AppFailure(ErrorCode.storageWriteFailed, detail: '$e');
    }
  }

  Future<int> _dirSize(Directory d) async {
    if (!await d.exists()) return 0;
    var total = 0;
    await for (final e in d.list(recursive: true, followLinks: false)) {
      if (e is File) {
        try {
          total += await e.length();
        } catch (_) {}
      }
    }
    return total;
  }

  /// Size of temporary data (work folder of finished tasks + caches).
  Future<int> cacheSize() async => await _dirSize(_cacheRoot) + await _dirSize(_workRoot);

  /// Deletes caches and work folders of tasks that are not active.
  Future<void> clearCache({Set<String> keepTaskIds = const {}}) async {
    Future<void> wipe(Directory d, {bool Function(FileSystemEntity e)? keep}) async {
      if (!await d.exists()) return;
      await for (final e in d.list(followLinks: false)) {
        if (keep != null && keep(e)) continue;
        try {
          await e.delete(recursive: true);
        } catch (_) {}
      }
    }

    await wipe(_cacheRoot);
    await wipe(_workRoot, keep: (e) => keepTaskIds.contains(e.uri.pathSegments.where((s) => s.isNotEmpty).last));
  }
}
