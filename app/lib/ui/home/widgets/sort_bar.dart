import 'package:material_ui/material_ui.dart';

import '../../../l10n/l10n.dart';
import '../../../data/models/movie_discovery.dart';
import '../movie_discovery_ui.dart';

/// Line under the Home app bar: names the current order, counts the active
/// filters and opens the filter sheet.
class SortBar extends StatelessWidget implements PreferredSizeWidget {
  const SortBar({
    super.key,
    required this.discovery,
    required this.onTap,
    required this.height,
  });

  /// Height that fits the label at the current text size.
  static double heightFor(BuildContext context) =>
      MediaQuery.textScalerOf(context).scale(20) + 28;

  final MovieDiscovery discovery;
  final VoidCallback onTap;
  final double height;

  @override
  Size get preferredSize => Size.fromHeight(height);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final color = theme.colorScheme.onSurfaceVariant;
    final changes = discovery.changeCount;

    return SizedBox(
      height: height,
      child: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(color: theme.colorScheme.outlineVariant),
          ),
        ),
        child: Align(
          alignment: AlignmentDirectional.centerStart,
          child: Tooltip(
            message: context.l10n.filterAndSortMovies,
            child: InkWell(
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  height: height,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.tune, size: 19, color: color),
                      const SizedBox(width: 8),
                      Flexible(
                        child: Text(
                          discovery.sort.label(context.l10n),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.labelLarge?.copyWith(
                            color: color,
                          ),
                        ),
                      ),
                      if (changes > 0) ...[
                        const SizedBox(width: 7),
                        _Count(changes),
                      ],
                      const SizedBox(width: 6),
                      Icon(
                        Icons.keyboard_arrow_down_rounded,
                        size: 20,
                        color: color,
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Count extends StatelessWidget {
  const _Count(this.value);

  final int value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      constraints: const BoxConstraints(minWidth: 20, minHeight: 20),
      padding: const EdgeInsets.symmetric(horizontal: 5),
      decoration: ShapeDecoration(
        color: theme.colorScheme.primary,
        shape: const StadiumBorder(),
      ),
      child: Center(
        widthFactor: 1,
        heightFactor: 1,
        child: Text(
          '$value',
          semanticsLabel: context.l10n.filterChanges(value),
          style: theme.textTheme.labelSmall?.copyWith(
            color: theme.colorScheme.onPrimary,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }
}
