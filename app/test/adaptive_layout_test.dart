import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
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
import 'package:view_tracker/ui/app_router.dart';
import 'package:view_tracker/ui/movie_details/movie_details_screen.dart';
import 'package:view_tracker/ui/widgets/movie_list_item.dart';

import 'fakes/fake_settings_repository.dart';

const _tablet = Size(1000, 800);
const _phone = Size(400, 800);

const _popular = Movie(
  id: 42,
  title: 'Popular Movie',
  overview: 'Catalog synopsis',
  posterPath: null,
  releaseDate: '2025-04-24',
  voteAverage: 7.5,
);
const _saved = Movie(
  id: 7,
  title: 'Saved Movie',
  overview: '',
  posterPath: null,
  releaseDate: '2020-01-01',
  voteAverage: 6,
);

void main() {
  testWidgets('A wide screen shows a placeholder beside the list', (
    tester,
  ) async {
    await _pumpApp(tester, _tablet);

    expect(find.byType(MovieListItem), findsOneWidget);
    expect(find.text('Select a movie to see its details'), findsOneWidget);
    expect(find.byType(MovieDetailsScreen), findsNothing);
  });

  testWidgets('On a wide screen a tapped movie opens beside the list', (
    tester,
  ) async {
    final router = await _pumpApp(tester, _tablet);

    await tester.tap(find.text('Popular Movie'));
    await tester.pumpAndSettle();

    expect(find.byType(MovieDetailsScreen), findsOneWidget);
    expect(find.byType(MovieListItem), findsOneWidget);
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(router.canPop(), isFalse); // no page was pushed
    expect(_item('Popular Movie', tester).selected, isTrue);
    expect(
      find.descendant(
        of: find.byType(MovieDetailsScreen),
        matching: find.text('Catalog synopsis'),
      ),
      findsOneWidget,
    );
  });

  testWidgets('On a phone a tapped movie opens as a full page', (tester) async {
    final router = await _pumpApp(tester, _phone);
    expect(find.text('Select a movie to see its details'), findsNothing);

    await tester.tap(find.text('Popular Movie'));
    await tester.pumpAndSettle();

    expect(router.canPop(), isTrue);
    expect(find.byType(MovieDetailsScreen), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('The selected movie survives rotating to narrow and back', (
    tester,
  ) async {
    await _pumpApp(tester, _tablet);
    await tester.tap(find.text('Popular Movie'));
    await tester.pumpAndSettle();

    _resize(tester, _phone);
    await tester.pumpAndSettle();
    expect(find.byType(MovieDetailsScreen), findsNothing);
    expect(find.byType(MovieListItem), findsOneWidget);

    _resize(tester, _tablet);
    await tester.pumpAndSettle();
    expect(find.byType(MovieDetailsScreen), findsOneWidget);
    expect(_item('Popular Movie', tester).selected, isTrue);
  });

  testWidgets('The list keeps its scroll offset across the width breakpoint', (
    tester,
  ) async {
    await _pumpApp(tester, _tablet, movieCount: 30);
    final list = find.byType(ListView);
    await tester.drag(list, const Offset(0, -530));
    await tester.pumpAndSettle();
    double offset() => tester
        .state<ScrollableState>(
          find.descendant(of: list, matching: find.byType(Scrollable)),
        )
        .position
        .pixels;
    final originalOffset = offset();
    expect(originalOffset, greaterThan(0));
    _resize(tester, _phone);
    await tester.pumpAndSettle();
    expect(offset(), originalOffset);
    _resize(tester, _tablet);
    await tester.pumpAndSettle();
    expect(offset(), originalOffset);
  });

  testWidgets('Close and Back clear the movie shown beside the list', (
    tester,
  ) async {
    final router = await _pumpApp(tester, _tablet);
    await tester.tap(find.text('Popular Movie'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Close details'));
    await tester.pumpAndSettle();
    expect(find.text('Select a movie to see its details'), findsOneWidget);

    await tester.tap(find.text('Popular Movie'));
    await tester.pumpAndSettle();
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    expect(find.text('Select a movie to see its details'), findsOneWidget);
    expect(router.canPop(), isFalse);
  });

  testWidgets('Back on another tab keeps the movie open on Home', (
    tester,
  ) async {
    await _pumpApp(tester, _tablet);
    await tester.tap(find.text('Popular Movie'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();

    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();

    expect(find.byType(MovieDetailsScreen), findsOneWidget);
    expect(_item('Popular Movie', tester).selected, isTrue);
  });

  testWidgets('Search and Library each show their own movie beside the list', (
    tester,
  ) async {
    await _pumpApp(tester, _tablet);
    await tester.tap(find.text('Popular Movie'));
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Search movies'));
    await tester.pumpAndSettle();
    expect(find.text('Select a movie to see its details'), findsOneWidget);
    await tester.enterText(find.byType(TextField), 'popular');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Popular Movie'));
    await tester.pumpAndSettle();
    expect(_item('Popular Movie', tester).selected, isTrue);
    expect(find.byType(MovieDetailsScreen), findsOneWidget);

    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    expect(find.text('Select a movie to see its details'), findsOneWidget);
    await tester.tap(find.text('Saved Movie'));
    await tester.pumpAndSettle();
    expect(_item('Saved Movie', tester).selected, isTrue);
    expect(find.byType(MovieDetailsScreen), findsOneWidget);
  });
}

MovieListItem _item(String title, WidgetTester tester) => tester.widget(
  find.ancestor(of: find.text(title), matching: find.byType(MovieListItem)),
);

void _resize(WidgetTester tester, Size size) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
}

Future<GoRouter> _pumpApp(
  WidgetTester tester,
  Size size, {
  int movieCount = 1,
}) async {
  _resize(tester, size);
  addTearDown(tester.view.reset);
  const app = ViewTrackerApp();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(FakeSettingsRepository()),
        movieRepositoryProvider.overrideWithValue(_MovieRepository(movieCount)),
        libraryRepositoryProvider.overrideWithValue(_LibraryRepository()),
      ],
      child: app,
    ),
  );
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byWidget(app)))
      .read(appRouterProvider);
}

class _MovieRepository implements MovieRepository {
  _MovieRepository(this.movieCount);

  final int movieCount;

  MoviePage get _page => MoviePage(
    page: 1,
    totalPages: 1,
    totalResults: movieCount,
    results: [
      _popular,
      for (var i = 1; i < movieCount; i++)
        Movie.fromJson({'id': 100 + i, 'title': 'Popular movie $i'}),
    ],
  );

  @override
  Future<MoviePage> getPopularMovies({int page = 1}) async => _page;

  @override
  Future<MoviePage> searchMovies(String query, {int page = 1}) async => _page;

  @override
  Future<MoviePage> discoverMovies(MovieDiscovery discovery, {int page = 1}) =>
      throw UnimplementedError();

  @override
  Future<List<MovieGenre>> getMovieGenres() async => const [];

  @override
  Future<MovieDetail> getMovieDetails(int movieId) async =>
      MovieDetail.fromJson({
        'id': movieId,
        'title': movieId == _popular.id ? _popular.title : _saved.title,
        'overview': movieId == _popular.id ? _popular.overview : '',
      });
}

class _LibraryRepository extends Fake implements LibraryRepository {
  @override
  Stream<List<LibraryItem>> watchLibrary({LibraryStatus? status}) =>
      Stream.value([
        LibraryItem(
          movie: _saved,
          status: LibraryStatus.watched,
          favorite: false,
          updatedAt: DateTime(2026),
        ),
      ]);

  @override
  Stream<LibraryStatus?> watchStatus(int movieId) => Stream.value(null);

  @override
  Future<void> saveMovie(Movie movie, LibraryStatus status) async {}

  @override
  Future<void> removeEntry(int movieId) async {}
}
