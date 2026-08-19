import 'package:drift/drift.dart';

import '../database/app_database.dart';
import '../tables/tables.dart';

part 'settings_dao.g.dart';

@DriftAccessor(tables: [AppPreferencesTable, ShareSettingsTable])
class SettingsDao extends DatabaseAccessor<AppDatabase>
    with _$SettingsDaoMixin {
  SettingsDao(super.db);

  Stream<AppPreferencesTableData> watchAppPreferences() {
    return (select(appPreferencesTable)..where((t) => t.id.equals(0)))
        .watchSingle();
  }

  Future<void> saveAppPreferences(AppPreferencesTableCompanion entry) =>
      into(appPreferencesTable).insertOnConflictUpdate(entry);

  Stream<ShareSettingsTableData> watchShareSettings() {
    return (select(shareSettingsTable)..where((t) => t.id.equals(0)))
        .watchSingle();
  }

  Future<void> saveShareSettings(ShareSettingsTableCompanion entry) =>
      into(shareSettingsTable).insertOnConflictUpdate(entry);
}
