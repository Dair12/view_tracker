import 'package:material_ui/material_ui.dart';

import '../../data/models/theme_preference.dart';

/// How a [ThemePreference] is applied and shown in the UI.
extension ThemePreferenceUi on ThemePreference {
  ThemeMode get themeMode => switch (this) {
    ThemePreference.system => ThemeMode.system,
    ThemePreference.light => ThemeMode.light,
    ThemePreference.dark => ThemeMode.dark,
  };

  String get label => switch (this) {
    ThemePreference.system => 'System default',
    ThemePreference.light => 'Light',
    ThemePreference.dark => 'Dark',
  };

  String get description => switch (this) {
    ThemePreference.system => "Follow the phone's dark theme setting",
    ThemePreference.light => 'Always use the light theme',
    ThemePreference.dark => 'Always use the dark theme',
  };

  IconData get icon => switch (this) {
    ThemePreference.system => Icons.brightness_auto_outlined,
    ThemePreference.light => Icons.light_mode_outlined,
    ThemePreference.dark => Icons.dark_mode_outlined,
  };
}
