/// The app language the user picked in Settings.
///
/// Stored by its [name] (`system`, `english` or `russian`).
enum AppLanguage {
  /// Follow the device language, or English when it is not translated.
  system(null),
  english('en'),
  russian('ru');

  const AppLanguage(this.code);

  /// ISO 639-1 code, or `null` for [system].
  final String? code;

  /// The language stored as [value], or [system] when nothing valid is
  /// stored.
  static AppLanguage fromStorage(String? value) =>
      values.asNameMap()[value] ?? system;
}
