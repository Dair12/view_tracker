import 'package:view_tracker/data/models/app_language.dart';
import 'package:view_tracker/data/models/theme_preference.dart';
import 'package:view_tracker/data/repository/settings_repository.dart';

/// In-memory [SettingsRepository] for tests.
class FakeSettingsRepository implements SettingsRepository {
  FakeSettingsRepository([this.themePreference = ThemePreference.system]);

  @override
  ThemePreference themePreference;

  @override
  AppLanguage language = AppLanguage.system;

  @override
  bool backgroundSyncEnabled = false;

  /// When `true`, saving throws like a full or broken storage would.
  bool failSaving = false;

  @override
  Future<void> setThemePreference(ThemePreference preference) async {
    if (failSaving) {
      throw const SettingsRepositoryException('Could not save the theme.');
    }
    themePreference = preference;
  }

  @override
  Future<void> setLanguage(AppLanguage language) async {
    if (failSaving) {
      throw const SettingsRepositoryException('Could not save the language.');
    }
    this.language = language;
  }

  @override
  Future<void> setBackgroundSyncEnabled(bool enabled) async {
    if (failSaving) {
      throw const SettingsRepositoryException('Could not save the setting.');
    }
    backgroundSyncEnabled = enabled;
  }
}
