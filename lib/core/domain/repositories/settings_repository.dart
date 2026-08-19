import '../entities/settings.dart';

abstract class SettingsRepository {
  Stream<AppPreferences> watchAppPreferences();
  Future<void> saveAppPreferences(AppPreferences prefs);
  Stream<ShareSettings> watchShareSettings();
  Future<void> saveShareSettings(ShareSettings settings);
}
