import 'package:material_ui/material_ui.dart';

import '../../data/models/library_status.dart';

extension LibraryStatusIcon on LibraryStatus {
  /// Icon shown next to [LibraryStatus.label].
  IconData get icon => switch (this) {
    LibraryStatus.watched => Icons.check_circle_outline,
    LibraryStatus.planToWatch => Icons.schedule,
    LibraryStatus.dropped => Icons.block,
  };
}
