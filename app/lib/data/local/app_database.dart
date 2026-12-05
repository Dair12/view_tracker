import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../models/library_status.dart';

part 'app_database.g.dart';

/// Cached TMDB movie metadata. Refreshing it never touches personal fields,
/// which live in [LibraryEntries].
@DataClassName('MovieRow')
class Movies extends Table {
  /// TMDB movie ID.
  IntColumn get id => integer()();
  TextColumn get title => text()();
  TextColumn get overview => text().withDefault(const Constant(''))();
  TextColumn get posterPath => text().nullable()();
  TextColumn get releaseDate => text().nullable()();
  IntColumn get runtime => integer().nullable()();
  RealColumn get voteAverage => real().nullable()();

  /// JSON list of `{id, name}` genre objects.
  TextColumn get genreJson => text().withDefault(const Constant('[]'))();
  DateTimeColumn get fetchedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// The user's personal record for a saved movie.
@DataClassName('LibraryEntryRow')
class LibraryEntries extends Table {
  IntColumn get movieId => integer().references(Movies, #id)();
  TextColumn get status => text().map(const LibraryStatusConverter())();
  BoolColumn get favorite => boolean().withDefault(const Constant(false))();
  // Drift reads this self-reference at build time to create a CHECK constraint.
  IntColumn get personalRating =>
      // ignore: recursive_getters
      integer().nullable().check(personalRating.isBetweenValues(1, 10))();
  TextColumn get note => text().nullable().withLength(max: 500)();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {movieId};
}

/// Stores [LibraryStatus] as `watched`, `plan_to_watch` or `dropped`.
class LibraryStatusConverter extends TypeConverter<LibraryStatus, String> {
  const LibraryStatusConverter();

  @override
  LibraryStatus fromSql(String fromDb) => LibraryStatus.fromDb(fromDb);

  @override
  String toSql(LibraryStatus value) => value.dbValue;
}

@DriftDatabase(tables: [Movies, LibraryEntries])
class AppDatabase extends _$AppDatabase {
  /// Opens the on-device database, or [executor] when given (e.g. an
  /// in-memory database in tests).
  AppDatabase([QueryExecutor? executor])
    : super(executor ?? driftDatabase(name: 'view_tracker'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
