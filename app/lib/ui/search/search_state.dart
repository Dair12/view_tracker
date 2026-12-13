import '../../data/models/movie.dart';

/// Everything the Search screen shows.
///
/// [movies] keeps the last results while a new search is waiting or
/// loading, so the list does not flash empty on every keystroke.
class SearchState {
  const SearchState({
    this.query = '',
    this.movies = const [],
    this.isLoading = false,
    this.error,
  });

  /// The trimmed text the user typed; empty before the first search.
  final String query;
  final List<Movie> movies;

  /// `true` from the first keystroke until the search for [query] finishes.
  final bool isLoading;

  /// Message to show when the search for [query] failed, otherwise `null`.
  final String? error;
}
