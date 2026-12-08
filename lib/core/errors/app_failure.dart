/// Machine-readable error categories. The UI maps every code to a localized
/// message, so no user-facing text is hardcoded in the business layer.
enum ErrorCode {
  unsupportedUrl,
  invalidUrl,
  insecureUrl,
  unsafeRedirect,
  tooManyRedirects,
  notPermitted,
  contentUnavailable,
  networkLost,
  noConnection,
  wifiRequired,
  timeout,
  httpError,
  fileTooLarge,
  insufficientStorage,
  conversionFailed,
  unsupportedFormat,
  storageWriteFailed,
  cancelled,
  noCredits,
  adNotAvailable,
  unknown,
}

/// Base exception used across the app. [detail] is technical context for
/// logs; it is never shown verbatim as the primary message.
class AppFailure implements Exception {
  const AppFailure(this.code, {this.detail, this.httpStatus});

  final ErrorCode code;
  final String? detail;
  final int? httpStatus;

  /// Whether retrying automatically may help (transient failures).
  bool get isTransient =>
      code == ErrorCode.networkLost ||
      code == ErrorCode.timeout ||
      (code == ErrorCode.httpError &&
          httpStatus != null &&
          (httpStatus! >= 500 || httpStatus == 429));

  @override
  String toString() =>
      'AppFailure(${code.name}${httpStatus != null ? ', http $httpStatus' : ''}'
      '${detail != null ? ', $detail' : ''})';
}
