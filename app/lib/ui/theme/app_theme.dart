import 'package:material_ui/material_ui.dart';

import 'app_colors.dart';
import 'filled_field_border.dart';

/// Material 3 light and dark themes: neutral surfaces, one orange accent,
/// pill shapes and the Reddit Sans font.
///
/// Colours are defined only here and in [AppColors]; widgets read them from
/// `Theme.of(context).colorScheme` or `AppColors.of(context)`.
abstract final class AppTheme {
  static const _fontFamily = 'Reddit Sans';

  /// Letters that Reddit Sans does not have.
  static const _fontFallback = ['Onest Cyrillic'];

  static final ThemeData light = _build(_lightColors, AppColors.light);
  static final ThemeData dark = _build(_darkColors, AppColors.dark);

  static const _lightColors = ColorScheme(
    brightness: Brightness.light,
    primary: Color(0xFFD23A00),
    onPrimary: Color(0xFFFFFFFF),
    // Neutral grey behind pills, fields and quiet buttons.
    secondary: Color(0xFF10181B),
    onSecondary: Color(0xFFFFFFFF),
    secondaryContainer: Color(0xFFE9EDF0),
    onSecondaryContainer: Color(0xFF10181B),
    // Plan to Watch.
    tertiary: Color(0xFF0A5DAD),
    onTertiary: Color(0xFFFFFFFF),
    error: Color(0xFFB3131C),
    onError: Color(0xFFFFFFFF),
    surface: Color(0xFFFFFFFF),
    onSurface: Color(0xFF10181B),
    onSurfaceVariant: Color(0xFF5C6C74),
    surfaceContainerLowest: Color(0xFFFFFFFF),
    // Bottom sheets.
    surfaceContainerLow: Color(0xFFFFFFFF),
    surfaceContainer: Color(0xFFFFFFFF),
    surfaceContainerHigh: Color(0xFFE9EDF0),
    surfaceContainerHighest: Color(0xFFE9EDF0),
    outline: Color(0xFF7A8B94),
    outlineVariant: Color(0xFFE2E7E9),
    inverseSurface: Color(0xFF10181B),
    onInverseSurface: Color(0xFFFFFFFF),
    inversePrimary: Color(0xFFFF8A5C),
  );

  static const _darkColors = ColorScheme(
    brightness: Brightness.dark,
    primary: Color(0xFFD23A00),
    onPrimary: Color(0xFFFFFFFF),
    secondary: Color(0xFFF2F6F7),
    onSecondary: Color(0xFF10181B),
    secondaryContainer: Color(0xFF242B2F),
    onSecondaryContainer: Color(0xFFF7F9FA),
    tertiary: Color(0xFF0A5DAD),
    onTertiary: Color(0xFFFFFFFF),
    error: Color(0xFFFF8A8A),
    onError: Color(0xFF3B0508),
    surface: Color(0xFF0B0F11),
    onSurface: Color(0xFFF7F9FA),
    onSurfaceVariant: Color(0xFF93A3AA),
    surfaceContainerLowest: Color(0xFF0B0F11),
    surfaceContainerLow: Color(0xFF171C20),
    surfaceContainer: Color(0xFF171C20),
    surfaceContainerHigh: Color(0xFF242B2F),
    surfaceContainerHighest: Color(0xFF242B2F),
    outline: Color(0xFF7A8B94),
    outlineVariant: Color(0xFF262B2E),
    inverseSurface: Color(0xFFF2F6F7),
    onInverseSurface: Color(0xFF10181B),
    inversePrimary: Color(0xFFD23A00),
  );

  static const _textTheme = TextTheme(
    // Movie title on the details page.
    headlineMedium: TextStyle(
      fontSize: 25,
      height: 1.25,
      letterSpacing: 0,
      fontWeight: FontWeight.w800,
    ),
    // Wordmark, sheet title, movie title in the editor.
    titleLarge: TextStyle(
      fontSize: 20,
      height: 1.25,
      letterSpacing: 0,
      fontWeight: FontWeight.w800,
    ),
    // Movie titles in lists, messages.
    titleMedium: TextStyle(
      fontSize: 17,
      height: 1.3,
      letterSpacing: 0,
      fontWeight: FontWeight.w700,
    ),
    // Section headings.
    titleSmall: TextStyle(
      fontSize: 15,
      height: 1.3,
      letterSpacing: 0,
      fontWeight: FontWeight.w700,
    ),
    bodyLarge: TextStyle(fontSize: 16, height: 1.4, letterSpacing: 0),
    bodyMedium: TextStyle(fontSize: 14, height: 1.38, letterSpacing: 0),
    bodySmall: TextStyle(fontSize: 13, height: 1.35, letterSpacing: 0),
    // Buttons and selectors.
    labelLarge: TextStyle(
      fontSize: 14,
      height: 1.3,
      letterSpacing: 0,
      fontWeight: FontWeight.w700,
    ),
    // Pills.
    labelMedium: TextStyle(
      fontSize: 13,
      height: 1.3,
      letterSpacing: 0,
      fontWeight: FontWeight.w700,
    ),
    labelSmall: TextStyle(
      fontSize: 12,
      height: 1.3,
      letterSpacing: 0,
      fontWeight: FontWeight.w500,
    ),
  );

  static ThemeData _build(ColorScheme colors, AppColors appColors) {
    final base = ThemeData(
      useMaterial3: true,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
      colorScheme: colors,
      fontFamily: _fontFamily,
      fontFamilyFallback: _fontFallback,
      textTheme: _textTheme,
      extensions: [appColors],
    );
    final text = base.textTheme;

    return base.copyWith(
      scaffoldBackgroundColor: colors.surface,
      appBarTheme: AppBarThemeData(
        backgroundColor: colors.surface,
        foregroundColor: colors.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleSpacing: 16,
        titleTextStyle: text.titleMedium?.copyWith(fontSize: 19),
      ),
      dividerTheme: DividerThemeData(
        color: colors.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(horizontal: 20),
          textStyle: text.titleSmall,
          shape: const StadiumBorder(),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: appColors.accent,
          textStyle: text.labelLarge,
          shape: const StadiumBorder(),
        ),
      ),
      inputDecorationTheme: InputDecorationThemeData(
        filled: true,
        fillColor: colors.surfaceContainerHigh,
        floatingLabelBehavior: FloatingLabelBehavior.always,
        contentPadding: const EdgeInsets.fromLTRB(16, 9, 16, 9),
        labelStyle: text.bodyLarge?.copyWith(color: colors.onSurfaceVariant),
        floatingLabelStyle: WidgetStateTextStyle.resolveWith(
          (states) => text.bodyLarge!.copyWith(
            fontWeight: FontWeight.w500,
            color: states.contains(WidgetState.error)
                ? colors.error
                : colors.onSurfaceVariant,
          ),
        ),
        hintStyle: text.bodyLarge?.copyWith(color: colors.onSurfaceVariant),
        helperStyle: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
        counterStyle: text.bodySmall?.copyWith(color: colors.onSurfaceVariant),
        errorStyle: text.bodySmall?.copyWith(color: colors.error),
        border: const FilledFieldBorder(),
        enabledBorder: const FilledFieldBorder(),
        disabledBorder: const FilledFieldBorder(),
        focusedBorder: FilledFieldBorder(
          borderSide: BorderSide(color: appColors.accent, width: 2),
        ),
        errorBorder: FilledFieldBorder(
          borderSide: BorderSide(color: colors.error, width: 2),
        ),
        focusedErrorBorder: FilledFieldBorder(
          borderSide: BorderSide(color: colors.error, width: 2),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.surfaceContainerHigh,
        selectedColor: colors.inverseSurface,
        showCheckmark: false,
        side: BorderSide.none,
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
        labelStyle: text.labelLarge?.copyWith(color: colors.onSurface),
      ),
      listTileTheme: ListTileThemeData(
        iconColor: colors.onSurfaceVariant,
        titleTextStyle: text.bodyLarge?.copyWith(
          fontWeight: FontWeight.w600,
          height: 1.3,
        ),
        subtitleTextStyle: text.bodySmall?.copyWith(
          color: colors.onSurfaceVariant,
        ),
      ),
      switchTheme: SwitchThemeData(
        thumbColor: const WidgetStatePropertyAll(Colors.white),
        // An empty icon keeps the thumb at full size when the switch is off.
        thumbIcon: const WidgetStatePropertyAll(Icon(null)),
        trackColor: WidgetStateProperty.resolveWith((states) {
          if (states.contains(WidgetState.disabled)) {
            return colors.surfaceContainerHigh;
          }
          return states.contains(WidgetState.selected)
              ? colors.primary
              : appColors.switchOff;
        }),
        trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
      radioTheme: RadioThemeData(
        // Selected: an orange disc with a white centre.
        fillColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.onPrimary
              : colors.outline,
        ),
        backgroundColor: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? colors.primary
              : Colors.transparent,
        ),
        side: WidgetStateBorderSide.resolveWith(
          (states) => BorderSide(
            width: 2,
            color: states.contains(WidgetState.selected)
                ? colors.primary
                : colors.outline,
          ),
        ),
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 64,
        elevation: 0,
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        // The filled icon and bold label mark the current tab.
        indicatorColor: Colors.transparent,
        iconTheme: WidgetStateProperty.resolveWith(
          (states) => IconThemeData(
            size: 24,
            color: states.contains(WidgetState.selected)
                ? colors.onSurface
                : colors.onSurfaceVariant,
          ),
        ),
        labelTextStyle: WidgetStateProperty.resolveWith(
          (states) => states.contains(WidgetState.selected)
              ? text.labelSmall!.copyWith(
                  color: colors.onSurface,
                  fontWeight: FontWeight.w700,
                )
              : text.labelSmall!.copyWith(color: colors.onSurfaceVariant),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        dragHandleColor: appColors.switchOff,
        dragHandleSize: const Size(36, 4),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: colors.inverseSurface,
        actionTextColor: colors.inversePrimary,
        contentTextStyle: text.labelLarge?.copyWith(
          color: colors.onInverseSurface,
        ),
        insetPadding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(12)),
        ),
      ),
      progressIndicatorTheme: ProgressIndicatorThemeData(
        color: appColors.accent,
        linearTrackColor: colors.surfaceContainerHigh,
        linearMinHeight: 3,
      ),
    );
  }
}
