import '../errors/app_failure.dart';

/// Validates user supplied and redirect URLs.
///
/// Rules:
/// * only `https` is allowed (Android blocks clear-text traffic anyway),
/// * no embedded credentials (`user:pass@host`),
/// * no loopback / private / link-local hosts (prevents redirects into the
///   local network),
/// * redirects may never downgrade to a weaker scheme.
class UrlValidator {
  const UrlValidator({this.allowLoopbackHttpForTests = false});

  /// Only used by automated tests that spin up a local HTTP server.
  final bool allowLoopbackHttpForTests;

  static final RegExp _urlInText = RegExp(
    r'''https?://[^\s<>"'\)\]]+''',
    caseSensitive: false,
  );

  /// Extracts the first URL from free text (e.g. a shared message
  /// "Watch this! https://…").
  static String? extractFirstUrl(String? text) {
    if (text == null) return null;
    final match = _urlInText.firstMatch(text.trim());
    if (match == null) return null;
    var url = match.group(0)!;
    // Trim trailing punctuation that is rarely part of a URL.
    while (url.isNotEmpty && '.,;:!?'.contains(url[url.length - 1])) {
      url = url.substring(0, url.length - 1);
    }
    return url;
  }

  /// Parses and validates [input]. Throws [AppFailure] when invalid.
  Uri parse(String input) {
    final trimmed = input.trim();
    if (trimmed.isEmpty || trimmed.length > 4096) {
      throw const AppFailure(ErrorCode.invalidUrl);
    }
    var candidate = trimmed;
    if (!candidate.contains('://')) candidate = 'https://$candidate';
    final uri = Uri.tryParse(candidate);
    if (uri == null || uri.host.isEmpty) {
      throw const AppFailure(ErrorCode.invalidUrl);
    }
    validate(uri);
    return uri;
  }

  /// Validates an already parsed [uri].
  void validate(Uri uri) {
    final scheme = uri.scheme.toLowerCase();
    final loopback = isLoopbackHost(uri.host);
    if (scheme == 'http' && allowLoopbackHttpForTests && loopback) return;
    if (scheme != 'https') {
      throw AppFailure(ErrorCode.insecureUrl, detail: 'scheme=$scheme');
    }
    if (uri.userInfo.isNotEmpty) {
      throw const AppFailure(ErrorCode.invalidUrl, detail: 'credentials in url');
    }
    if (uri.host.isEmpty) throw const AppFailure(ErrorCode.invalidUrl);
    if (loopback && allowLoopbackHttpForTests) return;
    if (isPrivateOrLocalHost(uri.host)) {
      throw AppFailure(ErrorCode.invalidUrl, detail: 'private host ${uri.host}');
    }
    if (uri.hasPort && uri.port != 443 && uri.port != 0) {
      // Non-standard ports are allowed for HTTPS, but never below 1024
      // except 443 to keep away from well-known local services.
      if (uri.port < 1024) {
        throw AppFailure(ErrorCode.invalidUrl, detail: 'port ${uri.port}');
      }
    }
  }

  /// Resolves a redirect [location] relative to [from] and validates it.
  Uri validateRedirect(Uri from, String? location) {
    if (location == null || location.isEmpty) {
      throw const AppFailure(ErrorCode.unsafeRedirect, detail: 'empty location');
    }
    final Uri target;
    try {
      target = from.resolve(location);
    } on FormatException {
      throw const AppFailure(ErrorCode.unsafeRedirect, detail: 'bad location');
    }
    if (from.scheme == 'https' && target.scheme != 'https') {
      throw const AppFailure(ErrorCode.unsafeRedirect, detail: 'downgrade');
    }
    try {
      validate(target);
    } on AppFailure catch (e) {
      throw AppFailure(ErrorCode.unsafeRedirect, detail: e.detail);
    }
    return target;
  }

  static bool isLoopbackHost(String host) {
    final h = host.toLowerCase();
    return h == 'localhost' ||
        h.endsWith('.localhost') ||
        h.startsWith('127.') ||
        h == '::1' ||
        h == '[::1]';
  }

  static bool isPrivateOrLocalHost(String host) {
    final h = host.toLowerCase().replaceAll('[', '').replaceAll(']', '');
    if (isLoopbackHost(h)) return true;
    if (h.endsWith('.local') || h.endsWith('.internal') || h.endsWith('.lan')) {
      return true;
    }
    final parts = h.split('.');
    if (parts.length == 4 && parts.every((p) => int.tryParse(p) != null)) {
      final o = parts.map(int.parse).toList();
      if (o.any((x) => x < 0 || x > 255)) return true;
      if (o[0] == 10 || o[0] == 0) return true;
      if (o[0] == 172 && o[1] >= 16 && o[1] <= 31) return true;
      if (o[0] == 192 && o[1] == 168) return true;
      if (o[0] == 169 && o[1] == 254) return true;
      if (o[0] == 100 && o[1] >= 64 && o[1] <= 127) return true;
      if (o[0] >= 224) return true;
      return false;
    }
    if (h.contains(':')) {
      // IPv6 literal: block unique-local, link-local and unspecified.
      if (h == '::' || h.startsWith('fc') || h.startsWith('fd')) return true;
      if (h.startsWith('fe8') || h.startsWith('fe9') ||
          h.startsWith('fea') || h.startsWith('feb')) {
        return true;
      }
    }
    return false;
  }
}
