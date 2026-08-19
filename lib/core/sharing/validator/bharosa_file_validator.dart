import 'dart:convert';
import 'dart:typed_data';

import '../schema/v1/bharosa_envelope.dart';

sealed class ValidationError {
  const ValidationError();
}

final class FileTooLarge extends ValidationError {
  const FileTooLarge();
}

final class NotBharosaFormat extends ValidationError {
  const NotBharosaFormat();
}

final class UnsupportedVersion extends ValidationError {
  final int found;
  const UnsupportedVersion(this.found);
}

final class UnknownType extends ValidationError {
  final String found;
  const UnknownType(this.found);
}

final class MissingRequiredField extends ValidationError {
  final String field;
  const MissingRequiredField(this.field);
}

final class MalformedJson extends ValidationError {
  const MalformedJson();
}

class BharosaFileValidator {
  static const int maxSharingBytes = 500 * 1024;
  static const int maxBackupBytes = 5 * 1024 * 1024;

  const BharosaFileValidator();

  ValidationError? validate(Uint8List bytes) {
    // Use the larger limit initially; we'll tighten for sharing types below.
    if (bytes.length > maxBackupBytes) return const FileTooLarge();

    final Map<String, dynamic> json;
    try {
      final decoded = jsonDecode(utf8.decode(bytes));
      if (decoded is! Map<String, dynamic>) return const NotBharosaFormat();
      json = decoded;
    } on FormatException {
      return const MalformedJson();
    }

    for (final field in ['version', 'type', 'payload']) {
      if (!json.containsKey(field)) return MissingRequiredField(field);
    }

    final version = json['version'];
    if (version is! int) return const MalformedJson();
    if (version > BharosaEnvelope.currentVersion) {
      return UnsupportedVersion(version);
    }

    final type = json['type'];
    if (type is! String ||
        (type != 'provider' && type != 'list' && type != 'backup')) {
      return UnknownType(type?.toString() ?? 'null');
    }

    if ((type == 'provider' || type == 'list') &&
        bytes.length > maxSharingBytes) {
      return const FileTooLarge();
    }

    final payload = json['payload'];
    if (payload is! Map<String, dynamic>) return const MalformedJson();

    if (type == 'provider') {
      for (final field in ['id', 'name', 'categoryId']) {
        if (!payload.containsKey(field)) {
          return MissingRequiredField('payload.$field');
        }
      }
    }

    if (type == 'backup') {
      for (final field in ['categories', 'providers']) {
        if (!payload.containsKey(field)) {
          return MissingRequiredField('payload.$field');
        }
      }
      if (payload['categories'] is! List || payload['providers'] is! List) {
        return const MalformedJson();
      }
    }

    return null;
  }
}
