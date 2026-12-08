/// Produces safe file names: no path separators, no control characters,
/// no reserved names and bounded length. Never trust names coming from
/// URLs, HTTP headers or user input.
abstract final class FileNameSanitizer {
  static final RegExp _illegal = RegExp(r'[\\/:*?"<>|\x00-\x1F\x7F]');
  static final RegExp _spaces = RegExp(r'\s+');
  static const _reserved = {
    'con', 'prn', 'aux', 'nul', 'com1', 'com2', 'com3', 'com4', 'lpt1',
    'lpt2', 'lpt3', '.', '..',
  };
  static const int maxBaseLength = 120;

  /// Sanitizes a base name (without extension).
  static String sanitizeBase(String input, {String fallback = 'media'}) {
    var name = input.replaceAll(_illegal, '_').replaceAll(_spaces, ' ').trim();
    // Remove leading dots (hidden files / traversal) and trailing dots.
    name = name.replaceAll(RegExp(r'^\.+'), '').replaceAll(RegExp(r'\.+$'), '');
    if (name.length > maxBaseLength) {
      name = name.substring(0, maxBaseLength).trim();
    }
    if (name.isEmpty || _reserved.contains(name.toLowerCase())) return fallback;
    return name;
  }

  /// Sanitizes an extension (letters/digits only, max 5 chars).
  static String sanitizeExtension(String ext) {
    final e = ext.toLowerCase().replaceAll(RegExp(r'[^a-z0-9]'), '');
    if (e.isEmpty) return 'bin';
    return e.length > 5 ? e.substring(0, 5) : e;
  }

  static String build(String base, String extension) =>
      '${sanitizeBase(base)}.${sanitizeExtension(extension)}';

  /// Splits "name.ext" into (name, ext). Extension may be empty.
  static (String, String) split(String fileName) {
    final dot = fileName.lastIndexOf('.');
    if (dot <= 0 || dot == fileName.length - 1) return (fileName, '');
    return (fileName.substring(0, dot), fileName.substring(dot + 1));
  }

  /// Extracts a file name candidate from a `Content-Disposition` header.
  static String? fromContentDisposition(String? header) {
    if (header == null) return null;
    final star = RegExp("filename\\*=(?:UTF-8'')?([^;]+)", caseSensitive: false)
        .firstMatch(header);
    if (star != null) {
      try {
        return Uri.decodeComponent(star.group(1)!.trim().replaceAll('"', ''));
      } catch (_) {}
    }
    final plain = RegExp('filename="?([^";]+)"?', caseSensitive: false)
        .firstMatch(header);
    return plain?.group(1)?.trim();
  }
}
