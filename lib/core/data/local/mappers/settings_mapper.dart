import 'package:drift/drift.dart';

import '../../../domain/entities/settings.dart' as domain;
import '../database/app_database.dart';
import '../tables/tables.dart';

extension AppPrefsRowMapper on AppPreferencesTableData {
  domain.AppPreferences toDomain() => domain.AppPreferences(
        theme: domain.AppTheme.values.byName(theme),
      );
}

extension DomainAppPrefsMapper on domain.AppPreferences {
  AppPreferencesTableCompanion toCompanion() =>
      AppPreferencesTableCompanion(
        id: Value(0),
        theme: Value(theme.name),
      );
}

extension ShareSettingsRowMapper on ShareSettingsTableData {
  domain.ShareSettings toDomain() => domain.ShareSettings(
        includePhone: includePhone,
        includeNotes: includeNotes,
        includePrice: includePrice,
        includeLocation: includeLocation,
        includeRecommender: includeRecommender,
      );
}

extension DomainShareSettingsMapper on domain.ShareSettings {
  ShareSettingsTableCompanion toCompanion() =>
      ShareSettingsTableCompanion(
        id: Value(0),
        includePhone: Value(includePhone),
        includeNotes: Value(includeNotes),
        includePrice: Value(includePrice),
        includeLocation: Value(includeLocation),
        includeRecommender: Value(includeRecommender),
      );
}
