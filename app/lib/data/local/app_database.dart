import 'dart:convert';

import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import '../models/library_status.dart';
import '../models/movie.dart';
import '../models/movie_detail.dart';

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

/// The order of a cached catalog feed (e.g. Popular), one row per movie.
/// Movie metadata lives in [Movies]; a refresh replaces a page atomically.
@DataClassName('FeedItemRow')
class FeedItems extends Table {
  /// Feed name, e.g. `popular`.
  TextColumn get category => text()();

  /// TMDB page number, starting at 1.
  IntColumn get page => integer()();

  /// Position within the page, starting at 0.
  IntColumn get position => integer()();
  IntColumn get movieId => integer().references(Movies, #id)();
  DateTimeColumn get fetchedAt => dateTime()();

  @override
  Set<Column<Object>> get primaryKey => {category, page, position};
}

/// Stores [LibraryStatus] as `watched`, `plan_to_watch` or `dropped`.
class LibraryStatusConverter extends TypeConverter<LibraryStatus, String> {
  const LibraryStatusConverter();

  @override
  LibraryStatus fromSql(String fromDb) => LibraryStatus.fromDb(fromDb);

  @override
  String toSql(LibraryStatus value) => value.dbValue;
}

@DriftDatabase(tables: [Movies, LibraryEntries, FeedItems])
class AppDatabase extends _$AppDatabase {
  /// Opens the on-device database, or [executor] when given (e.g. an
  /// in-memory database in tests).
  AppDatabase([QueryExecutor? executor])
    : super(
        executor ??
            driftDatabase(
              name: 'view_tracker',
              // The app and the background task use the database at the
              // same time; they share one connection instead of competing.
              native: const DriftNativeOptions(shareAcrossIsolates: true),
              web: DriftWebOptions(
                sqlite3Wasm: Uri.parse('sqlite3.wasm'),
                driftWorker: Uri.parse('drift_worker.js'),
              ),
            ),
      );

  /// v1: movies, library_entries. v2: feed_items (offline catalog cache).
  @override
  int get schemaVersion => 2;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) => m.createAll(),
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(feedItems);
      }
    },
    beforeOpen: (details) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// Inserts or refreshes cached movie metadata. A plain [Movie] summary
  /// does not erase runtime or genres saved earlier from a [MovieDetail].
  Future<void> upsertMovie(Movie movie, DateTime now) {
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
    return into(movies).insert(row, onConflict: DoUpdate((_) => row));
  }
}

extension MovieRowMapping on MovieRow {
  /// The movie summary the UI shows in lists.
  Movie toMovie() => Movie(
    id: id,
    title: title,
    overview: overview,
    posterPath: posterPath,
    releaseDate: releaseDate,
    // Same default as the TMDB JSON parser.
    voteAverage: voteAverage ?? 0.0,
  );
}
