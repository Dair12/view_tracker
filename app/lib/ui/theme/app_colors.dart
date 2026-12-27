import 'package:material_ui/material_ui.dart';

/// Colours of the design that have no role in Material's [ColorScheme].
///
/// Read them with `AppColors.of(context)`.
@immutable
class AppColors extends ThemeExtension<AppColors> {
  const AppColors({
    required this.accent,
    required this.planToWatch,
    required this.bodyText,
    required this.switchOff,
  });

  static const light = AppColors(
    accent: Color(0xFFD23A00),
    planToWatch: Color(0xFF0A5DAD),
    bodyText: Color(0xFF333D42),
    switchOff: Color(0xFF7A8B94),
  );

  static const dark = AppColors(
    accent: Color(0xFFFF6A33),
    planToWatch: Color(0xFF7DB0FF),
    bodyText: Color(0xFFC8D1D5),
    switchOff: Color(0xFF7A8B94),
  );

  /// Orange text and icons: the wordmark, rating stars, "Watched".
  /// Lighter than [ColorScheme.primary] on dark, where it has to be read.
  final Color accent;

  /// Blue text and icon of the "Plan to Watch" status.
  final Color planToWatch;

  /// Longer text: overviews, the synopsis, notes.
  final Color bodyText;

  /// Track of a switch that is off, and the sheet's drag handle.
  final Color switchOff;

  static AppColors of(BuildContext context) =>
      Theme.of(context).extension<AppColors>()!;

  @override
  AppColors copyWith({
    Color? accent,
    Color? planToWatch,
    Color? bodyText,
    Color? switchOff,
  }) => AppColors(
    accent: accent ?? this.accent,
    planToWatch: planToWatch ?? this.planToWatch,
    bodyText: bodyText ?? this.bodyText,
    switchOff: switchOff ?? this.switchOff,
  );

  @override
  AppColors lerp(AppColors? other, double t) {
    if (other == null) return this;
    return AppColors(
      accent: Color.lerp(accent, other.accent, t)!,
      planToWatch: Color.lerp(planToWatch, other.planToWatch, t)!,
      bodyText: Color.lerp(bodyText, other.bodyText, t)!,
      switchOff: Color.lerp(switchOff, other.switchOff, t)!,
    );
  }
}
