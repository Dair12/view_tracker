import 'package:material_ui/material_ui.dart';

import '../../data/models/theme_preference.dart';
import '../../l10n/l10n.dart';

/// How a [ThemePreference] is applied and shown in the UI.
extension ThemePreferenceUi on ThemePreference {
  ThemeMode get themeMode => switch (this) {
    ThemePreference.system => ThemeMode.system,
    ThemePreference.light => ThemeMode.light,
    ThemePreference.dark => ThemeMode.dark,
  };

  String label(AppLocalizations l10n) => switch (this) {
    ThemePreference.system => l10n.themeSystem,
    ThemePreference.light => l10n.themeLight,
    ThemePreference.dark => l10n.themeDark,
  };

  String description(AppLocalizations l10n) => switch (this) {
    ThemePreference.system => l10n.themeSystemHint,
    ThemePreference.light => l10n.themeLightHint,
    ThemePreference.dark => l10n.themeDarkHint,
  };

  IconData get icon => switch (this) {
    ThemePreference.system => Icons.brightness_auto_outlined,
    ThemePreference.light => Icons.light_mode_outlined,
    ThemePreference.dark => Icons.dark_mode_outlined,
  };
}
