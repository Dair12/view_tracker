import 'package:drift/drift.dart';

import '../local/app_database.dart';
import '../models/movie.dart';
import '../models/movie_detail.dart';
import '../models/movie_discovery.dart';
import '../models/movie_genre.dart';
import '../models/movie_page.dart';
import 'movie_repository.dart';

/// [MovieRepository] that keeps the Popular feed in the local database, so
/// Home still works without a connection.
///
/// Every Popular page is fetched from [_remote], saved into the `feed_items`
/// and `movies` tables, and then read back from the database: the UI always
/// shows what is stored on the device. When TMDB cannot be reached, the
/// saved page is returned instead, with [MoviePage.cachedAt] set.
/// Filtered queries, genres and details go straight to [_remote]; details
/// also refresh the stored copy of a movie, e.g. after a language change.
class CachedMovieRepository implements MovieRepository, PopularFeedCache {
  CachedMovieRepository(this._remote, this._db, {DateTime Function()? clock})
    : _now = clock ?? DateTime.now;

  static const popularCategory = 'popular';

  final MovieRepository _remote;
  final AppDatabase _db;
  final DateTime Function() _now;

  @override
  Future<MoviePage> getPopularMovies({int page = 1}) async {
    final MoviePage remote;
    try {
      remote = await _remote.getPopularMovies(page: page);
    } on MovieRepositoryException {
      final cached = await readCachedPopularPage(page);
      if (cached == null) rethrow;
      return cached;
    }

    try {
      await _savePage(remote);
      final saved = await _readPage(remote.page);
      return MoviePage(
        page: remote.page,
        results: saved,
        totalPages: remote.totalPages,
        totalResults: remote.totalResults,
      );
    } on Exception {
      // A failed cache write must not hide movies that did load.
      return remote;
    }
  }

  /// Replaces [page] of the Popular feed. Page 1 starts a new feed, so it
  /// also drops every later page saved from an older ranking.
  Future<void> _savePage(MoviePage page) {
    final now = _now();
    final items = _db.feedItems;
    return _db.transaction(() async {
      final delete = _db.delete(items)
        ..where((item) => item.category.equals(popularCategory));
      if (page.page != 1) {
        delete.where((item) => item.page.equals(page.page));
      }
      await delete.go();

      for (final (position, movie) in page.results.indexed) {
        await _db.upsertMovie(movie, now);
        await _db
            .into(items)
            .insert(
              FeedItemsCompanion.insert(
                category: popularCategory,
                page: page.page,
                position: position,
                movieId: movie.id,
                fetchedAt: now,
              ),
            );
      }
    });
  }

  Future<List<Movie>> _readPage(int page) async {
    final rows = await _pageQuery(page).get();
    return [for (final row in rows) row.readTable(_db.movies).toMovie()];
  }

  /// The saved [page], or `null` when it was never saved or cannot be read.
  @override
  Future<MoviePage?> readCachedPopularPage(int page) async {
    try {
      final rows = await _pageQuery(page).get();
      if (rows.isEmpty) return null;

      final items = _db.feedItems;
      final lastPage = items.page.max();
      final count = items.movieId.count();
      final summary =
          await (_db.selectOnly(items)
                ..addColumns([lastPage, count])
                ..where(items.category.equals(popularCategory)))
              .getSingle();

      return MoviePage(
        page: page,
        results: [for (final row in rows) row.readTable(_db.movies).toMovie()],
        totalPages: summary.read(lastPage) ?? page,
        totalResults: summary.read(count) ?? rows.length,
        cachedAt: rows.first.readTable(items).fetchedAt,
      );
    } on Exception {
      return null;
    }
  }

  JoinedSelectStatement<HasResultSet, dynamic> _pageQuery(int page) {
    final items = _db.feedItems;
    final movies = _db.movies;
    return _db.select(items).join([
        innerJoin(movies, movies.id.equalsExp(items.movieId)),
      ])
      ..where(items.category.equals(popularCategory) & items.page.equals(page))
      ..orderBy([OrderingTerm.asc(items.position)]);
  }

  @override
  Future<MoviePage> discoverMovies(MovieDiscovery discovery, {int page = 1}) =>
      _remote.discoverMovies(discovery, page: page);

  @override
  Future<List<MovieGenre>> getMovieGenres() => _remote.getMovieGenres();

  @override
  Future<MovieDetail> getMovieDetails(int movieId) async {
    final movie = await _remote.getMovieDetails(movieId);
    try {
      await _db.transaction(() async {
        final stored = _db.select(_db.movies)
          ..where((row) => row.id.equals(movieId));
        if (await stored.getSingleOrNull() != null) {
          await _db.upsertMovie(movie, _now());
        }
      });
    } on Exception {
      // A failed cache write must not hide details that did load.
    }
    return movie;
  }

  @override
  Future<MoviePage> searchMovies(String query, {int page = 1}) =>
      _remote.searchMovies(query, page: page);
}
