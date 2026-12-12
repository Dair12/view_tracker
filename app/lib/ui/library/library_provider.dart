import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/library_item.dart';
import '../../data/models/library_status.dart';
import '../../di/providers.dart';

/// The status chip selected on the Library page; `null` means All.
final libraryFilterProvider = NotifierProvider<LibraryFilter, LibraryStatus?>(
  LibraryFilter.new,
);

class LibraryFilter extends Notifier<LibraryStatus?> {
  @override
  LibraryStatus? build() => null;

  void select(LibraryStatus? status) => state = status;
}

/// Saved movies with [LibraryStatus] (or all of them when `null`), updated
/// live from the database. Automatic retry is disabled so a failure stays
/// visible until the user taps "Retry".
final libraryItemsProvider = StreamProvider.autoDispose
    .family<List<LibraryItem>, LibraryStatus?>(
      (ref, status) =>
          ref.watch(libraryRepositoryProvider).watchLibrary(status: status),
      retry: (_, _) => null,
    );
