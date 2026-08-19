import 'dart:convert';
import 'dart:typed_data';

import '../schema/v1/bharosa_envelope.dart';
import '../validator/bharosa_file_validator.dart';

sealed class ReadResult {
  const ReadResult();
}

final class ReadSuccess extends ReadResult {
  final BharosaEnvelope envelope;
  const ReadSuccess(this.envelope);
}

final class ReadFailure extends ReadResult {
  final ValidationError error;
  const ReadFailure(this.error);
}

class BharosaFileReader {
  final BharosaFileValidator _validator;
  const BharosaFileReader(this._validator);

  ReadResult read(Uint8List bytes) {
    final error = _validator.validate(bytes);
    if (error != null) return ReadFailure(error);

    try {
      final json = jsonDecode(utf8.decode(bytes)) as Map<String, dynamic>;
      return ReadSuccess(BharosaEnvelope.fromJson(json));
    } on FormatException {
      return const ReadFailure(MalformedJson());
    }
  }
}
