import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:view_tracker/data/models/movie.dart';
import 'package:view_tracker/data/models/movie_detail.dart';
import 'package:view_tracker/data/models/movie_discover_option.dart';
import 'package:view_tracker/data/models/movie_discovery.dart';
import 'package:view_tracker/data/models/movie_genre.dart';
import 'package:view_tracker/data/models/movie_page.dart';
import 'package:view_tracker/data/repository/movie_repository.dart';
import 'package:view_tracker/di/providers.dart';
import 'package:view_tracker/main.dart';

import 'fakes/fake_settings_repository.dart';

import 'package:view_tracker/ui/home/home_notifier.dart';
import 'package:view_tracker/ui/widgets/pill_selector.dart';

void main() {
  test(
    'Refresh keeps the selected query and discards an earlier page',
    () async {
      final repository = _DiscoveryRepository();
      final container = ProviderContainer.test(
        overrides: [movieRepositoryProvider.overrideWithValue(repository)],
      );
      final discovery = MovieDiscovery(genreIds: {12}, releaseYear: 2025);
      final provider = homeNotifierProvider(discovery);
      container.listen(provider, (_, _) {});
      await container.read(provider.future);

      final notifier = container.read(provider.notifier);
      final pendingPage = notifier.loadNextPage();
      await notifier.refresh();
      repository.nextPage.complete(_page(2, 99));
      await pendingPage;

      expect(repository.requests, [
        (discovery, 1),
        (discovery, 2),
        (discovery, 1),
      ]);
      expect(
        container.read(provider).requireValue.movies.map((movie) => movie.id),
        [2],
      );
    },
  );

  testWidgets('Home applies combined filters and resets to the Popular feed', (
    tester,
  ) async {
    await tester.binding.setSurfaceSize(const Size(390, 750));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    final repository = _DiscoveryRepository(paginated: false);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          movieRepositoryProvider.overrideWithValue(repository),
          settingsRepositoryProvider.overrideWithValue(
            FakeSettingsRepository(),
          ),
        ],
        child: const ViewTrackerApp(),
      ),
    );
    await tester.pumpAndSettle();

    final filters = find.byTooltip('Filter and sort movies');
    await tester.tap(filters);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField), '20');
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a four-digit year.'), findsOneWidget);
    expect(repository.requests, isEmpty);

    await tester.enterText(find.byType(TextFormField), '2025');
    await tester.testTextInput.receiveAction(TextInputAction.done);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Oldest releases'));
    await tester.tap(find.text('Oldest releases'));
    await tester.ensureVisible(find.text('Popular movies only'));
    await tester.tap(find.text('Popular movies only'));
    await tester.ensureVisible(find.text('Only'));
    await tester.tap(find.text('Only'));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Drama'));
    await tester.tap(find.text('Drama'));
    await tester.tap(find.text('Adventure'));

    final advancedFilters = find.text('Advanced TMDB filters');
    await tester.ensureVisible(advancedFilters);
    await tester.tap(advancedFilters);
    await tester.pumpAndSettle();
    final from = find.widgetWithText(TextFormField, 'Primary release from');
    await tester.ensureVisible(from);
    await tester.enterText(from, '2025-02-31');
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(find.text('Use YYYY-MM-DD.'), findsOneWidget);
    expect(repository.requests, isEmpty);

    await tester.enterText(from, '2025-02-28');
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();

    expect(repository.requests, [
      (
        MovieDiscovery(
          genreIds: {12, 18},
          releaseYear: 2025,
          popularOnly: true,
          sort: MovieSort.oldest,
          upcoming: UpcomingMovies.only,
          options: {MovieDiscoverOption.primaryFrom: '2025-02-28'},
        ),
        1,
      ),
    ]);
    expect(find.text('Movie 1'), findsOneWidget);
    // Home names the order and counts the changes: order, year, popular
    // only, upcoming, two genres and one advanced field.
    expect(find.text('Oldest releases'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);

    await tester.tap(filters);
    await tester.pumpAndSettle();
    expect(find.text('2025'), findsOneWidget);
    expect(
      tester
          .widget<PillSelector<UpcomingMovies>>(
            find.byType(PillSelector<UpcomingMovies>),
          )
          .selected,
      UpcomingMovies.only,
    );
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isTrue,
    );
    await tester.tap(find.text('Reset'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Apply'));
    await tester.pumpAndSettle();
    expect(find.text('Movie 42'), findsOneWidget);
    expect(find.text('Most popular'), findsOneWidget);
    expect(repository.requests, hasLength(1));
  });
}

MoviePage _page(int page, int movieId, {int totalPages = 2}) => MoviePage(
  page: page,
  totalPages: totalPages,
  totalResults: totalPages,
  results: [
    Movie.fromJson({'id': movieId, 'title': 'Movie $movieId'}),
  ],
);

class _DiscoveryRepository implements MovieRepository {
  @override
  Future<MoviePage> searchMovies(String query, {int page = 1}) =>
      throw UnimplementedError();

  _DiscoveryRepository({this.paginated = true});

  final bool paginated;
  final requests = <(MovieDiscovery, int)>[];
  final nextPage = Completer<MoviePage>();
  int _pageOneRequests = 0;

  @override
  Future<MoviePage> discoverMovies(
    MovieDiscovery discovery, {
    int page = 1,
  }) async {
    requests.add((discovery, page));
    return page == 1
        ? _page(page, ++_pageOneRequests, totalPages: paginated ? 2 : 1)
        : nextPage.future;
  }

  @override
  Future<MoviePage> getPopularMovies({int page = 1}) async =>
      _page(page, 42, totalPages: 1);

  @override
  Future<List<MovieGenre>> getMovieGenres() async => const [
    MovieGenre(id: 12, name: 'Adventure'),
    MovieGenre(id: 18, name: 'Drama'),
  ];

  @override
  Future<MovieDetail> getMovieDetails(int movieId) =>
      throw UnimplementedError();
}
