import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:bharosa_hai/core/sharing/validator/bharosa_file_validator.dart';

Uint8List _encode(Object json) =>
    Uint8List.fromList(utf8.encode(jsonEncode(json)));

void main() {
  const validator = BharosaFileValidator();

  group('BharosaFileValidator.validate', () {
    test('returns null for a valid provider envelope', () {
      final bytes = _encode({
        'version': 1,
        'type': 'provider',
        'exportedAt': 1000000,
        'payload': {'id': 'abc', 'name': 'Raj', 'categoryId': 'plumbing'},
      });
      expect(validator.validate(bytes), isNull);
    });

    test('returns FileTooLarge when bytes exceed 500KB', () {
      final bytes = Uint8List(501 * 1024);
      expect(validator.validate(bytes), isA<FileTooLarge>());
    });

    test('returns MalformedJson for invalid JSON', () {
      final bytes = Uint8List.fromList(utf8.encode('not json!'));
      expect(validator.validate(bytes), isA<MalformedJson>());
    });

    test('returns NotBharosaFormat for JSON array', () {
      final bytes = _encode([1, 2, 3]);
      expect(validator.validate(bytes), isA<NotBharosaFormat>());
    });

    test('returns MissingRequiredField for missing version', () {
      final bytes = _encode({
        'type': 'provider',
        'payload': {'id': 'x', 'name': 'Y', 'categoryId': 'other'},
      });
      final result = validator.validate(bytes);
      expect(result, isA<MissingRequiredField>());
      expect((result as MissingRequiredField).field, 'version');
    });

    test('returns UnsupportedVersion for future version', () {
      final bytes = _encode({
        'version': 99,
        'type': 'provider',
        'exportedAt': 0,
        'payload': {'id': 'x', 'name': 'Y', 'categoryId': 'other'},
      });
      final result = validator.validate(bytes);
      expect(result, isA<UnsupportedVersion>());
      expect((result as UnsupportedVersion).found, 99);
    });

    test('returns UnknownType for unsupported type', () {
      final bytes = _encode({
        'version': 1,
        'type': 'contact',
        'exportedAt': 0,
        'payload': {},
      });
      expect(validator.validate(bytes), isA<UnknownType>());
    });

    test('returns MissingRequiredField when payload.id is missing', () {
      final bytes = _encode({
        'version': 1,
        'type': 'provider',
        'exportedAt': 0,
        'payload': {'name': 'Y', 'categoryId': 'other'},
      });
      final result = validator.validate(bytes);
      expect(result, isA<MissingRequiredField>());
      expect((result as MissingRequiredField).field, 'payload.id');
    });
  });
}
