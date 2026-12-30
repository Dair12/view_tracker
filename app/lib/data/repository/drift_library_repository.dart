import 'package:drift/drift.dart';

import '../../l10n/l10n.dart';
import '../local/app_database.dart';
import '../models/library_item.dart';
import '../models/library_status.dart';
import '../models/movie.dart';
import 'library_repository.dart';

/// [LibraryRepository] backed by the local Drift (SQLite) database.
class DriftLibraryRepository implements LibraryRepository {
  DriftLibraryRepository(this._db, {this._l10n = englishL10n});

  final AppDatabase _db;
  final L10nReader _l10n;

  JoinedSelectStatement<HasResultSet, dynamic> _entriesWithMovies() =>
      _db.select(_db.libraryEntries).join([
        innerJoin(
          _db.movies,
          _db.movies.id.equalsExp(_db.libraryEntries.movieId),
        ),
      ]);

  @override
  Stream<List<LibraryItem>> watchLibrary({LibraryStatus? status}) {
    final entries = _db.libraryEntries;
    final movies = _db.movies;
    final query = _entriesWithMovies();
    if (status != null) {
      query.where(entries.status.equalsValue(status));
    }
    query.orderBy([
      OrderingTerm.desc(entries.updatedAt),
      OrderingTerm.asc(movies.title),
    ]);

    return query.watch().map((rows) => rows.map(_toItem).toList());
  }

  LibraryItem _toItem(TypedResult row) {
    final entry = row.readTable(_db.libraryEntries);
    return LibraryItem(
      movie: row.readTable(_db.movies).toMovie(),
      status: entry.status,
      favorite: entry.favorite,
      updatedAt: entry.updatedAt,
      personalRating: entry.personalRating,
      note: entry.note,
    );
  }

  @override
  Stream<LibraryStatus?> watchStatus(int movieId) {
    final query = _db.select(_db.libraryEntries)
      ..where((entry) => entry.movieId.equals(movieId));
    return query.watchSingleOrNull().map((row) => row?.status);
  }

  @override
  Future<LibraryItem?> getEntry(int movieId) async {
    try {
      final result =
          await (_entriesWithMovies()
                ..where(_db.libraryEntries.movieId.equals(movieId)))
              .getSingleOrNull();
      return result == null ? null : _toItem(result);
    } on Exception {
      throw LibraryRepositoryException(_l10n().errorLoadEntry);
    }
  }

  @override
  Future<void> saveMovie(Movie movie, LibraryStatus status) =>
      _save(movie, status);

  @override
  Future<void> saveEntry(
    Movie movie,
    LibraryStatus status, {
    required bool favorite,
    int? personalRating,
    String? note,
  }) async {
    if (personalRating != null && (personalRating < 1 || personalRating > 10)) {
      throw LibraryRepositoryException(_l10n().errorRatingRange);
    }
    if (note != null && note.length > 500) {
      throw LibraryRepositoryException(_l10n().errorNoteTooLong);
    }
    await _save(
      movie,
      status,
      favorite: Value(favorite),
      personalRating: Value(personalRating),
      note: Value(note == null || note.trim().isEmpty ? null : note),
    );
  }

  Future<void> _save(
    Movie movie,
    LibraryStatus status, {
    Value<bool> favorite = const Value.absent(),
    Value<int?> personalRating = const Value.absent(),
    Value<String?> note = const Value.absent(),
  }) async {
    final now = DateTime.now();
    final changes = LibraryEntriesCompanion(
      status: Value(status),
      favorite: favorite,
      personalRating: personalRating,
      note: note,
      updatedAt: Value(now),
    );
    try {
      await _db.transaction(() async {
        await _db.upsertMovie(movie, now);
        await _db
            .into(_db.libraryEntries)
            .insert(
              changes.copyWith(movieId: Value(movie.id)),
              onConflict: DoUpdate((_) => changes),
            );
      });
    } on Exception {
      throw LibraryRepositoryException(_l10n().errorSaveMovie);
    }
  }

  @override
  Future<void> removeEntry(int movieId) async {
    try {
      await (_db.delete(
        _db.libraryEntries,
      )..where((entry) => entry.movieId.equals(movieId))).go();
    } on Exception {
      throw LibraryRepositoryException(_l10n().errorRemoveMovie);
    }
  }
}
