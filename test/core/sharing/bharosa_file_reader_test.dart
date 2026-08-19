import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:bharosa_hai/core/sharing/reader/bharosa_file_reader.dart';
import 'package:bharosa_hai/core/sharing/validator/bharosa_file_validator.dart';

Uint8List _encode(Object json) =>
    Uint8List.fromList(utf8.encode(jsonEncode(json)));

void main() {
  const reader = BharosaFileReader(BharosaFileValidator());

  group('BharosaFileReader.read', () {
    test('returns ReadSuccess for a valid envelope', () {
      final bytes = _encode({
        'version': 1,
        'type': 'provider',
        'exportedAt': 1234567890,
        'payload': {'id': 'abc', 'name': 'Raj', 'categoryId': 'plumbing'},
      });
      final result = reader.read(bytes);
      expect(result, isA<ReadSuccess>());
      final envelope = (result as ReadSuccess).envelope;
      expect(envelope.version, 1);
      expect(envelope.type, 'provider');
      expect(envelope.payload['name'], 'Raj');
    });

    test('returns ReadFailure for invalid JSON', () {
      final bytes = Uint8List.fromList(utf8.encode('{bad json'));
      final result = reader.read(bytes);
      expect(result, isA<ReadFailure>());
      expect((result as ReadFailure).error, isA<MalformedJson>());
    });

    test('returns ReadFailure for oversized file', () {
      final bytes = Uint8List(501 * 1024);
      expect(reader.read(bytes), isA<ReadFailure>());
    });
  });
}
