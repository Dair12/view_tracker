import '../models/movie_detail.dart';
import '../models/movie_discovery.dart';
import '../models/movie_genre.dart';
import '../models/movie_page.dart';

/// Source of movie data for the UI layer.
///
/// The UI depends only on this interface, never on the HTTP client.
abstract interface class MovieRepository {
  /// Returns one page of popular movies, including paging info
  /// ([MoviePage.page], [MoviePage.totalPages]) so callers can load more.
  Future<MoviePage> getPopularMovies({int page = 1});

  /// Returns matching movies in the requested order. The bounded popularity
  /// filter returns all of its results on the first page.
  Future<MoviePage> discoverMovies(MovieDiscovery discovery, {int page = 1});

  /// Returns movies whose title matches [query]. Results are not cached:
  /// search needs a connection.
  Future<MoviePage> searchMovies(String query, {int page = 1});

  Future<List<MovieGenre>> getMovieGenres();

  /// Returns the full record for a TMDB movie ID.
  Future<MovieDetail> getMovieDetails(int movieId);
}

/// A local Popular feed read that can complete while the API refreshes.
abstract interface class PopularFeedCache {
  Future<MoviePage?> readCachedPopularPage(int page);
}

/// Error thrown by a [MovieRepository], with a message that is safe to
/// show to the user.
class MovieRepositoryException implements Exception {
  const MovieRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}
