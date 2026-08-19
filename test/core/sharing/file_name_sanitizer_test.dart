import 'package:flutter_test/flutter_test.dart';
import 'package:bharosa_hai/core/sharing/filename/file_name_sanitizer.dart';

void main() {
  group('FileNameSanitizer', () {
    test('normal ASCII name produces snake_case .bh', () {
      expect(FileNameSanitizer.sanitize('Rajesh Kumar'), 'rajesh_kumar.bh');
    });

    test('empty string falls back to provider.bh', () {
      expect(FileNameSanitizer.sanitize(''), 'provider.bh');
    });

    test('only special chars falls back to provider.bh', () {
      expect(FileNameSanitizer.sanitize('!!!'), 'provider.bh');
    });

    test('strips non-alphanumeric characters', () {
      expect(FileNameSanitizer.sanitize('Ram@esh #1'), 'ramesh_1.bh');
    });

    test('truncates to 50 chars before extension', () {
      final longName = 'a' * 60;
      final result = FileNameSanitizer.sanitize(longName);
      expect(result.length, lessThanOrEqualTo(53)); // 50 + ".bh"
      expect(result.endsWith('.bh'), isTrue);
    });

    test('collapses multiple spaces to single underscore', () {
      expect(FileNameSanitizer.sanitize('A   B'), 'a_b.bh');
    });

    test('hyphens are preserved', () {
      expect(FileNameSanitizer.sanitize('Ravi-Kumar'), 'ravi-kumar.bh');
    });
  });
}
