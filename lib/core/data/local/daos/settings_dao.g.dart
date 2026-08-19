// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'settings_dao.dart';

// ignore_for_file: type=lint
mixin _$SettingsDaoMixin on DatabaseAccessor<AppDatabase> {
  $AppPreferencesTableTable get appPreferencesTable =>
      attachedDatabase.appPreferencesTable;
  $ShareSettingsTableTable get shareSettingsTable =>
      attachedDatabase.shareSettingsTable;
  SettingsDaoManager get managers => SettingsDaoManager(this);
}

class SettingsDaoManager {
  final _$SettingsDaoMixin _db;
  SettingsDaoManager(this._db);
  $$AppPreferencesTableTableTableManager get appPreferencesTable =>
      $$AppPreferencesTableTableTableManager(
        _db.attachedDatabase,
        _db.appPreferencesTable,
      );
  $$ShareSettingsTableTableTableManager get shareSettingsTable =>
      $$ShareSettingsTableTableTableManager(
        _db.attachedDatabase,
        _db.shareSettingsTable,
      );
}
