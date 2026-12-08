import 'package:flutter_test/flutter_test.dart';
import 'package:mediaconvert/core/security/file_name_sanitizer.dart';

void main() {
  test('removes path separators and traversal', () {
    final n = FileNameSanitizer.build('../../etc/passwd', 'mp4');
    expect(n.contains('/'), isFalse);
    expect(n.startsWith('.'), isFalse);
    expect(n.endsWith('.mp4'), isTrue);
  });

  test('removes control and reserved characters', () {
    expect(FileNameSanitizer.sanitizeBase('a:b*c?"d<e>f|g\u0000h'), 'a_b_c__d_e_f_g_h');
  });

  test('falls back for empty and reserved names', () {
    expect(FileNameSanitizer.sanitizeBase('   '), 'media');
    expect(FileNameSanitizer.sanitizeBase('CON'), 'media');
    expect(FileNameSanitizer.sanitizeBase('...'), 'media');
  });

  test('limits the length', () {
    expect(FileNameSanitizer.sanitizeBase('x' * 500).length, FileNameSanitizer.maxBaseLength);
  });

  test('sanitizes extensions', () {
    expect(FileNameSanitizer.sanitizeExtension('.MP4'), 'mp4');
    expect(FileNameSanitizer.sanitizeExtension('exe/../sh'), 'exesh');
    expect(FileNameSanitizer.sanitizeExtension(''), 'bin');
  });

  test('splits names', () {
    expect(FileNameSanitizer.split('a.b.mp3'), ('a.b', 'mp3'));
    expect(FileNameSanitizer.split('noext'), ('noext', ''));
    expect(FileNameSanitizer.split('.hidden'), ('.hidden', ''));
  });

  test('parses Content-Disposition', () {
    expect(FileNameSanitizer.fromContentDisposition('attachment; filename="song.mp3"'), 'song.mp3');
    expect(FileNameSanitizer.fromContentDisposition("attachment; filename*=UTF-8''Zak%C5%82adka.mp4"),
        'Zakładka.mp4');
    expect(FileNameSanitizer.fromContentDisposition(null), isNull);
  });
}
