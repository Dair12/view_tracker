import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/repository/movie_repository.dart';
import '../../di/providers.dart';
import 'home_state.dart';

/// Screen state for the Home screen: popular movies, loaded page by page.
class HomeNotifier extends AsyncNotifier<HomeState> {
  @override
  Future<HomeState> build() async {
    final first = await ref.watch(movieRepositoryProvider).getPopularMovies();
    return HomeState.fromFirstPage(first);
  }

  /// Reloads the list from page 1 while keeping the current movies on screen.
  Future<void> refresh() async {
    ref.invalidateSelf();
    try {
      await future;
    } catch (_) {
      // The error is exposed through `state`; the RefreshIndicator only
      // needs to know that loading finished.
    }
  }

  /// Fetches the next page and adds it to the list.
  ///
  /// Does nothing while the first page or another page is loading, or when
  /// there are no more pages.
  Future<void> loadNextPage() async {
    final current = state.value;
    if (state.isLoading ||
        current == null ||
        current.isLoadingMore ||
        !current.hasMore) {
      return;
    }

    state = AsyncData(current.startLoadingMore());
    try {
      final next = await ref
          .read(movieRepositoryProvider)
          .getPopularMovies(page: current.page + 1);
      // A refresh during the request rebuilds the provider and unmounts this
      // ref; the old page no longer belongs to the list, so drop it.
      if (!ref.mounted) return;
      state = AsyncData(current.appendPage(next));
    } on MovieRepositoryException catch (e) {
      if (!ref.mounted) return;
      state = AsyncData(current.failLoadingMore(e.message));
    } catch (_) {
      if (!ref.mounted) return;
      state = AsyncData(
        current.failLoadingMore('Could not load more movies. Please try again.'),
      );
    }
  }
}

/// Automatic retry is disabled so a failure stays visible until the user
/// taps "Retry".
final homeNotifierProvider = AsyncNotifierProvider<HomeNotifier, HomeState>(
  HomeNotifier.new,
  retry: (retryCount, error) => null,
);
