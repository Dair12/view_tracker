import 'dart:convert';

import 'package:drift/drift.dart';

import '../local/app_database.dart';
import '../models/library_item.dart';
import '../models/library_status.dart';
import '../models/movie.dart';
import '../models/movie_detail.dart';
import 'library_repository.dart';

/// [LibraryRepository] backed by the local Drift (SQLite) database.
class DriftLibraryRepository implements LibraryRepository {
  DriftLibraryRepository(this._db);

  final AppDatabase _db;

  @override
  Stream<List<LibraryItem>> watchLibrary({LibraryStatus? status}) {
    final entries = _db.libraryEntries;
    final movies = _db.movies;
    final query = _db.select(entries).join([
      innerJoin(movies, movies.id.equalsExp(entries.movieId)),
    ]);
    if (status != null) {
      query.where(entries.status.equalsValue(status));
    }
    query.orderBy([
      OrderingTerm.desc(entries.updatedAt),
      OrderingTerm.asc(movies.title),
    ]);

    return query.watch().map(
      (rows) => [
        for (final row in rows)
          _toItem(row.readTable(entries), row.readTable(movies)),
      ],
    );
  }

  static LibraryItem _toItem(LibraryEntryRow entry, MovieRow movie) {
    return LibraryItem(
      movie: Movie(
        id: movie.id,
        title: movie.title,
        overview: movie.overview,
        posterPath: movie.posterPath,
        releaseDate: movie.releaseDate,
        // Same default as the TMDB JSON parser.
        voteAverage: movie.voteAverage ?? 0.0,
      ),
      status: entry.status,
      favorite: entry.favorite,
      updatedAt: entry.updatedAt,
    );
  }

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
    final runtime = detail == null
        ? const Value<int?>.absent()
        : Value(detail.runtime);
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
    return _db.into(_db.movies).insert(row, onConflict: DoUpdate((_) => row));
  }
}
