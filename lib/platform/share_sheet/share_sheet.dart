import 'dart:io';

import 'package:share_plus/share_plus.dart';

class ShareSheet {
  static Future<void> shareFile(File file) async {
    await Share.shareXFiles(
      [XFile(file.path, mimeType: 'application/vnd.bharosa-hai')],
    );
  }
}
