import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/local/daos/category_dao.dart';
import '../data/local/daos/provider_dao.dart';
import '../data/local/daos/settings_dao.dart';
import '../data/local/database/app_database.dart' hide Provider;
import '../data/local/database/local_category_repository.dart';
import '../data/local/database/local_provider_repository.dart';
import '../data/local/database/local_settings_repository.dart';
import '../domain/entities/settings.dart';
import '../domain/repositories/category_repository.dart';
import '../domain/repositories/provider_repository.dart';
import '../domain/repositories/settings_repository.dart';
import '../sharing/builder/backup_payload_builder.dart';
import '../../platform/file_intent/file_intent_handler.dart';

final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

final categoryDaoProvider = Provider<CategoryDao>((ref) {
  return CategoryDao(ref.watch(appDatabaseProvider));
});

final providerDaoProvider = Provider<ProviderDao>((ref) {
  return ProviderDao(ref.watch(appDatabaseProvider));
});

final settingsDaoProvider = Provider<SettingsDao>((ref) {
  return SettingsDao(ref.watch(appDatabaseProvider));
});

final categoryRepositoryProvider = Provider<CategoryRepository>((ref) {
  return LocalCategoryRepository(ref.watch(categoryDaoProvider));
});

final providerRepositoryProvider = Provider<ServiceProviderRepository>((ref) {
  return LocalProviderRepository(ref.watch(providerDaoProvider));
});

final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return LocalSettingsRepository(ref.watch(settingsDaoProvider));
});

// Task 9 — dynamic theme
final appPreferencesProvider = StreamProvider<AppPreferences>((ref) {
  return ref.watch(settingsRepositoryProvider).watchAppPreferences();
});

final backupPayloadBuilderProvider = Provider<BackupPayloadBuilder>((ref) {
  return BackupPayloadBuilder(
    ref.watch(categoryRepositoryProvider),
    ref.watch(providerRepositoryProvider),
  );
});

// M2 — incoming file from Android intent
final incomingFileProvider = StateProvider<Uint8List?>((ref) => null);

// M3 — incoming backup file for restore
final incomingBackupProvider = StateProvider<Uint8List?>((ref) => null);

final fileIntentStreamProvider = StreamProvider<Uint8List>((ref) {
  return FileIntentHandler.stream;
});
