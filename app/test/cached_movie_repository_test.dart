import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:view_tracker/data/local/app_database.dart';
import 'package:view_tracker/data/models/movie.dart';
import 'package:view_tracker/data/models/movie_detail.dart';
import 'package:view_tracker/data/models/movie_discovery.dart';
import 'package:view_tracker/data/models/movie_genre.dart';
import 'package:view_tracker/data/models/movie_page.dart';
import 'package:view_tracker/data/repository/cached_movie_repository.dart';
import 'package:view_tracker/data/repository/movie_repository.dart';

void main() {
  late AppDatabase db;
  late _FakeRemote remote;
  late DateTime now;
  late CachedMovieRepository repository;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    remote = _FakeRemote();
    now = DateTime(2026, 12, 13, 10, 30);
    repository = CachedMovieRepository(remote, db, clock: () => now);
  });

  tearDown(() => db.close());

  List<int> ids(MoviePage page) => [for (final m in page.results) m.id];

  test(
    'Online, a Popular page is saved and returned from the database',
    () async {
      remote.pages[1] = _page(1, [3, 1, 2], totalPages: 7);

      final page = await repository.getPopularMovies();

      expect(ids(page), [3, 1, 2]);
      expect(page.results.first.title, 'Movie 3');
      expect(page.totalPages, 7);
      expect(page.cachedAt, isNull);
      final saved = await db.select(db.feedItems).get();
      expect(saved.map((item) => item.movieId), [3, 1, 2]);
    },
  );

  test(
    'Offline, the saved page is returned with the time it was saved',
    () async {
      remote.pages[1] = _page(1, [1, 2], totalPages: 50);
      remote.pages[2] = _page(2, [3, 4], totalPages: 50);
      await repository.getPopularMovies();
      await repository.getPopularMovies(page: 2);

      remote.offline = true;
      now = DateTime(2026, 12, 14);
      final first = await repository.getPopularMovies();
      final second = await repository.getPopularMovies(page: 2);

      expect(ids(first), [1, 2]);
      expect(first.cachedAt, DateTime(2026, 12, 13, 10, 30));
      // Only the saved pages can be scrolled to offline.
      expect(first.totalPages, 2);
      expect(ids(second), [3, 4]);
    },
  );

  test('Offline without a saved page, the TMDB error is passed on', () async {
    remote.offline = true;

    expect(
      repository.getPopularMovies(),
      throwsA(
        isA<MovieRepositoryException>().having(
          (e) => e.message,
          'message',
          'No internet connection.',
        ),
      ),
    );
  });

  test('Refreshing page 1 drops later pages from the old ranking', () async {
    remote.pages[1] = _page(1, [1, 2]);
    remote.pages[2] = _page(2, [3, 4]);
    await repository.getPopularMovies();
    await repository.getPopularMovies(page: 2);

    remote.pages[1] = _page(1, [5, 1]);
    await repository.getPopularMovies();
    remote.offline = true;

    expect(ids(await repository.getPopularMovies()), [5, 1]);
    expect(
      repository.getPopularMovies(page: 2),
      throwsA(isA<MovieRepositoryException>()),
    );
  });

  test(
    'A Popular summary keeps runtime and genres saved from details',
    () async {
      final now = DateTime(2026, 12, 1);
      await db.upsertMovie(
        MovieDetail(
          id: 1,
          title: 'Old title',
          overview: '',
          posterPath: null,
          releaseDate: null,
          voteAverage: 0,
          runtime: 120,
          genres: const [MovieGenre(id: 18, name: 'Drama')],
        ),
        now,
      );

      remote.pages[1] = _page(1, [1]);
      await repository.getPopularMovies();

      final row = await (db.select(
        db.movies,
      )..where((movie) => movie.id.equals(1))).getSingle();
      expect(row.title, 'Movie 1');
      expect(row.runtime, 120);
      expect(jsonDecode(row.genreJson), [
        {'id': 18, 'name': 'Drama'},
      ]);
    },
  );

  test('Filtered queries are not cached', () async {
    remote.discoverPage = _page(1, [9]);

    final page = await repository.discoverMovies(
      MovieDiscovery(genreIds: {18}),
    );

    expect(ids(page), [9]);
    expect(await db.select(db.feedItems).get(), isEmpty);
  });
}

MoviePage _page(int page, List<int> movieIds, {int totalPages = 10}) =>
    MoviePage(
      page: page,
      totalPages: totalPages,
      totalResults: totalPages * 20,
      results: [
        for (final id in movieIds)
          Movie.fromJson({'id': id, 'title': 'Movie $id'}),
      ],
    );

class _FakeRemote implements MovieRepository {
  @override
  Future<MoviePage> searchMovies(String query, {int page = 1}) =>
      throw UnimplementedError();

  final pages = <int, MoviePage>{};
  MoviePage? discoverPage;
  bool offline = false;

  @override
  Future<MoviePage> getPopularMovies({int page = 1}) async {
    if (offline) {
      throw const MovieRepositoryException('No internet connection.');
    }
    return pages[page]!;
  }

  @override
  Future<MoviePage> discoverMovies(
    MovieDiscovery discovery, {
    int page = 1,
  }) async => discoverPage!;

  @override
  Future<List<MovieGenre>> getMovieGenres() => throw UnimplementedError();

  @override
  Future<MovieDetail> getMovieDetails(int movieId) =>
      throw UnimplementedError();
}
