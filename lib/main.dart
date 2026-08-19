import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app.dart';
import 'platform/file_intent/file_intent_handler.dart';

void main() {
  runZonedGuarded(() async {
    WidgetsFlutterBinding.ensureInitialized();
    FlutterError.onError = FlutterError.presentError;
    await FileIntentHandler.initialize();
    runApp(const ProviderScope(child: BharosaApp()));
  }, (error, stack) {
    debugPrint('Uncaught error: $error\n$stack');
  });
}
