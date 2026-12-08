import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

/// Answers Dio requests from a routing function – no network access.
class FakeHttpAdapter implements HttpClientAdapter {
  FakeHttpAdapter(this.route);
  final ({int status, String body, Map<String, List<String>> headers}) Function(RequestOptions o) route;
  final List<Uri> requested = [];

  @override
  Future<ResponseBody> fetch(RequestOptions options, Stream<Uint8List>? requestStream, Future<void>? cancelFuture) async {
    requested.add(options.uri);
    final r = route(options);
    return ResponseBody.fromString(r.body, r.status, headers: {
      'content-type': ['application/json'],
      ...r.headers,
    });
  }

  @override
  void close({bool force = false}) {}
}

Dio fakeDio(({int status, String body, Map<String, List<String>> headers}) Function(RequestOptions o) route) {
  final dio = Dio(BaseOptions(followRedirects: false, validateStatus: (_) => true));
  dio.httpClientAdapter = FakeHttpAdapter(route);
  return dio;
}

({int status, String body, Map<String, List<String>> headers}) json(Object body, {int status = 200}) =>
    (status: status, body: jsonEncode(body), headers: const {});
