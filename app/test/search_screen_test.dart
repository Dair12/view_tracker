import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:view_tracker/data/models/library_item.dart';
import 'package:view_tracker/data/models/library_status.dart';
import 'package:view_tracker/data/models/movie.dart';
import 'package:view_tracker/data/models/movie_detail.dart';
import 'package:view_tracker/data/models/movie_discovery.dart';
import 'package:view_tracker/data/models/movie_genre.dart';
import 'package:view_tracker/data/models/movie_page.dart';
import 'package:view_tracker/data/repository/library_repository.dart';
import 'package:view_tracker/data/repository/movie_repository.dart';
import 'package:view_tracker/di/providers.dart';
import 'package:view_tracker/main.dart';
import 'package:view_tracker/ui/movie_details/movie_details_screen.dart';
import 'package:view_tracker/ui/widgets/movie_list_item.dart';

import 'fakes/fake_settings_repository.dart';
import 'helpers/phone_screen.dart';

const _debounce = Duration(milliseconds: 350);

void main() {
  testWidgets('Search shows results only after the user stops typing', (
    tester,
  ) async {
    final movies = _MovieRepository();
    await _openSearch(tester, movies);
    expect(find.text('Type a movie title to search'), findsOneWidget);

    await tester.enterText(find.byType(TextField), 'avatar');
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(movies.queries, isEmpty);

    await tester.pump(_debounce);
    expect(movies.queries, ['avatar']);

    movies.respond('avatar', ['Avatar']);
    await tester.pump();
    expect(find.text('Avatar'), findsOneWidget);
    expect(find.byType(MovieListItem), findsOneWidget);
  });

  testWidgets('Typing again keeps the last results under a progress bar', (
    tester,
  ) async {
    final movies = _MovieRepository();
    await _openSearch(tester, movies);
    await tester.enterText(find.byType(TextField), 'avatar');
    await tester.pump(_debounce);
    movies.respond('avatar', ['Avatar']);
    await tester.pump();

    await tester.enterText(find.byType(TextField), 'avatar 2');
    await tester.pump();
    expect(find.text('Avatar'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsOneWidget);

    await tester.pump(_debounce);
    movies.respond('avatar 2', ['Avatar: The Way of Water']);
    await tester.pump();
    expect(find.text('Avatar: The Way of Water'), findsOneWidget);
    expect(find.byType(LinearProgressIndicator), findsNothing);
  });

  testWidgets('A failed search shows Retry, which searches again', (
    tester,
  ) async {
    final movies = _MovieRepository();
    await _openSearch(tester, movies);
    await tester.enterText(find.byType(TextField), 'avatar');
    await tester.pump(_debounce);
    movies.fail('avatar', 'No internet connection.');
    await tester.pump();
    expect(find.text('No internet connection.'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pump();
    expect(movies.queries, ['avatar', 'avatar']);

    movies.respond('avatar', ['Avatar']);
    await tester.pump();
    expect(find.text('Avatar'), findsOneWidget);
  });

  testWidgets('A search with no matches says so', (tester) async {
    final movies = _MovieRepository();
    await _openSearch(tester, movies);
    await tester.enterText(find.byType(TextField), 'zzzz');
    await tester.pump(_debounce);
    movies.respond('zzzz', []);
    await tester.pump();

    expect(find.text('No movies found for "zzzz"'), findsOneWidget);
  });

  testWidgets('Tapping a result opens its details and Back returns', (
    tester,
  ) async {
    usePhoneScreen(tester);
    final movies = _MovieRepository();
    await _openSearch(tester, movies);
    await tester.enterText(find.byType(TextField), 'avatar');
    await tester.pump(_debounce);
    movies.respond('avatar', ['Avatar']);
    await tester.pump();

    await tester.tap(find.text('Avatar'));
    await tester.pumpAndSettle();
    expect(find.byType(MovieDetailsScreen), findsOneWidget);
    expect(movies.detailIds, [1]);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.byType(MovieDetailsScreen), findsNothing);
    expect(find.text('Avatar'), findsOneWidget);
  });
}

Future<void> _openSearch(WidgetTester tester, _MovieRepository movies) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(FakeSettingsRepository()),
        movieRepositoryProvider.overrideWithValue(movies),
        libraryRepositoryProvider.overrideWithValue(_LibraryRepository()),
      ],
      child: const ViewTrackerApp(),
    ),
  );
  await tester.pumpAndSettle();
  await tester.tap(find.byTooltip('Search movies'));
  await tester.pumpAndSettle();
}

/// Answers each search only when the test says so.
class _MovieRepository implements MovieRepository {
  final queries = <String>[];
  final detailIds = <int>[];
  final _pending = <String, Completer<MoviePage>>{};

  @override
  Future<MoviePage> searchMovies(String query, {int page = 1}) {
    queries.add(query);
    return (_pending[query] = Completer<MoviePage>()).future;
  }

  void respond(String query, List<String> titles) {
    _pending
        .remove(query)!
        .complete(
          MoviePage(
            page: 1,
            totalPages: 1,
            totalResults: titles.length,
            results: [
              for (final (i, title) in titles.indexed)
                Movie.fromJson({'id': i + 1, 'title': title}),
            ],
          ),
        );
  }

  void fail(String query, String message) =>
      _pending.remove(query)!.completeError(MovieRepositoryException(message));

  @override
  Future<MoviePage> getPopularMovies({int page = 1}) async =>
      const MoviePage(page: 1, totalPages: 1, totalResults: 0, results: []);

  @override
  Future<MoviePage> discoverMovies(MovieDiscovery discovery, {int page = 1}) =>
      throw UnimplementedError();

  @override
  Future<List<MovieGenre>> getMovieGenres() async => const [];

  @override
  Future<MovieDetail> getMovieDetails(int movieId) async {
    detailIds.add(movieId);
    return MovieDetail.fromJson({'id': movieId, 'title': 'Avatar'});
  }
}

class _LibraryRepository extends Fake implements LibraryRepository {
  @override
  Stream<List<LibraryItem>> watchLibrary({LibraryStatus? status}) =>
      Stream.value(const []);

  @override
  Stream<LibraryStatus?> watchStatus(int movieId) => Stream.value(null);

  @override
  Future<void> saveMovie(Movie movie, LibraryStatus status) async {}

  @override
  Future<void> removeEntry(int movieId) async {}
}
