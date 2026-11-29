import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/movie.dart';
import '../../di/providers.dart';

/// Screen state for the Home screen: the list of popular movies.
class HomeNotifier extends AsyncNotifier<List<Movie>> {
  @override
  Future<List<Movie>> build() {
    return ref.watch(movieRepositoryProvider).getPopularMovies();
  }

  /// Reloads the list while keeping the current movies on screen.
  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } catch (_) {
      // The error is exposed through `state`; the RefreshIndicator only
      // needs to know that loading finished.
    }
  }
}

/// Automatic retry is disabled so a failure stays visible until the user
/// taps "Retry".
final homeNotifierProvider = AsyncNotifierProvider<HomeNotifier, List<Movie>>(
  HomeNotifier.new,
  retry: (retryCount, error) => null,
);
