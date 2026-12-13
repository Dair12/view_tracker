import '../models/library_item.dart';
import '../models/library_status.dart';
import '../models/movie.dart';

/// The user's personal movie library, stored on the device.
///
/// The UI depends only on this interface, never on the database.
abstract interface class LibraryRepository {
  /// Emits the saved movies now and after every change, most recently
  /// updated first. When [status] is given, only movies with that status.
  Stream<List<LibraryItem>> watchLibrary({LibraryStatus? status});

  /// Emits the saved status of [movieId] now and after every change;
  /// `null` means the movie is not in the library.
  Stream<LibraryStatus?> watchStatus(int movieId);

  /// Reads one saved entry with its local movie metadata for editing.
  Future<LibraryItem?> getEntry(int movieId);

  /// Saves [movie] to the library with [status], or changes the status of
  /// an already saved movie. Favorite, rating and note are kept.
  Future<void> saveMovie(Movie movie, LibraryStatus status);

  /// Creates or replaces the personal fields. A null rating or note clears it.
  Future<void> saveEntry(
    Movie movie,
    LibraryStatus status, {
    required bool favorite,
    int? personalRating,
    String? note,
  });

  /// Removes [movieId] from the library. Cached movie metadata is kept.
  Future<void> removeEntry(int movieId);
}

/// Error thrown by a [LibraryRepository], with a message that is safe to
/// show to the user.
class LibraryRepositoryException implements Exception {
  const LibraryRepositoryException(this.message);

  final String message;

  @override
  String toString() => message;
}
