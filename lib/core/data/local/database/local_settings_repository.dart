import '../../../domain/entities/settings.dart';
import '../../../domain/repositories/settings_repository.dart';
import '../daos/settings_dao.dart';
import '../mappers/settings_mapper.dart';

class LocalSettingsRepository implements SettingsRepository {
  final SettingsDao _dao;
  LocalSettingsRepository(this._dao);

  @override
  Stream<AppPreferences> watchAppPreferences() =>
      _dao.watchAppPreferences().map((row) => row.toDomain());

  @override
  Future<void> saveAppPreferences(AppPreferences prefs) =>
      _dao.saveAppPreferences(prefs.toCompanion());

  @override
  Stream<ShareSettings> watchShareSettings() =>
      _dao.watchShareSettings().map((row) => row.toDomain());

  @override
  Future<void> saveShareSettings(ShareSettings settings) =>
      _dao.saveShareSettings(settings.toCompanion());
}
