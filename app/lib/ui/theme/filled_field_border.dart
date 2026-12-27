import 'package:material_ui/material_ui.dart';

/// Rounded border for a filled text field whose label stays inside the box.
///
/// [OutlineInputBorder] places a floating label on the border line and cuts
/// a gap for it. This one reports [isOutline] as `false`, so the label is
/// laid out inside the fill, and always draws the whole line.
class FilledFieldBorder extends OutlineInputBorder {
  const FilledFieldBorder({
    super.borderSide = BorderSide.none,
    super.borderRadius = const BorderRadius.all(Radius.circular(16)),
  });

  @override
  bool get isOutline => false;

  @override
  FilledFieldBorder copyWith({
    BorderSide? borderSide,
    BorderRadius? borderRadius,
    double? gapPadding,
  }) => FilledFieldBorder(
    borderSide: borderSide ?? this.borderSide,
    borderRadius: borderRadius ?? this.borderRadius,
  );

  @override
  FilledFieldBorder scale(double t) => FilledFieldBorder(
    borderSide: borderSide.scale(t),
    borderRadius: borderRadius * t,
  );

  @override
  ShapeBorder? lerpFrom(ShapeBorder? a, double t) => a is FilledFieldBorder
      ? _between(a, this, t)
      : super.lerpFrom(a, t);

  @override
  ShapeBorder? lerpTo(ShapeBorder? b, double t) =>
      b is FilledFieldBorder ? _between(this, b, t) : super.lerpTo(b, t);

  static FilledFieldBorder _between(
    FilledFieldBorder a,
    FilledFieldBorder b,
    double t,
  ) => FilledFieldBorder(
    borderSide: BorderSide.lerp(a.borderSide, b.borderSide, t),
    borderRadius: BorderRadius.lerp(a.borderRadius, b.borderRadius, t)!,
  );

  @override
  void paint(
    Canvas canvas,
    Rect rect, {
    double? gapStart,
    double gapExtent = 0.0,
    double gapPercentage = 0.0,
    TextDirection? textDirection,
  }) {
    if (borderSide.style == BorderStyle.none) return;
    super.paint(canvas, rect, textDirection: textDirection);
  }
}
