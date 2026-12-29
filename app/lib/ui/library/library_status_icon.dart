import 'package:material_ui/material_ui.dart';

import '../../data/models/library_status.dart';
import '../theme/app_colors.dart';

extension LibraryStatusIcon on LibraryStatus {
  /// Icon shown next to [LibraryStatus.label].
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
