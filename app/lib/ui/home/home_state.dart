import '../../data/models/movie.dart';
import '../../data/models/movie_page.dart';

/// Everything the Home screen shows: the movies loaded so far plus the
/// state of loading the next page.
class HomeState {
  const HomeState({
    required this.movies,
    required this.page,
    required this.totalPages,
    this.isLoadingMore = false,
    this.loadMoreError,
  });

  factory HomeState.fromFirstPage(MoviePage first) => HomeState(
    movies: _uniqueById(first.results),
    page: first.page,
    totalPages: first.totalPages,
  );

  final List<Movie> movies;

  /// The last page that was loaded.
  final int page;
  final int totalPages;

  /// `true` while the next page is being fetched.
  final bool isLoadingMore;

  /// Message to show when loading the next page failed, otherwise `null`.
  final String? loadMoreError;

  bool get hasMore => page < totalPages;

  HomeState startLoadingMore() => HomeState(
    movies: movies,
    page: page,
    totalPages: totalPages,
    isLoadingMore: true,
  );

  HomeState failLoadingMore(String message) => HomeState(
    movies: movies,
    page: page,
    totalPages: totalPages,
    loadMoreError: message,
  );

  /// Adds [next] to the end of the list.
  ///
  /// Popular-movie rankings can shift between requests, so a movie may
  /// appear on two pages; duplicates are dropped.
  HomeState appendPage(MoviePage next) => HomeState(
    movies: _uniqueById([...movies, ...next.results]),
    page: next.page,
    totalPages: next.totalPages,
  );

  static List<Movie> _uniqueById(List<Movie> movies) {
    final seen = <int>{};
    return [
      for (final movie in movies)
        if (seen.add(movie.id)) movie,
    ];
  }
}
