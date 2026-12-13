import 'package:shared_preferences/shared_preferences.dart';

import '../models/theme_preference.dart';
import 'settings_repository.dart';

/// [SettingsRepository] backed by `shared_preferences` (key-value storage).
class SharedPrefsSettingsRepository implements SettingsRepository {
  SharedPrefsSettingsRepository(this._preferences);

  static const themeModeKey = 'theme_mode';
  static const backgroundSyncKey = 'background_refresh_enabled';

  final SharedPreferences _preferences;

  @override
  ThemePreference get themePreference =>
      ThemePreference.fromStorage(_preferences.getString(themeModeKey));

  @override
  Future<void> setThemePreference(ThemePreference preference) => _save(
    () => _preferences.setString(themeModeKey, preference.name),
    'Could not save the theme. Please try again.',
  );

  @override
  bool get backgroundSyncEnabled =>
      _preferences.getBool(backgroundSyncKey) ?? false;

  @override
  Future<void> setBackgroundSyncEnabled(bool enabled) => _save(
    () => _preferences.setBool(backgroundSyncKey, enabled),
    'Could not save the setting. Please try again.',
  );

  Future<void> _save(Future<bool> Function() write, String error) async {
    bool saved;
    try {
      saved = await write();
    } on Exception {
      saved = false;
    }
    if (!saved) throw SettingsRepositoryException(error);
  }
}
