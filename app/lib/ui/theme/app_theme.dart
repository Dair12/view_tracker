import 'package:material_ui/material_ui.dart';

/// Material 3 light and dark themes generated from a single seed colour.
///
/// This is the only place where a colour is defined; widgets read colours
/// from `Theme.of(context).colorScheme`.
abstract final class AppTheme {
  static const Color _seed = Color(0xFF6750A4);

  static final ThemeData light = _build(Brightness.light);
  static final ThemeData dark = _build(Brightness.dark);

  static ThemeData _build(Brightness brightness) {
    return ThemeData(
      useMaterial3: true,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      colorScheme: ColorScheme.fromSeed(
        seedColor: _seed,
        brightness: brightness,
      ),
    );
  }
}
