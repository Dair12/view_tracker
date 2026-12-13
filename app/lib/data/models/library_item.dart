import 'library_status.dart';
import 'movie.dart';

/// A saved movie together with the user's personal library record.
class LibraryItem {
  const LibraryItem({
    required this.movie,
    required this.status,
    required this.favorite,
    required this.updatedAt,
    this.personalRating,
    this.note,
  });

  /// Cached movie metadata.
  final Movie movie;
  final LibraryStatus status;
  final bool favorite;
  final int? personalRating;
  final String? note;

  /// When the library entry last changed.
  final DateTime updatedAt;
}
