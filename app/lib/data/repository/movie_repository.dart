import '../models/movie_detail.dart';
import '../models/movie_page.dart';

/// Source of movie data for the UI layer.
///
/// The UI depends only on this interface, never on the HTTP client.
abstract interface class MovieRepository {
  /// Returns one page of popular movies, including paging info
  /// ([MoviePage.page], [MoviePage.totalPages]) so callers can load more.
  Future<MoviePage> getPopularMovies({int page = 1});

  /// Returns the full record for a TMDB movie ID.
  Future<MovieDetail> getMovieDetails(int movieId);
}

/// Error thrown by a [MovieRepository], with a message that is safe to
/// show to the user.
class MovieRepositoryException implements Exception {
  const MovieRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}
