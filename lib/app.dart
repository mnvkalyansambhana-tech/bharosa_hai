import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/di/providers.dart';
import 'core/domain/entities/settings.dart';
import 'platform/file_intent/file_intent_handler.dart';
import 'router.dart';

class BharosaApp extends ConsumerStatefulWidget {
  const BharosaApp({super.key});

  @override
  ConsumerState<BharosaApp> createState() => _BharosaAppState();
}

class _BharosaAppState extends ConsumerState<BharosaApp> {
  @override
  void initState() {
    super.initState();
    final initialBytes = FileIntentHandler.consumeInitialFile();
    if (initialBytes != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref.read(incomingFileProvider.notifier).state = initialBytes;
        ref.read(routerProvider).go('/receive');
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(routerProvider);

    final themeMode = ref.watch(appPreferencesProvider).maybeWhen(
          data: (prefs) => switch (prefs.theme) {
            AppTheme.light => ThemeMode.light,
            AppTheme.dark => ThemeMode.dark,
            AppTheme.system => ThemeMode.system,
          },
          orElse: () => ThemeMode.system,
        );

    ref.listen<AsyncValue<Uint8List>>(fileIntentStreamProvider, (_, next) {
      next.whenData((bytes) {
        ref.read(incomingFileProvider.notifier).state = bytes;
        router.go('/receive');
      });
    });

    return MaterialApp.router(
      title: 'Bharosa Hai',
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1B5E20),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1B5E20),
          brightness: Brightness.dark,
        ),
        useMaterial3: true,
      ),
      themeMode: themeMode,
      routerConfig: router,
    );
  }
}
