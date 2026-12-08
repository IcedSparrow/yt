import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:dio/dio.dart';

import '../constants/app_constants.dart';
import '../errors/app_failure.dart';
import '../security/url_validator.dart';

/// Response headers of a resolved resource.
class ResolvedResource {
  const ResolvedResource({required this.uri, required this.statusCode, required this.headers});
  final Uri uri;
  final int statusCode;
  final Headers headers;

  String? header(String name) => headers.value(name);
  int? get contentLength {
    final range = header('content-range');
    if (range != null) {
      final total = int.tryParse(range.split('/').last);
      if (total != null) return total;
    }
    final v = int.tryParse(header('content-length') ?? '');
    return (v != null && v >= 0) ? v : null;
  }

  String? get contentType => header('content-type')?.split(';').first.trim().toLowerCase();
  bool get acceptsRanges =>
      (header('accept-ranges')?.toLowerCase().contains('bytes') ?? false) || statusCode == 206;
}

/// HTTP client that never follows redirects blindly: every hop is checked
/// by [UrlValidator] (https only, no private hosts, no downgrade, max hops).
class SafeHttpClient {
  SafeHttpClient({Dio? dio, this.validator = const UrlValidator()})
      : dio = dio ??
            Dio(BaseOptions(
              connectTimeout: AppConstants.connectTimeout,
              receiveTimeout: AppConstants.receiveTimeout,
              followRedirects: false,
              maxRedirects: 0,
              validateStatus: (_) => true,
              headers: {HttpHeaders.userAgentHeader: AppConstants.userAgent},
            ));

  final Dio dio;
  final UrlValidator validator;

  static bool _isRedirect(int s) => s == 301 || s == 302 || s == 303 || s == 307 || s == 308;

  /// Performs [method] following validated redirects. Returns the final
  /// response (status < 300 guaranteed, otherwise throws).
  Future<(Uri, Response<T>)> request<T>(
    Uri url, {
    String method = 'GET',
    ResponseType responseType = ResponseType.json,
    Map<String, String>? headers,
    CancelToken? cancelToken,
  }) async {
    validator.validate(url);
    var current = url;
    for (var hop = 0; hop <= AppConstants.maxRedirects; hop++) {
      final Response<T> resp;
      try {
        resp = await dio.requestUri<T>(
          current,
          options: Options(
            method: method,
            responseType: responseType,
            headers: headers,
            followRedirects: false,
            validateStatus: (_) => true,
          ),
          cancelToken: cancelToken,
        );
      } on DioException catch (e) {
        throw mapDioException(e);
      }
      final status = resp.statusCode ?? 0;
      if (_isRedirect(status)) {
        current = validator.validateRedirect(current, resp.headers.value('location'));
        if (status == 303) method = 'GET';
        continue;
      }
      if (status == 404 || status == 410) {
        throw AppFailure(ErrorCode.contentUnavailable, httpStatus: status);
      }
      if (status == 401 || status == 403) {
        throw AppFailure(ErrorCode.notPermitted, httpStatus: status);
      }
      if (status < 200 || status >= 300) {
        throw AppFailure(ErrorCode.httpError, httpStatus: status);
      }
      return (current, resp);
    }
    throw const AppFailure(ErrorCode.tooManyRedirects);
  }

  /// Follows validated redirects of a short link (e.g. vm.tiktok.com) and
  /// returns the last location, whatever the final status is. Only headers
  /// are read; no content is downloaded.
  Future<Uri> finalLocation(Uri url) async {
    validator.validate(url);
    var current = url;
    for (var hop = 0; hop <= AppConstants.maxRedirects; hop++) {
      final Response<void> resp;
      try {
        resp = await dio.requestUri<void>(current,
            options: Options(method: 'HEAD', followRedirects: false, validateStatus: (_) => true));
      } on DioException catch (e) {
        throw mapDioException(e);
      }
      if (!_isRedirect(resp.statusCode ?? 0)) return current;
      current = validator.validateRedirect(current, resp.headers.value('location'));
    }
    throw const AppFailure(ErrorCode.tooManyRedirects);
  }

  /// Resolves the final URL and headers without downloading the body.
  /// Falls back to a 1-byte ranged GET for servers that reject HEAD.
  Future<ResolvedResource> resolve(Uri url, {CancelToken? cancelToken}) async {
    try {
      final (finalUri, resp) = await request<void>(url,
          method: 'HEAD', responseType: ResponseType.plain, cancelToken: cancelToken);
      return ResolvedResource(uri: finalUri, statusCode: resp.statusCode ?? 200, headers: resp.headers);
    } on AppFailure catch (e) {
      if (e.code != ErrorCode.httpError || (e.httpStatus != 405 && e.httpStatus != 501)) rethrow;
    }
    final (finalUri, resp) = await request<ResponseBody>(url,
        headers: {'Range': 'bytes=0-0'}, responseType: ResponseType.stream, cancelToken: cancelToken);
    // Close the stream immediately – only headers were needed.
    unawaited(resp.data?.stream.listen(null).cancel());
    return ResolvedResource(uri: finalUri, statusCode: resp.statusCode ?? 200, headers: resp.headers);
  }

  /// Fetches a small JSON document (oEmbed).
  Future<Map<String, Object?>> getJson(Uri url) async {
    final (_, resp) = await request<Object>(url, responseType: ResponseType.plain);
    final body = resp.data;
    // Dio may already have decoded an application/json body.
    final Object? decoded;
    if (body is Map) {
      decoded = body.map((k, v) => MapEntry('$k', v));
    } else if (body is String) {
      if (body.length > 512 * 1024) throw const AppFailure(ErrorCode.httpError, detail: 'json too large');
      try {
        decoded = jsonDecode(body);
      } on FormatException {
        throw const AppFailure(ErrorCode.httpError, detail: 'invalid json');
      }
    } else {
      decoded = null;
    }
    if (decoded is! Map<String, Object?>) {
      throw const AppFailure(ErrorCode.httpError, detail: 'unexpected json');
    }
    return decoded;
  }

  static AppFailure mapDioException(DioException e) {
    switch (e.type) {
      case DioExceptionType.cancel:
        return const AppFailure(ErrorCode.cancelled);
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.transformTimeout:
      case DioExceptionType.sendTimeout:
        return AppFailure(ErrorCode.timeout, detail: e.message);
      case DioExceptionType.connectionError:
        return AppFailure(ErrorCode.networkLost, detail: e.message);
      case DioExceptionType.badCertificate:
        return const AppFailure(ErrorCode.insecureUrl, detail: 'bad certificate');
      case DioExceptionType.badResponse:
        return AppFailure(ErrorCode.httpError, httpStatus: e.response?.statusCode);
      case DioExceptionType.unknown:
        final err = e.error;
        if (err is SocketException || err is HttpException) {
          return AppFailure(ErrorCode.networkLost, detail: '$err');
        }
        if (err is AppFailure) return err;
        return AppFailure(ErrorCode.unknown, detail: '$err');
    }
  }
}
