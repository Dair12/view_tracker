import 'package:material_ui/material_ui.dart';

import '../../l10n/l10n.dart';
import '../../data/models/library_status.dart';
import '../widgets/pill_selector.dart';
import 'library_status_icon.dart';

/// Watched / Plan to Watch / Dropped, each with its own colour.
class LibraryStatusSelector extends StatelessWidget {
  const LibraryStatusSelector({
    super.key,
    required this.selected,
    required this.onSelected,
  });

  final LibraryStatus? selected;

  /// Called with the tapped status, also when it is already selected.
  /// `null` disables the control.
  final ValueChanged<LibraryStatus>? onSelected;

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    return PillSelector<LibraryStatus>(
      selected: selected,
      onSelected: onSelected,
      options: [
        for (final status in LibraryStatus.values)
          PillOption(
            value: status,
            label: status.label(context.l10n),
            icon: status.icon,
            selectedColor: switch (status) {
              LibraryStatus.watched => colors.primary,
              LibraryStatus.planToWatch => colors.tertiary,
              LibraryStatus.dropped => colors.inverseSurface,
            },
            onSelectedColor: switch (status) {
              LibraryStatus.watched => colors.onPrimary,
              LibraryStatus.planToWatch => colors.onTertiary,
              LibraryStatus.dropped => colors.onInverseSurface,
            },
          ),
      ],
    );
  }
}
