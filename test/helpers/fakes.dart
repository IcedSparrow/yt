import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:mediaconvert/core/networking/connectivity_service.dart';
import 'package:mediaconvert/core/platform/native_bridge.dart';
import 'package:mediaconvert/features/downloads/domain/download_manager.dart';

/// In-memory stand-in for the Kotlin bridge: "publishing" copies the file
/// into [publicDir] like MediaStore would.
class FakeBridge implements PlatformBridge {
  FakeBridge(this.publicDir);
  final Directory publicDir;
  int? freeBytes;
  final saved = <SavedFile>[];
  final notifications = <String>[];
  final foreground = <String>[];
  final _shares = StreamController<SharedPayload>.broadcast();

  @override
  Stream<SharedPayload> get shares => _shares.stream;
  void emitShare(SharedPayload p) => _shares.add(p);

  @override
  Future<SharedPayload?> initialShare() async => null;

  @override
  Future<SavedFile> saveToStorage({
    required String path,
    required String displayName,
    required String mimeType,
    required StorageCollection collection,
    String? treeUri,
  }) async {
    final dir = Directory('${publicDir.path}/${collection.name}')..createSync(recursive: true);
    final target = File('${dir.path}/$displayName');
    await File(path).copy(target.path);
    final s = SavedFile(uri: target.uri.toString(), displayName: displayName, sizeBytes: await target.length());
    saved.add(s);
    return s;
  }

  @override
  Future<bool> deleteUri(String uri) async {
    final f = File.fromUri(Uri.parse(uri));
    if (!f.existsSync()) return false;
    f.deleteSync();
    return true;
  }

  @override
  Future<({String uri, String displayName})?> renameUri(String uri, String newDisplayName) async {
    final f = File.fromUri(Uri.parse(uri));
    final r = f.renameSync('${f.parent.path}/$newDisplayName');
    return (uri: r.uri.toString(), displayName: newDisplayName);
  }

  @override
  Future<bool> uriExists(String uri) async => File.fromUri(Uri.parse(uri)).existsSync();
  @override
  Future<void> shareUris(List<String> uris, String mimeType) async {}
  @override
  Future<Uint8List?> thumbnail(String uri, {int size = 256}) async => null;
  @override
  Future<int?> freeSpace(String path) async => freeBytes;
  @override
  Future<String?> pickFolder() async => null;
  @override
  Future<bool> openUrl(String url) async => true;
  @override
  Future<bool> requestNotificationPermission() async => true;
  @override
  Future<void> showNotification({required int id, required String title, required String body}) async =>
      notifications.add('$title|$body');
  @override
  Future<void> startForegroundWork({required String title, required String text, int? progress}) async =>
      foreground.add('start');
  @override
  Future<void> updateForegroundWork({required String title, required String text, int? progress}) async {}
  @override
  Future<void> stopForegroundWork() async => foreground.add('stop');
  @override
  Future<Map<String, String>> appInfo() async => {'versionName': '1.0.0', 'versionCode': '1'};
}

class FakeConnectivity implements ConnectivityService {
  FakeConnectivity([this.type = NetworkType.wifi]);
  NetworkType type;
  final _ctrl = StreamController<NetworkType>.broadcast();

  void set(NetworkType t) {
    type = t;
    _ctrl.add(t);
  }

  @override
  Future<NetworkType> current() async => type;
  @override
  Stream<NetworkType> get changes => _ctrl.stream;
}

class TestTexts implements NotificationTexts {
  @override
  String activeTitle(int count) => 'active $count';
  @override
  String completedTitle() => 'completed';
  @override
  String failedTitle() => 'failed';
  @override
  String progressText(String title, int? percent) => '$title $percent';
}
