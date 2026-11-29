import '../models/movie.dart';

/// Source of movie data for the UI layer.
///
/// The UI depends only on this interface, never on the HTTP client.
abstract interface class MovieRepository {
  Future<List<Movie>> getPopularMovies({int page = 1});
}

/// Error thrown by a [MovieRepository], with a message that is safe to
/// show to the user.
class MovieRepositoryException implements Exception {
  const MovieRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}
