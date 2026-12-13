/// The app theme the user picked in Settings.
///
/// Stored by its [name] (`system`, `light` or `dark`).
enum ThemePreference {
  /// Follow the phone's dark theme setting.
  system,
  light,
  dark;

  /// The preference stored as [value], or [system] when nothing valid is
  /// stored.
  static ThemePreference fromStorage(String? value) =>
      values.asNameMap()[value] ?? system;
}
