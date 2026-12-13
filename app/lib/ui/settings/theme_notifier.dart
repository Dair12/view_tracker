import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/theme_preference.dart';
import '../../data/repository/settings_repository.dart';
import '../../di/providers.dart';

/// The theme the app uses, as chosen in Settings.
final themePreferenceProvider =
    NotifierProvider<ThemePreferenceNotifier, ThemePreference>(
      ThemePreferenceNotifier.new,
    );

class ThemePreferenceNotifier extends Notifier<ThemePreference> {
  @override
  ThemePreference build() =>
      ref.watch(settingsRepositoryProvider).themePreference;

  /// Applies [preference] at once and saves it for the next launch.
  ///
  /// Returns an error message when saving failed; the theme still applies
  /// until the app is closed. Returns `null` on success.
  Future<String?> select(ThemePreference preference) async {
    if (preference == state) return null;
    state = preference;
    try {
      await ref.read(settingsRepositoryProvider).setThemePreference(preference);
      return null;
    } on SettingsRepositoryException catch (e) {
      return e.message;
    }
  }
}
