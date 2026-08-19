import 'dart:async';
import 'dart:typed_data';

import 'package:flutter/services.dart';

class FileIntentHandler {
  static const _channel = MethodChannel('app.bharosahai/file_intent');
  static final _controller = StreamController<Uint8List>.broadcast();
  static Uint8List? _pendingInitialFile;

  static Stream<Uint8List> get stream => _controller.stream;

  static Future<void> initialize() async {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'onNewFile') {
        final data = call.arguments;
        _controller.add(_toUint8List(data));
      }
    });

    final data = await _channel.invokeMethod<dynamic>('getInitialFile');
    if (data != null) {
      _pendingInitialFile = _toUint8List(data);
    }
  }

  static Uint8List? consumeInitialFile() {
    final bytes = _pendingInitialFile;
    _pendingInitialFile = null;
    return bytes;
  }

  static Uint8List _toUint8List(dynamic data) {
    if (data is Uint8List) return data;
    if (data is List<dynamic>) return Uint8List.fromList(data.cast<int>());
    return Uint8List(0);
  }
}
