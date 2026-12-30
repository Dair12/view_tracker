import '../models/app_language.dart';
import '../models/theme_preference.dart';

/// App settings that are kept on the device and survive restarts.
abstract interface class SettingsRepository {
  /// The saved theme, read synchronously so the first frame already uses it.
  ThemePreference get themePreference;

  Future<void> setThemePreference(ThemePreference preference);

  /// The saved language, read synchronously like [themePreference].
  AppLanguage get language;

  Future<void> setLanguage(AppLanguage language);

  /// Whether the daily background refresh is turned on. Off by default.
  bool get backgroundSyncEnabled;

  Future<void> setBackgroundSyncEnabled(bool enabled);
}

/// Error thrown by a [SettingsRepository], with a message that is safe to
/// show to the user.
class SettingsRepositoryException implements Exception {
  const SettingsRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}
