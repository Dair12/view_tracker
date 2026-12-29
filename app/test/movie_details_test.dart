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

import 'fakes/fake_settings_repository.dart';
import 'helpers/phone_screen.dart';

import 'package:view_tracker/ui/app_router.dart';
import 'package:view_tracker/ui/library/library_status_selector.dart';
import 'package:view_tracker/ui/movie_details/movie_details_screen.dart';

void main() {
  testWidgets('Home opens details, keeps the summary, and supports retry', (
    tester,
  ) async {
    usePhoneScreen(tester);
    final initialRequest = Completer<MovieDetail>();
    final repository = _MovieRepository(() => initialRequest.future);
    final container = await _pumpApp(tester, repository);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Example Movie'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    final router = container.read(appRouterProvider);
    expect(
      router.namedLocation('movieDetails', pathParameters: {'id': '42'}),
      '/movies/42',
    );
    expect(repository.requestedIds, [42]);
    expect(_onDetails('Catalog synopsis'), findsOneWidget);
    expect(find.bySemanticsLabel('Loading movie details'), findsOneWidget);

    initialRequest.completeError(
      const MovieRepositoryException('Movie details are unavailable.'),
    );
    await tester.pumpAndSettle();
    expect(_onDetails('Catalog synopsis'), findsOneWidget);
    expect(find.text('Movie details are unavailable.'), findsOneWidget);

    repository.getDetails = () async => MovieDetail.fromJson({
      'id': 42,
      'title': 'Example Movie',
      'overview': 'Full synopsis',
      'release_date': '2025-04-24',
      'runtime': 111,
      'vote_average': 7.5,
      'genres': [
        {'id': 18, 'name': 'Drama'},
      ],
    });
    await tester.ensureVisible(find.text('Retry'));
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();

    expect(repository.requestedIds, [42, 42]);
    expect(find.textContaining('April 24, 2025'), findsOneWidget);
    expect(find.text('111 min'), findsOneWidget);
    expect(find.text('TMDB rating 7.5 / 10'), findsOneWidget);
    expect(find.text('Drama'), findsOneWidget);
    expect(find.text('Full synopsis'), findsOneWidget);

    await tester.pageBack();
    await tester.pumpAndSettle();
    expect(find.text('ViewTracker'), findsOneWidget);
    expect(find.text('Example Movie'), findsOneWidget);
    expect(repository.feedRequests, 1);
  });

  testWidgets('A numeric route loads details without a Home summary', (
    tester,
  ) async {
    final repository = _MovieRepository(
      () async => MovieDetail.fromJson({'id': 42, 'title': 'Sparse Movie'}),
    );
    final container = await _pumpApp(tester, repository);
    container.read(appRouterProvider).go('/movies/42');
    await tester.pumpAndSettle();

    expect(repository.requestedIds, [42]);
    expect(find.text('Sparse Movie'), findsOneWidget);
    expect(find.text('Release date unavailable'), findsOneWidget);
    expect(find.text('Runtime unavailable'), findsOneWidget);
    expect(find.text('Not yet rated on TMDB'), findsOneWidget);
    expect(find.text('No synopsis available.'), findsOneWidget);

    container.read(appRouterProvider).go('/movies/0');
    await tester.pumpAndSettle();
    expect(find.text('Invalid movie ID.'), findsOneWidget);
    expect(repository.requestedIds, [42]);
  });

  testWidgets('Details saves, changes and removes the library status', (
    tester,
  ) async {
    // A narrow phone, so the three status buttons must fit without overflow.
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final repository = _MovieRepository(
      () async => MovieDetail.fromJson({'id': 42, 'title': 'Sparse Movie'}),
    );
    final library = _LibraryRepository();
    final container = await _pumpApp(tester, repository, library: library);
    container.read(appRouterProvider).go('/movies/42');
    await tester.pumpAndSettle();

    LibraryStatusSelector selector() =>
        tester.widget(find.byType(LibraryStatusSelector));
    expect(selector().selected, isNull);

    await tester.ensureVisible(find.text('Plan to Watch'));
    await tester.tap(find.text('Plan to Watch'));
    await tester.pumpAndSettle();
    expect(library.saved[42], LibraryStatus.planToWatch);
    expect(library.savedMovies.single, isA<MovieDetail>());
    expect(selector().selected, LibraryStatus.planToWatch);
    expect(find.text('Saved to Plan to Watch'), findsOneWidget);

    await tester.ensureVisible(find.text('Watched'));
    await tester.tap(find.text('Watched'));
    await tester.pumpAndSettle();
    expect(library.saved[42], LibraryStatus.watched);
    expect(selector().selected, LibraryStatus.watched);

    await tester.ensureVisible(find.text('Watched'));
    await tester.tap(find.text('Watched'));
    await tester.pumpAndSettle();
    expect(library.saved, isEmpty);
    expect(selector().selected, isNull);
    expect(find.text('Removed from your library'), findsOneWidget);
  });

  testWidgets(
    'Details status controls fit enlarged text and expose labeled touch targets',
    (tester) async {
      usePhoneScreen(tester);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

      final repository = _MovieRepository(
        () async => MovieDetail.fromJson({'id': 42, 'title': 'Sparse Movie'}),
      );
      final container = await _pumpApp(tester, repository);
      container.read(appRouterProvider).go('/movies/42');
      await tester.pumpAndSettle();

      final selector = find.byType(LibraryStatusSelector);
      await tester.ensureVisible(selector);
      await tester.pumpAndSettle();
      // The choices are stacked, one under another.
      expect(
        tester.getTopLeft(find.text('Plan to Watch')).dy,
        greaterThan(tester.getBottomLeft(find.text('Watched')).dy),
      );
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    },
  );

  testWidgets('Details shows an error when saving fails', (tester) async {
    final repository = _MovieRepository(
      () async => MovieDetail.fromJson({'id': 42, 'title': 'Sparse Movie'}),
    );
    final library = _LibraryRepository()..failSaves = true;
    final container = await _pumpApp(tester, repository, library: library);
    container.read(appRouterProvider).go('/movies/42');
    await tester.pumpAndSettle();

    await tester.ensureVisible(find.text('Dropped'));
    await tester.tap(find.text('Dropped'));
    await tester.pumpAndSettle();

    expect(find.text('Could not save the movie.'), findsOneWidget);
    expect(library.saved, isEmpty);
  });

  testWidgets(
    'The entry form validates, saves and opens a saved draft offline',
    (tester) async {
      usePhoneScreen(tester);
      final repository = _MovieRepository(
        () async => MovieDetail.fromJson({'id': 42, 'title': 'Sparse Movie'}),
      );
      final library = _LibraryRepository();
      final container = await _pumpApp(tester, repository, library: library);
      final router = container.read(appRouterProvider);
      router.go('/movies/42');
      await tester.pumpAndSettle();

      final add = find.text('Add library entry');
      await tester.ensureVisible(add);
      await tester.tap(add);
      await tester.pumpAndSettle();
      expect(find.text('Add entry'), findsOneWidget);

      final rating = find.widgetWithText(
        TextFormField,
        'Personal rating (optional)',
      );
      final note = find.widgetWithText(TextFormField, 'Note (optional)');
      final save = find.text('Save entry');
      await tester.enterText(rating, '11');
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();
      expect(find.text('Enter a rating from 1 to 10.'), findsOneWidget);
      expect(library.entries, isEmpty);

      await tester.enterText(rating, '9');
      await tester.enterText(note, 'Watch again next summer');
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      tester.view.physicalSize = const Size(915, 412);
      await tester.pumpAndSettle();
      expect(find.text('9'), findsOneWidget);
      expect(find.text('Watch again next summer'), findsOneWidget);
      expect(tester.takeException(), isNull);
      tester.view.physicalSize = const Size(412, 915);
      tester.platformDispatcher.clearTextScaleFactorTestValue();
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Favorite'));
      await tester.tap(find.text('Favorite'));
      await tester.ensureVisible(save);
      await tester.tap(save);
      await tester.pumpAndSettle();

      final saved = library.entries[42]!;
      expect(saved.status, LibraryStatus.planToWatch);
      expect(saved.favorite, isTrue);
      expect(saved.personalRating, 9);
      expect(saved.note, 'Watch again next summer');
      expect(find.text('Edit library entry'), findsOneWidget);

      repository.getDetails = () async =>
          throw const MovieRepositoryException('Offline');
      router.go('/movies/42/edit');
      await tester.pumpAndSettle();
      expect(repository.requestedIds, [42]);
      expect(find.text('Edit entry'), findsOneWidget);
      expect(find.text('9'), findsOneWidget);
      expect(find.text('Watch again next summer'), findsOneWidget);
      expect(
        tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
        isTrue,
      );
    },
  );
}

/// [text] on the details page, not in the Home row behind it.
Finder _onDetails(String text) => find.descendant(
  of: find.byType(MovieDetailsScreen),
  matching: find.text(text),
);

Future<ProviderContainer> _pumpApp(
  WidgetTester tester,
  MovieRepository repository, {
  LibraryRepository? library,
}) async {
  const app = ViewTrackerApp();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(FakeSettingsRepository()),
        movieRepositoryProvider.overrideWithValue(repository),
        libraryRepositoryProvider.overrideWithValue(
          library ?? _LibraryRepository(),
        ),
      ],
      child: app,
    ),
  );
  return ProviderScope.containerOf(tester.element(find.byWidget(app)));
}

/// In-memory library that behaves like the database: watchers get the
/// current status and every change after it.
class _LibraryRepository extends Fake implements LibraryRepository {
  final saved = <int, LibraryStatus>{};
  final entries = <int, LibraryItem>{};
  final savedMovies = <Movie>[];
  final _changes = StreamController<void>.broadcast();
  bool failSaves = false;

  @override
  Stream<List<LibraryItem>> watchLibrary({LibraryStatus? status}) =>
      throw UnimplementedError();

  @override
  Stream<LibraryStatus?> watchStatus(int movieId) async* {
    yield saved[movieId];
    await for (final _ in _changes.stream) {
      yield saved[movieId];
    }
  }

  @override
  Future<void> saveMovie(Movie movie, LibraryStatus status) async {
    if (failSaves) {
      throw const LibraryRepositoryException('Could not save the movie.');
    }
    savedMovies.add(movie);
    saved[movie.id] = status;
    _changes.add(null);
  }

  @override
  Future<LibraryItem?> getEntry(int movieId) async => entries[movieId];

  @override
  Future<void> saveEntry(
    Movie movie,
    LibraryStatus status, {
    required bool favorite,
    int? personalRating,
    String? note,
  }) async {
    await saveMovie(movie, status);
    entries[movie.id] = LibraryItem(
      movie: movie,
      status: status,
      favorite: favorite,
      personalRating: personalRating,
      note: note,
      updatedAt: DateTime.now(),
    );
  }

  @override
  Future<void> removeEntry(int movieId) async {
    saved.remove(movieId);
    _changes.add(null);
  }
}

class _MovieRepository implements MovieRepository {
  @override
  Future<MoviePage> searchMovies(String query, {int page = 1}) =>
      throw UnimplementedError();

  _MovieRepository(this.getDetails);

  Future<MovieDetail> Function() getDetails;
  final requestedIds = <int>[];
  int feedRequests = 0;

  @override
  Future<MoviePage> discoverMovies(MovieDiscovery discovery, {int page = 1}) =>
      throw UnimplementedError();

  @override
  Future<List<MovieGenre>> getMovieGenres() => throw UnimplementedError();

  @override
  Future<MoviePage> getPopularMovies({int page = 1}) async {
    feedRequests++;
    return const MoviePage(
      page: 1,
      totalPages: 1,
      totalResults: 1,
      results: [
        Movie(
          id: 42,
          title: 'Example Movie',
          overview: 'Catalog synopsis',
          posterPath: null,
          releaseDate: '2025-04-24',
          voteAverage: 7.5,
        ),
      ],
    );
  }

  @override
  Future<MovieDetail> getMovieDetails(int movieId) {
    requestedIds.add(movieId);
    return getDetails();
  }
}
