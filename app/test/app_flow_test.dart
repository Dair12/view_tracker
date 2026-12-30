import 'package:dio/dio.dart';
import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:view_tracker/data/api/tmdb_api.dart';
import 'package:view_tracker/data/local/app_database.dart';
import 'package:view_tracker/data/models/movie.dart';
import 'package:view_tracker/data/models/movie_detail.dart';
import 'package:view_tracker/data/models/movie_genre.dart';
import 'package:view_tracker/data/models/movie_page.dart';
import 'package:view_tracker/di/providers.dart';
import 'package:view_tracker/main.dart';
import 'package:view_tracker/ui/movie_details/movie_details_screen.dart';
import 'package:view_tracker/ui/widgets/movie_list_item.dart';

import 'helpers/phone_screen.dart';

/// End-to-end walk through the app, as a user would do it.
///
/// Everything is real except the network: the Retrofit [TmdbApi] is
/// replaced, so the real repositories, drift database (in memory) and
/// SharedPreferences all run. The same test runs on a phone or emulator
/// from `integration_test/app_flow_test.dart`.
void main() {
  testWidgets('Browse, save, find in Library and Search, change theme, '
      'then restart offline', (tester) async {
    usePhoneScreen(tester);
    final api = _FakeTmdbApi();
    // Streams close at once, not on a later timer the test clock would skip.
    final db = AppDatabase(
      DatabaseConnection(
        NativeDatabase.memory(),
        closeStreamsSynchronously: true,
      ),
    );
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();

    Future<void> startApp() async {
      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            tmdbApiProvider.overrideWithValue(api),
            appDatabaseProvider.overrideWithValue(db),
            sharedPreferencesProvider.overrideWithValue(preferences),
          ],
          child: const ViewTrackerApp(),
        ),
      );
      await tester.pumpAndSettle();
    }

    await startApp();

    // Screen 1, Home: the Popular list comes from the API.
    expect(find.text('ViewTracker'), findsOneWidget);
    expect(_rowTitles(tester), ['Arrival', 'Dune']);

    // Screen 2, Details: open a movie and save it as Plan to Watch.
    await tester.tap(find.text('Arrival'));
    await tester.pumpAndSettle();
    expect(find.byType(MovieDetailsScreen), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
    expect(find.text('116 min'), findsOneWidget);
    await tester.ensureVisible(find.text('Plan to Watch'));
    await tester.tap(find.text('Plan to Watch'));
    await tester.pumpAndSettle();

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('ViewTracker'), findsOneWidget);

    // Screen 3, Library: the saved movie is there, read from the database.
    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    expect(find.text('My Library'), findsOneWidget);
    expect(_rowTitles(tester), ['Arrival']);
    expect(_rowText('Plan to Watch'), findsOneWidget);

    // Screen 4, Search: open it from Home and type a title.
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Search movies'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'dune');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(_rowTitles(tester), ['Dune']);
    await tester.tap(find.text('Dune'));
    await tester.pumpAndSettle();
    expect(find.text('155 min'), findsOneWidget);
    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(_rowTitles(tester), ['Dune']);

    // Screen 5, Settings: switch to the dark theme.
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();
    expect(_brightness(tester), Brightness.dark);

    // Restart the app in airplane mode: the theme, the Popular list and
    // the library all come back from the device.
    await tester.pumpWidget(const SizedBox());
    api.offline = true;
    await startApp();

    expect(_brightness(tester), Brightness.dark);
    expect(
      find.textContaining('Offline. Showing movies saved'),
      findsOneWidget,
    );
    expect(_rowTitles(tester), ['Arrival', 'Dune']);
    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    expect(_rowTitles(tester), ['Arrival']);

    // Remove the app first, so no screen still watches the database.
    await tester.pumpWidget(const SizedBox());
    await db.close();
  });
}

List<String> _rowTitles(WidgetTester tester) => [
  for (final item in tester.widgetList<MovieListItem>(
    find.byType(MovieListItem),
  ))
    item.movie.title,
];

Finder _rowText(String text) =>
    find.descendant(of: find.byType(MovieListItem), matching: find.text(text));

Brightness _brightness(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(NavigationBar))).brightness;

const _arrival = Movie(
  id: 329865,
  title: 'Arrival',
  overview: 'A linguist works with the military to talk to aliens.',
  posterPath: null,
  releaseDate: '2016-11-10',
  voteAverage: 7.6,
);
const _dune = Movie(
  id: 438631,
  title: 'Dune',
  overview: 'A noble family becomes embroiled in a war for a desert planet.',
  posterPath: null,
  releaseDate: '2021-09-15',
  voteAverage: 7.8,
);
const _runtimes = {329865: 116, 438631: 155};

/// TMDB without the network. With [offline] set, every call fails the way
/// Dio does in airplane mode.
class _FakeTmdbApi implements TmdbApi {
  bool offline = false;

  Future<T> _answer<T>(T Function() response) async {
    if (offline) {
      throw DioException.connectionError(
        requestOptions: RequestOptions(),
        reason: 'Airplane mode',
      );
    }
    return response();
  }

  MoviePage _page(List<Movie> movies) => MoviePage(
    page: 1,
    totalPages: 1,
    totalResults: movies.length,
    results: movies,
  );

  @override
  Future<MoviePage> getPopularMovies(int page, {String? language}) =>
      _answer(() => _page([_arrival, _dune]));

  @override
  Future<MoviePage> searchMovies(
    String query,
    int page, {
    bool includeAdult = false,
    String? language,
  }) => _answer(
    () => _page([
      for (final movie in [_arrival, _dune])
        if (movie.title.toLowerCase().contains(query.toLowerCase())) movie,
    ]),
  );

  @override
  Future<MovieDetail> getMovieDetails(int movieId, {String? language}) =>
      _answer(() {
        final movie = movieId == _arrival.id ? _arrival : _dune;
        return MovieDetail.fromJson({
          ...movie.toJson(),
          'runtime': _runtimes[movieId],
          'genres': [
            {'id': 878, 'name': 'Science Fiction'},
          ],
        });
      });

  @override
  Future<MovieGenres> getMovieGenres({String? language}) =>
      _answer(() => const MovieGenres(genres: []));

  @override
  Future<MoviePage> discoverMovies({
    required int page,
    required String sortBy,
    bool includeAdult = false,
    String? genres,
    int? releaseYear,
    Map<String, dynamic> options = const {},
  }) => throw UnimplementedError('The flow does not use filters.');
}
