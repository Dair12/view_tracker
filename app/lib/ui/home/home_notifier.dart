import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/movie_discovery.dart';
import '../../data/models/movie_genre.dart';
import '../../data/models/movie_page.dart';
import '../../data/repository/movie_repository.dart';
import '../../di/language_providers.dart';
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

final homeClockProvider = Provider<DateTime Function()>((ref) => DateTime.now);

final cachedPopularPreviewProvider = FutureProvider.autoDispose<HomeState?>((
  ref,
) async {
  final repository = ref.watch(movieRepositoryProvider);
  if (repository is! PopularFeedCache) return null;
  final page = await (repository as PopularFeedCache).readCachedPopularPage(1);
  return page == null ? null : HomeState.fromFirstPage(page);
});

/// Loads one Home query, keeping its pagination separate from other queries.
class HomeNotifier extends AsyncNotifier<HomeState> {
  HomeNotifier(this.discovery);

  static const _freshFor = Duration(hours: 1);
  static const _retryAfter = Duration(minutes: 1);

  final MovieDiscovery discovery;
  DateTime? _lastFirstPageCompletedAt;

  @override
  Future<HomeState> build() async {
    final requestRef = ref;
    final now = ref.watch(homeClockProvider);
    try {
      final first = await _getPage(ref.watch(movieRepositoryProvider), 1);
      return HomeState.fromFirstPage(first);
    } finally {
      if (requestRef.mounted) _lastFirstPageCompletedAt = now();
    }
  }

  Future<MoviePage> _getPage(MovieRepository repository, int page) =>
      discovery == MovieDiscovery.defaults
      ? repository.getPopularMovies(page: page)
      : repository.discoverMovies(discovery, page: page);

  /// Reloads the list from page 1 while keeping the current movies on screen.
  Future<void> refresh() async {
    if (!state.isLoading) ref.invalidateSelf();
    try {
      await future;
    } catch (_) {
      // The error is exposed through `state`; the RefreshIndicator only
      // needs to know that loading finished.
    }
  }

  /// Rechecks the first page on resume when its results need updating.
  Future<void> refreshIfStale() async {
    final current = state;
    if (current.isLoading ||
        (!current.hasError && current.value?.isLoadingMore == true)) {
      return;
    }

    final lastCompletedAt = _lastFirstPageCompletedAt;
    if (lastCompletedAt == null) return;

    final retrying = current.hasError || current.value?.cachedAt != null;
    final age = ref.read(homeClockProvider)().difference(lastCompletedAt);
    if (age.isNegative || age >= (retrying ? _retryAfter : _freshFor)) {
      await refresh();
    }
  }

  /// Fetches the next page and adds it to the list.
  ///
  /// Does nothing while the first page or another page is loading, or when
  /// there are no more pages.
  Future<void> loadNextPage() async {
    final current = state.value;
    if (state.isLoading ||
        state.hasError ||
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
          ref.read(appLocalizationsProvider).errorLoadMore,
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
