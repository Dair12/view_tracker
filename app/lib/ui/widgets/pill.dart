import 'package:material_ui/material_ui.dart';

import '../theme/app_colors.dart';

/// Small rounded label, such as a rating, a genre or a library status.
class Pill extends StatelessWidget {
  const Pill({
    super.key,
    required this.label,
    this.icon,
    this.iconColor,
    this.labelColor,
    this.color,
  });

  /// A label with the orange star used for every TMDB rating.
  Pill.rating(BuildContext context, {super.key, required this.label, this.color})
    : icon = Icons.star_rounded,
      iconColor = AppColors.of(context).accent,
      labelColor = null;

  final String label;
  final IconData? icon;
  final Color? iconColor;
  final Color? labelColor;

  /// Background; a neutral grey by default.
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return DecoratedBox(
      decoration: ShapeDecoration(
        color: color ?? colors.surfaceContainerHigh,
        shape: const StadiumBorder(),
      ),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: iconColor ?? colors.onSurface),
              const SizedBox(width: 5),
            ],
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: labelColor ?? colors.onSurface,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
