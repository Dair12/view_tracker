import '../models/theme_preference.dart';

/// App settings that are kept on the device and survive restarts.
abstract interface class SettingsRepository {
  /// The saved theme, read synchronously so the first frame already uses it.
  ThemePreference get themePreference;

  Future<void> setThemePreference(ThemePreference preference);
}

/// Error thrown by a [SettingsRepository], with a message that is safe to
/// show to the user.
class SettingsRepositoryException implements Exception {
  const SettingsRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}
