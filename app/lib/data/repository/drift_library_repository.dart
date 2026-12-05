import 'dart:convert';

import 'package:drift/drift.dart';

import '../local/app_database.dart';
import '../models/library_status.dart';
import '../models/movie.dart';
import '../models/movie_detail.dart';
import 'library_repository.dart';

/// [LibraryRepository] backed by the local Drift (SQLite) database.
class DriftLibraryRepository implements LibraryRepository {
  DriftLibraryRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<LibraryStatus?> watchStatus(int movieId) {
    final query = _db.select(_db.libraryEntries)
      ..where((entry) => entry.movieId.equals(movieId));
    return query.watchSingleOrNull().map((row) => row?.status);
  }

  @override
  Future<void> saveMovie(Movie movie, LibraryStatus status) async {
    final now = DateTime.now();
    try {
      await _db.transaction(() async {
        await _upsertMovie(movie, now);
        await _db
            .into(_db.libraryEntries)
            .insert(
              LibraryEntriesCompanion.insert(
                movieId: Value(movie.id),
                status: status,
                updatedAt: now,
              ),
              // Change only the status; keep favorite, rating and note.
              onConflict: DoUpdate(
                (_) => LibraryEntriesCompanion(
                  status: Value(status),
                  updatedAt: Value(now),
                ),
              ),
            );
      });
    } on Exception {
      throw const LibraryRepositoryException(
        'Could not save the movie. Please try again.',
      );
    }
  }

  @override
  Future<void> removeEntry(int movieId) async {
    try {
      await (_db.delete(
        _db.libraryEntries,
      )..where((entry) => entry.movieId.equals(movieId))).go();
    } on Exception {
      throw const LibraryRepositoryException(
        'Could not remove the movie. Please try again.',
      );
    }
  }

  /// Inserts or refreshes the cached movie. A plain [Movie] summary does not
  /// erase runtime or genres saved earlier from a [MovieDetail].
  Future<void> _upsertMovie(Movie movie, DateTime now) {
    final detail = movie is MovieDetail ? movie : null;
    final runtime = detail == null ? const Value<int?>.absent() : Value(detail.runtime);
    final genreJson = detail == null
        ? const Value<String>.absent()
        : Value(jsonEncode([for (final g in detail.genres) g.toJson()]));

    final row = MoviesCompanion(
      id: Value(movie.id),
      title: Value(movie.title),
      overview: Value(movie.overview),
      posterPath: Value(movie.posterPath),
      releaseDate: Value(movie.releaseDate),
      voteAverage: Value(movie.voteAverage),
      runtime: runtime,
      genreJson: genreJson,
      fetchedAt: Value(now),
    );
    return _db
        .into(_db.movies)
        .insert(row, onConflict: DoUpdate((_) => row));
  }
}
