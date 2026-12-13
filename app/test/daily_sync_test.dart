import 'package:flutter_test/flutter_test.dart';
import 'package:view_tracker/background/daily_sync.dart';
import 'package:view_tracker/data/models/library_item.dart';
import 'package:view_tracker/data/models/library_status.dart';
import 'package:view_tracker/data/models/movie.dart';
import 'package:view_tracker/data/models/movie_detail.dart';
import 'package:view_tracker/data/models/movie_discovery.dart';
import 'package:view_tracker/data/models/movie_genre.dart';
import 'package:view_tracker/data/models/movie_page.dart';
import 'package:view_tracker/data/repository/library_repository.dart';
import 'package:view_tracker/data/repository/movie_repository.dart';

import 'fakes/fake_background.dart';

void main() {
  late _MovieRepository movies;
  late _LibraryRepository library;
  late FakeNotificationService notifications;

  setUp(() {
    movies = _MovieRepository();
    library = _LibraryRepository();
    notifications = FakeNotificationService();
  });

  Future<DailySyncResult> run() => runDailySync(
    movies: movies,
    library: library,
    notifications: notifications,
  );

  test('Refreshes Popular and reminds about Plan to Watch movies', () async {
    library.planned = ['Dune', 'Arrival'];

    final result = await run();

    expect(movies.requests, 1);
    expect(library.requestedStatus, LibraryStatus.planToWatch);
    expect(notifications.reminders, [
      ['Dune', 'Arrival'],
    ]);
    expect(
      result,
      isA<DailySyncDone>()
          .having((r) => r.savedMovies, 'savedMovies', 2)
          .having((r) => r.planToWatch, 'planToWatch', 2),
    );
  });

  test('Shows no reminder when Plan to Watch is empty', () async {
    final result = await run();

    expect(notifications.reminders, isEmpty);
    expect(result, isA<DailySyncDone>());
  });

  test('Fails and does not remind when TMDB cannot be reached', () async {
    library.planned = ['Dune'];
    movies.error = const MovieRepositoryException('No internet connection.');

    final result = await run();

    expect(
      result,
      isA<DailySyncFailed>().having(
        (r) => r.message,
        'message',
        'No internet connection.',
      ),
    );
    expect(notifications.reminders, isEmpty);
  });

  test('A page served from the offline cache counts as a failure', () async {
    movies.cachedAt = DateTime(2026, 12, 13);

    expect(await run(), isA<DailySyncFailed>());
  });

  test('A broken notification does not fail the saved refresh', () async {
    library.planned = ['Dune'];
    notifications.failShowing = true;

    expect(await run(), isA<DailySyncDone>());
  });
}

class _MovieRepository implements MovieRepository {
  @override
  Future<MoviePage> searchMovies(String query, {int page = 1}) =>
      throw UnimplementedError();

  int requests = 0;
  MovieRepositoryException? error;
  DateTime? cachedAt;

  @override
  Future<MoviePage> getPopularMovies({int page = 1}) async {
    requests++;
    if (error case final error?) throw error;
    return MoviePage(
      page: 1,
      totalPages: 1,
      totalResults: 2,
      results: [
        Movie.fromJson({'id': 1, 'title': 'One'}),
        Movie.fromJson({'id': 2, 'title': 'Two'}),
      ],
      cachedAt: cachedAt,
    );
  }

  @override
  Future<MoviePage> discoverMovies(MovieDiscovery discovery, {int page = 1}) =>
      throw UnimplementedError();

  @override
  Future<List<MovieGenre>> getMovieGenres() => throw UnimplementedError();

  @override
  Future<MovieDetail> getMovieDetails(int movieId) =>
      throw UnimplementedError();
}

class _LibraryRepository extends Fake implements LibraryRepository {
  List<String> planned = [];
  LibraryStatus? requestedStatus;

  @override
  Stream<List<LibraryItem>> watchLibrary({LibraryStatus? status}) {
    requestedStatus = status;
    return Stream.value([
      for (final (i, title) in planned.indexed)
        LibraryItem(
          movie: Movie.fromJson({'id': i + 1, 'title': title}),
          status: LibraryStatus.planToWatch,
          favorite: false,
          updatedAt: DateTime(2026, 12, 13),
        ),
    ]);
  }

  @override
  Stream<LibraryStatus?> watchStatus(int movieId) => throw UnimplementedError();

  @override
  Future<void> saveMovie(Movie movie, LibraryStatus status) =>
      throw UnimplementedError();

  @override
  Future<void> removeEntry(int movieId) => throw UnimplementedError();
}
