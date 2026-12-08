import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';

enum NetworkType { none, wifi, cellular, other }

/// Abstraction over connectivity_plus (testable, swappable on web).
abstract class ConnectivityService {
  Future<NetworkType> current();
  Stream<NetworkType> get changes;
}

class PlusConnectivityService implements ConnectivityService {
  PlusConnectivityService([Connectivity? connectivity]) : _c = connectivity ?? Connectivity();
  final Connectivity _c;

  static NetworkType _map(List<ConnectivityResult> r) {
    if (r.contains(ConnectivityResult.wifi) || r.contains(ConnectivityResult.ethernet)) {
      return NetworkType.wifi;
    }
    if (r.contains(ConnectivityResult.mobile)) return NetworkType.cellular;
    if (r.isEmpty || r.every((e) => e == ConnectivityResult.none)) return NetworkType.none;
    return NetworkType.other;
  }

  @override
  Future<NetworkType> current() async {
    try {
      return _map(await _c.checkConnectivity());
    } catch (_) {
      return NetworkType.other;
    }
  }

  @override
  Stream<NetworkType> get changes => _c.onConnectivityChanged.map(_map).distinct();
}
