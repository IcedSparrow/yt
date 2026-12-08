import 'dart:async';

import 'package:flutter/services.dart';

import '../constants/app_constants.dart';

/// Content shared into the app via Android Share Intent.
class SharedPayload {
  const SharedPayload.text(this.text)
      : path = null,
        mimeType = null;
  const SharedPayload.file(this.path, this.mimeType) : text = null;

  final String? text;

  /// Local copy (in app cache) of a shared media file.
  final String? path;
  final String? mimeType;

  bool get isFile => path != null;

  static SharedPayload? fromMap(Object? raw) {
    if (raw is! Map) return null;
    if (raw['path'] is String) return SharedPayload.file(raw['path'] as String, raw['mimeType'] as String?);
    if (raw['text'] is String) return SharedPayload.text(raw['text'] as String);
    return null;
  }
}

/// Where a finished file is published.
enum StorageCollection { audio, video, image, download }

class SavedFile {
  const SavedFile({required this.uri, required this.displayName, required this.sizeBytes});
  final String uri;
  final String displayName;
  final int sizeBytes;
}

/// Native capabilities implemented in Kotlin (`MainActivity` / `NativeBridge.kt`).
/// Abstract so services can be tested without a device.
abstract class PlatformBridge {
  Stream<SharedPayload> get shares;
  Future<SharedPayload?> initialShare();

  /// Publishes [path] via MediaStore (or SAF when [treeUri] is set).
  Future<SavedFile> saveToStorage({
    required String path,
    required String displayName,
    required String mimeType,
    required StorageCollection collection,
    String? treeUri,
  });
  Future<bool> deleteUri(String uri);
  /// Returns the (possibly changed) uri and the final display name.
  Future<({String uri, String displayName})?> renameUri(String uri, String newDisplayName);
  Future<bool> uriExists(String uri);
  Future<void> shareUris(List<String> uris, String mimeType);
  Future<Uint8List?> thumbnail(String uri, {int size = 256});
  Future<int?> freeSpace(String path);
  Future<String?> pickFolder();
  Future<bool> openUrl(String url);
  Future<bool> requestNotificationPermission();
  Future<void> showNotification({required int id, required String title, required String body});
  Future<void> startForegroundWork({required String title, required String text, int? progress});
  Future<void> updateForegroundWork({required String title, required String text, int? progress});
  Future<void> stopForegroundWork();
  Future<Map<String, String>> appInfo();
}

class MethodChannelBridge implements PlatformBridge {
  MethodChannelBridge({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel(AppConstants.nativeChannel) {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onShare') {
        final payload = SharedPayload.fromMap(call.arguments);
        if (payload != null) _shares.add(payload);
      }
      return null;
    });
  }

  final MethodChannel _channel;
  final StreamController<SharedPayload> _shares = StreamController.broadcast();

  Future<T?> _call<T>(String method, [Object? args]) async {
    try {
      return await _channel.invokeMethod<T>(method, args);
    } on MissingPluginException {
      return null;
    }
  }

  @override
  Stream<SharedPayload> get shares => _shares.stream;

  @override
  Future<SharedPayload?> initialShare() async =>
      SharedPayload.fromMap(await _call<Object>('getInitialShare'));

  @override
  Future<SavedFile> saveToStorage({
    required String path,
    required String displayName,
    required String mimeType,
    required StorageCollection collection,
    String? treeUri,
  }) async {
    final r = await _channel.invokeMapMethod<String, Object?>('saveToStorage', {
      'path': path,
      'displayName': displayName,
      'mimeType': mimeType,
      'collection': collection.name,
      'treeUri': treeUri,
    });
    if (r == null || r['uri'] == null) throw PlatformException(code: 'save_failed');
    return SavedFile(
      uri: r['uri']! as String,
      displayName: (r['displayName'] as String?) ?? displayName,
      sizeBytes: (r['size'] as int?) ?? 0,
    );
  }

  @override
  Future<bool> deleteUri(String uri) async => await _call<bool>('deleteUri', {'uri': uri}) ?? false;

  @override
  Future<({String uri, String displayName})?> renameUri(String uri, String newDisplayName) async {
    final r = await _call<Map<Object?, Object?>>('renameUri', {'uri': uri, 'name': newDisplayName});
    if (r == null || r['uri'] is! String) return null;
    return (uri: r['uri']! as String, displayName: (r['displayName'] as String?) ?? newDisplayName);
  }

  @override
  Future<bool> uriExists(String uri) async => await _call<bool>('uriExists', {'uri': uri}) ?? false;

  @override
  Future<void> shareUris(List<String> uris, String mimeType) =>
      _call<void>('shareUris', {'uris': uris, 'mimeType': mimeType});

  @override
  Future<Uint8List?> thumbnail(String uri, {int size = 256}) =>
      _call<Uint8List>('thumbnail', {'uri': uri, 'size': size});

  @override
  Future<int?> freeSpace(String path) => _call<int>('freeSpace', {'path': path});

  @override
  Future<String?> pickFolder() => _call<String>('pickFolder');

  @override
  Future<bool> openUrl(String url) async => await _call<bool>('openUrl', {'url': url}) ?? false;

  @override
  Future<bool> requestNotificationPermission() async =>
      await _call<bool>('requestNotificationPermission') ?? false;

  @override
  Future<void> showNotification({required int id, required String title, required String body}) =>
      _call<void>('showNotification', {'id': id, 'title': title, 'body': body});

  @override
  Future<void> startForegroundWork({required String title, required String text, int? progress}) =>
      _call<void>('startForegroundWork', {'title': title, 'text': text, 'progress': progress});

  @override
  Future<void> updateForegroundWork({required String title, required String text, int? progress}) =>
      _call<void>('updateForegroundWork', {'title': title, 'text': text, 'progress': progress});

  @override
  Future<void> stopForegroundWork() => _call<void>('stopForegroundWork');

  @override
  Future<Map<String, String>> appInfo() async {
    final r = await _call<Map<Object?, Object?>>('appInfo');
    return {for (final e in (r ?? const {}).entries) '${e.key}': '${e.value}'};
  }
}
