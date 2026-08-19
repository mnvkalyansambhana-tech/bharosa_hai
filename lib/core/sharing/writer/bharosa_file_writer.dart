import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../schema/v1/bharosa_envelope.dart';

class BharosaFileWriter {
  const BharosaFileWriter();

  Future<File> write(BharosaEnvelope envelope, String filename) async {
    final dir = await getTemporaryDirectory();
    final shareDir = Directory('${dir.path}/bharosa_share');
    await shareDir.create(recursive: true);
    final file = File('${shareDir.path}/$filename');
    await file.writeAsString(jsonEncode(envelope.toJson()), encoding: utf8);
    return file;
  }
}
