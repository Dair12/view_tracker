import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// One choice of a [PillSelector].
class PillOption<T> {
  const PillOption({
    required this.value,
    required this.label,
    this.icon,
    this.selectedColor,
    this.onSelectedColor,
  });

  final T value;
  final String label;
  final IconData? icon;

  /// Fill and text colours while selected; inverse neutral by default.
  final Color? selectedColor;
  final Color? onSelectedColor;
}

/// Choices on a rounded track, with a coloured pill behind the selected one.
///
/// The choices sit in a row and share spare width. When they do not fit, on
/// a very narrow screen or with enlarged text, they are stacked instead.
class PillSelector<T> extends StatelessWidget {
  const PillSelector({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
  });

  final List<PillOption<T>> options;

  /// The selected value, or `null` for none.
  final T? selected;

  /// Called with the tapped value, also when it is already selected.
  /// `null` disables the control.
  final ValueChanged<T>? onSelected;

  static const _minHeight = 48.0;
  static const _inset = 3.0;
  static const _padding = 6.0;
  static const _iconSize = 17.0;
  static const _iconGap = 4.0;

  /// Width that [option] needs on one line.
  double _naturalWidth(
    BuildContext context,
    PillOption<T> option,
    TextStyle style,
  ) {
    final painter = TextPainter(
      text: TextSpan(text: option.label, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
      maxLines: 1,
    )..layout();
    final label = painter.width.ceilToDouble();
    painter.dispose();
    final icon = option.icon == null ? 0 : _iconSize + _iconGap;
    return label + icon + 2 * _padding + 2 * _inset;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = DefaultTextStyle.of(
      context,
    ).style.merge(theme.textTheme.labelLarge);

    return LayoutBuilder(
      builder: (context, constraints) {
        final widths = [
          for (final option in options) _naturalWidth(context, option, style),
        ];
        final spare =
            constraints.maxWidth - widths.fold<double>(0, (a, b) => a + b);
        final stacked = spare < 0;

        return Material(
          color: theme.colorScheme.surfaceContainerHigh,
          shape: const RoundedRectangleBorder(
            borderRadius: BorderRadius.all(Radius.circular(_minHeight / 2)),
          ),
          clipBehavior: Clip.antiAlias,
          child: stacked
              ? Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final option in options)
                      _segment(context, option, style),
                  ],
                )
              : Row(
                  children: [
                    for (final (i, option) in options.indexed)
                      Expanded(
                        // Every choice gets its own width plus an equal part
                        // of the spare space.
                        flex: math.max(
                          1,
                          ((widths[i] + spare / options.length) * 100).round(),
                        ),
                        child: _segment(context, option, style),
                      ),
                  ],
                ),
        );
      },
    );
  }

  Widget _segment(BuildContext context, PillOption<T> option, TextStyle style) {
    final colors = Theme.of(context).colorScheme;
    final onSelected = this.onSelected;
    final isSelected = option.value == selected;
    final foreground = isSelected
        ? option.onSelectedColor ?? colors.onInverseSurface
        : colors.onSurface;

    return MergeSemantics(
      child: Semantics(
        button: true,
        enabled: onSelected != null,
        selected: isSelected,
        inMutuallyExclusiveGroup: true,
        child: InkWell(
          onTap: onSelected == null ? null : () => onSelected(option.value),
          customBorder: const StadiumBorder(),
          child: Padding(
            padding: const EdgeInsets.all(_inset),
            child: AnimatedContainer(
              duration: MediaQuery.disableAnimationsOf(context)
                  ? Duration.zero
                  : const Duration(milliseconds: 150),
              constraints: const BoxConstraints(
                minHeight: _minHeight - 2 * _inset,
              ),
              padding: const EdgeInsets.symmetric(horizontal: _padding),
              alignment: Alignment.center,
              decoration: ShapeDecoration(
                color: isSelected
                    ? option.selectedColor ?? colors.inverseSurface
                    : Colors.transparent,
                shape: const StadiumBorder(),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  if (option.icon case final icon?) ...[
                    Icon(icon, size: _iconSize, color: foreground),
                    const SizedBox(width: _iconGap),
                  ],
                  Flexible(
                    child: Text(
                      option.label,
                      textAlign: TextAlign.center,
                      style: style.copyWith(color: foreground),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
