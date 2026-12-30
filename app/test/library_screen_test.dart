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
import 'package:view_tracker/l10n/l10n.dart';
import 'package:view_tracker/main.dart';

import 'fakes/fake_settings_repository.dart';
import 'helpers/phone_screen.dart';

import 'package:view_tracker/ui/app_router.dart';
import 'package:view_tracker/ui/library/library_status_icon.dart';
import 'package:view_tracker/ui/widgets/movie_list_item.dart';

const _popular = Movie(
  id: 42,
  title: 'Popular Movie',
  overview: 'Catalog synopsis',
  posterPath: null,
  releaseDate: '2025-04-24',
  voteAverage: 7.5,
);

void main() {
  testWidgets('Library lists saved movies and filters them by status', (
    tester,
  ) async {
    final library = _LibraryRepository()
      ..save(_popular, LibraryStatus.watched)
      ..save(_movie(7, 'Planned Movie'), LibraryStatus.planToWatch);
    await _pumpApp(tester, library);

    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();

    expect(find.text('My Library'), findsOneWidget);
    expect(_rowTitles(tester), ['Planned Movie', 'Popular Movie']);
    expect(_statusLabels(tester), ['Plan to Watch', 'Watched']);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Watched'));
    await tester.pumpAndSettle();
    expect(_rowTitles(tester), ['Popular Movie']);

    // The chip row scrolls sideways; Dropped is past the edge of the list.
    await tester.ensureVisible(find.widgetWithText(ChoiceChip, 'Dropped'));
    await tester.tap(find.widgetWithText(ChoiceChip, 'Dropped'));
    await tester.pumpAndSettle();
    expect(_rowTitles(tester), isEmpty);
    expect(find.text('No movies in Dropped'), findsOneWidget);
    expect(find.text('Browse movies'), findsNothing);

    // The selected chip survives a trip to Home and back.
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(find.text('ViewTracker'), findsOneWidget);
    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    expect(_chip(tester, 'Dropped').selected, isTrue);
    expect(find.text('No movies in Dropped'), findsOneWidget);
  });

  testWidgets('An empty library links back to Home', (tester) async {
    await _pumpApp(tester, _LibraryRepository());

    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    expect(find.text('No saved movies yet'), findsOneWidget);

    await tester.tap(find.text('Browse movies'));
    await tester.pumpAndSettle();
    expect(find.text('ViewTracker'), findsOneWidget);
    expect(find.text('Popular Movie'), findsOneWidget);
  });

  testWidgets('Library shows and updates saved notes and personal ratings', (
    tester,
  ) async {
    final library = _LibraryRepository()
      ..save(
        _popular,
        LibraryStatus.watched,
        personalRating: 9,
        note: 'Watch again next summer.',
      );
    await _pumpApp(tester, library);
    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();

    expect(find.text('TMDB rating 7.5'), findsOneWidget);
    expect(find.text('Your rating 9/10'), findsOneWidget);
    expect(find.text('Watch again next summer.'), findsOneWidget);

    library.save(
      _popular,
      LibraryStatus.watched,
      personalRating: 8,
      note: 'Keep this for movie night.',
    );
    await tester.pumpAndSettle();
    expect(find.text('Your rating 8/10'), findsOneWidget);
    expect(find.text('Keep this for movie night.'), findsOneWidget);
    expect(find.text('Watch again next summer.'), findsNothing);

    library.save(_popular, LibraryStatus.watched);
    await tester.pumpAndSettle();
    expect(find.textContaining('Your rating'), findsNothing);
    expect(find.text('Your note'), findsNothing);
  });

  testWidgets('A library row opens details and updates when it changes', (
    tester,
  ) async {
    usePhoneScreen(tester);
    final library = _LibraryRepository()..save(_popular, LibraryStatus.watched);
    final container = await _pumpApp(tester, library);

    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Popular Movie'));
    await tester.pumpAndSettle();

    expect(
      container.read(appRouterProvider).state.uri.toString(),
      '/movies/42',
    );
    expect(find.text('Movie details'), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);

    // Change the status on the details page.
    await tester.ensureVisible(find.text('Dropped'));
    await tester.tap(find.text('Dropped'));
    await tester.pumpAndSettle();

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('My Library'), findsOneWidget);
    expect(_statusLabels(tester), ['Dropped']);
  });

  testWidgets('Library shows an error with retry', (tester) async {
    final library = _LibraryRepository()..fail = true;
    await _pumpApp(tester, library);

    await tester.tap(find.text('Library'));
    await tester.pumpAndSettle();
    expect(
      find.text('Could not load your library. Please try again.'),
      findsOneWidget,
    );

    library.fail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('No saved movies yet'), findsOneWidget);
  });
}

Movie _movie(int id, String title) => Movie(
  id: id,
  title: title,
  overview: '',
  posterPath: null,
  releaseDate: null,
  voteAverage: 6.0,
);

ChoiceChip _chip(WidgetTester tester, String label) =>
    tester.widget(find.widgetWithText(ChoiceChip, label));

/// Titles of the visible Library rows, top to bottom.
List<String> _rowTitles(WidgetTester tester) => [
  for (final item in tester.widgetList<MovieListItem>(
    find.byType(MovieListItem),
  ))
    item.movie.title,
];

/// Status labels of the visible Library rows, top to bottom.
List<String> _statusLabels(WidgetTester tester) => [
  for (final item in tester.widgetList<MovieListItem>(
    find.byType(MovieListItem),
  ))
    item.status!.label(englishL10n()),
];

Future<ProviderContainer> _pumpApp(
  WidgetTester tester,
  LibraryRepository library,
) async {
  const app = ViewTrackerApp();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(FakeSettingsRepository()),
        movieRepositoryProvider.overrideWithValue(_MovieRepository()),
        libraryRepositoryProvider.overrideWithValue(library),
      ],
      child: app,
    ),
  );
  await tester.pumpAndSettle();
  return ProviderScope.containerOf(tester.element(find.byWidget(app)));
}

/// In-memory library that behaves like the database: watchers get the
/// current list and every change after it, newest change first.
class _LibraryRepository extends Fake implements LibraryRepository {
  final _items = <int, LibraryItem>{};
  final _changes = StreamController<void>.broadcast();
  var _clock = DateTime(2026);
  bool fail = false;

  void save(
    Movie movie,
    LibraryStatus status, {
    int? personalRating,
    String? note,
  }) {
    _clock = _clock.add(const Duration(minutes: 1));
    _items[movie.id] = LibraryItem(
      movie: movie,
      status: status,
      favorite: false,
      personalRating: personalRating,
      note: note,
      updatedAt: _clock,
    );
    _changes.add(null);
  }

  List<LibraryItem> _current(LibraryStatus? status) =>
      _items.values.where((i) => status == null || i.status == status).toList()
        ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

  @override
  Stream<List<LibraryItem>> watchLibrary({LibraryStatus? status}) async* {
    if (fail) throw const LibraryRepositoryException('Database error');
    yield _current(status);
    await for (final _ in _changes.stream) {
      yield _current(status);
    }
  }

  @override
  Stream<LibraryStatus?> watchStatus(int movieId) async* {
    yield _items[movieId]?.status;
    await for (final _ in _changes.stream) {
      yield _items[movieId]?.status;
    }
  }

  @override
  Future<void> saveMovie(Movie movie, LibraryStatus status) async =>
      save(movie, status);

  @override
  Future<void> removeEntry(int movieId) async {
    _items.remove(movieId);
    _changes.add(null);
  }
}

class _MovieRepository implements MovieRepository {
  @override
  Future<MoviePage> searchMovies(String query, {int page = 1}) =>
      throw UnimplementedError();

  @override
  Future<MoviePage> discoverMovies(MovieDiscovery discovery, {int page = 1}) =>
      throw UnimplementedError();

  @override
  Future<List<MovieGenre>> getMovieGenres() => throw UnimplementedError();

  @override
  Future<MoviePage> getPopularMovies({int page = 1}) async => const MoviePage(
    page: 1,
    totalPages: 1,
    totalResults: 1,
    results: [_popular],
  );

  @override
  Future<MovieDetail> getMovieDetails(int movieId) async =>
      MovieDetail.fromJson({'id': movieId, 'title': 'Popular Movie'});
}
