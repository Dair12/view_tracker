import 'package:shared_preferences/shared_preferences.dart';

import '../../l10n/l10n.dart';
import '../models/app_language.dart';
import '../models/theme_preference.dart';
import 'settings_repository.dart';

/// [SettingsRepository] backed by `shared_preferences` (key-value storage).
class SharedPrefsSettingsRepository implements SettingsRepository {
  SharedPrefsSettingsRepository(this._preferences, {this._l10n = englishL10n});

  static const themeModeKey = 'theme_mode';
  static const languageKey = 'language';
  static const backgroundSyncKey = 'background_refresh_enabled';

  final SharedPreferences _preferences;
  final L10nReader _l10n;

  @override
  ThemePreference get themePreference =>
      ThemePreference.fromStorage(_preferences.getString(themeModeKey));

  @override
  Future<void> setThemePreference(ThemePreference preference) => _save(
    () => _preferences.setString(themeModeKey, preference.name),
    (l10n) => l10n.errorSaveTheme,
  );

  @override
  AppLanguage get language =>
      AppLanguage.fromStorage(_preferences.getString(languageKey));

  @override
  Future<void> setLanguage(AppLanguage language) => _save(
    () => _preferences.setString(languageKey, language.name),
    (l10n) => l10n.errorSaveLanguage,
  );

  @override
  bool get backgroundSyncEnabled =>
      _preferences.getBool(backgroundSyncKey) ?? false;

  @override
  Future<void> setBackgroundSyncEnabled(bool enabled) => _save(
    () => _preferences.setBool(backgroundSyncKey, enabled),
    (l10n) => l10n.errorSaveSetting,
  );

  Future<void> _save(
    Future<bool> Function() write,
    String Function(AppLocalizations l10n) error,
  ) async {
    bool saved;
    try {
      saved = await write();
    } on Exception {
      saved = false;
    }
    if (!saved) throw SettingsRepositoryException(error(_l10n()));
  }
}
