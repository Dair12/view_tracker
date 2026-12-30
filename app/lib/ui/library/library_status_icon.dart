import 'package:material_ui/material_ui.dart';

import '../../data/models/library_status.dart';
import '../../l10n/l10n.dart';
import '../theme/app_colors.dart';

extension LibraryStatusIcon on LibraryStatus {
  String label(AppLocalizations l10n) => switch (this) {
    LibraryStatus.watched => l10n.statusWatched,
    LibraryStatus.planToWatch => l10n.statusPlanToWatch,
    LibraryStatus.dropped => l10n.statusDropped,
  };

  /// Icon shown next to [label].
  IconData get icon => switch (this) {
    LibraryStatus.watched => Icons.check_circle_outline,
    LibraryStatus.planToWatch => Icons.schedule,
    LibraryStatus.dropped => Icons.block,
  };

  /// Colour of the status written on a neutral pill.
  Color textColor(BuildContext context) => switch (this) {
    LibraryStatus.watched => AppColors.of(context).accent,
    LibraryStatus.planToWatch => AppColors.of(context).planToWatch,
    LibraryStatus.dropped => Theme.of(context).colorScheme.onSurface,
  };
}
