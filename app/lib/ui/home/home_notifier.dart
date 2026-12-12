import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/movie_discovery.dart';
import '../../data/models/movie_genre.dart';
import '../../data/models/movie_page.dart';
import '../../data/repository/movie_repository.dart';
import '../../di/providers.dart';
import 'home_state.dart';

final homeDiscoveryProvider = NotifierProvider<HomeDiscovery, MovieDiscovery>(
  HomeDiscovery.new,
);

class HomeDiscovery extends Notifier<MovieDiscovery> {
  @override
  MovieDiscovery build() => MovieDiscovery.defaults;

  void apply(MovieDiscovery discovery) => state = discovery;
}

final movieGenresProvider = FutureProvider<List<MovieGenre>>(
  (ref) => ref.watch(movieRepositoryProvider).getMovieGenres(),
  retry: (_, _) => null,
);

/// Loads one Home query, keeping its pagination separate from other queries.
class HomeNotifier extends AsyncNotifier<HomeState> {
  HomeNotifier(this.discovery);

  final MovieDiscovery discovery;

  @override
  Future<HomeState> build() async {
    final first = await _getPage(ref.watch(movieRepositoryProvider), 1);
    return HomeState.fromFirstPage(first);
  }

  Future<MoviePage> _getPage(MovieRepository repository, int page) =>
      discovery == MovieDiscovery.defaults
      ? repository.getPopularMovies(page: page)
      : repository.discoverMovies(discovery, page: page);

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

    final requestRef = ref;
    state = AsyncData(current.startLoadingMore());
    try {
      final next = await _getPage(
        requestRef.read(movieRepositoryProvider),
        current.page + 1,
      );
      // A refresh or disposal replaces this request's ref.
      if (!requestRef.mounted) return;
      state = AsyncData(current.appendPage(next));
    } on MovieRepositoryException catch (e) {
      if (!requestRef.mounted) return;
      state = AsyncData(current.failLoadingMore(e.message));
    } catch (_) {
      if (!requestRef.mounted) return;
      state = AsyncData(
        current.failLoadingMore(
          'Could not load more movies. Please try again.',
        ),
      );
    }
  }
}

/// Automatic retry is disabled so a failure stays visible until the user
/// taps "Retry".
final homeNotifierProvider = AsyncNotifierProvider.autoDispose
    .family<HomeNotifier, HomeState, MovieDiscovery>(
      HomeNotifier.new,
      retry: (retryCount, error) => null,
    );
