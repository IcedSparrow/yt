import 'package:flutter_test/flutter_test.dart';
import 'package:mediaconvert/core/errors/app_failure.dart';
import 'package:mediaconvert/core/security/url_validator.dart';

Matcher failsWith(ErrorCode code) =>
    throwsA(isA<AppFailure>().having((e) => e.code, 'code', code));

void main() {
  const v = UrlValidator();

  group('extractFirstUrl', () {
    test('finds a link inside shared text and trims punctuation', () {
      expect(UrlValidator.extractFirstUrl('Look at this: https://example.com/a.mp4.'),
          'https://example.com/a.mp4');
    });
    test('returns null when there is no link', () {
      expect(UrlValidator.extractFirstUrl('no links here'), isNull);
      expect(UrlValidator.extractFirstUrl(null), isNull);
    });
  });

  group('parse / validate', () {
    test('adds https when the scheme is missing', () {
      expect(v.parse('example.com/video.mp4').toString(), 'https://example.com/video.mp4');
    });
    test('rejects empty and garbage input', () {
      expect(() => v.parse('   '), failsWith(ErrorCode.invalidUrl));
      expect(() => v.parse('x' * 5000), failsWith(ErrorCode.invalidUrl));
    });
    test('rejects plain http, ftp, file and javascript schemes', () {
      expect(() => v.parse('http://example.com/a.mp4'), failsWith(ErrorCode.insecureUrl));
      expect(() => v.parse('ftp://example.com/a.mp4'), failsWith(ErrorCode.insecureUrl));
      expect(() => v.parse('file:///etc/passwd'), throwsA(isA<AppFailure>()));
      expect(() => v.parse('javascript://alert(1)'), throwsA(isA<AppFailure>()));
    });
    test('rejects credentials embedded in the URL', () {
      expect(() => v.parse('https://user:pass@example.com/a.mp4'), throwsA(isA<AppFailure>()));
    });
    test('rejects local and private network hosts (SSRF)', () {
      for (final u in [
        'https://localhost/a',
        'https://127.0.0.1/a',
        'https://10.0.0.5/a',
        'https://192.168.1.10/a',
        'https://172.16.0.1/a',
        'https://169.254.169.254/latest/meta-data',
        'https://[::1]/a',
        'https://printer.local/a',
      ]) {
        expect(() => v.parse(u), failsWith(ErrorCode.invalidUrl), reason: u);
      }
    });
    test('rejects privileged non-443 ports', () {
      expect(() => v.parse('https://example.com:22/a'), failsWith(ErrorCode.invalidUrl));
      expect(v.parse('https://example.com:8443/a').port, 8443);
    });
    test('loopback http is only allowed in explicit test mode', () {
      const testV = UrlValidator(allowLoopbackHttpForTests: true);
      expect(testV.parse('http://127.0.0.1:8080/a').host, '127.0.0.1');
      expect(() => v.parse('http://127.0.0.1:8080/a'), throwsA(isA<AppFailure>()));
    });
  });

  group('validateRedirect', () {
    final from = Uri.parse('https://cdn.example.com/a.mp4');
    test('resolves relative locations', () {
      expect(v.validateRedirect(from, '/b.mp4').toString(), 'https://cdn.example.com/b.mp4');
    });
    test('blocks https -> http downgrade', () {
      expect(() => v.validateRedirect(from, 'http://cdn.example.com/b.mp4'),
          failsWith(ErrorCode.unsafeRedirect));
    });
    test('blocks redirect into the private network', () {
      expect(() => v.validateRedirect(from, 'https://192.168.0.1/x'), failsWith(ErrorCode.unsafeRedirect));
    });
    test('requires a Location header', () {
      expect(() => v.validateRedirect(from, null), throwsA(isA<AppFailure>()));
    });
  });
}
