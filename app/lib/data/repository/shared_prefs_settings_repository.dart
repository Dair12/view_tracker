import 'package:shared_preferences/shared_preferences.dart';

import '../models/theme_preference.dart';
import 'settings_repository.dart';

/// [SettingsRepository] backed by `shared_preferences` (key-value storage).
class SharedPrefsSettingsRepository implements SettingsRepository {
  SharedPrefsSettingsRepository(this._preferences);

  static const themeModeKey = 'theme_mode';

  final SharedPreferences _preferences;

  @override
  ThemePreference get themePreference =>
      ThemePreference.fromStorage(_preferences.getString(themeModeKey));

  @override
  Future<void> setThemePreference(ThemePreference preference) async {
    bool saved;
    try {
      saved = await _preferences.setString(themeModeKey, preference.name);
    } on Exception {
      saved = false;
    }
    if (!saved) {
      throw const SettingsRepositoryException(
        'Could not save the theme. Please try again.',
      );
    }
  }
}
