import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:view_tracker/data/models/movie.dart';
import 'package:view_tracker/data/models/movie_detail.dart';
import 'package:view_tracker/data/models/movie_discovery.dart';
import 'package:view_tracker/data/models/movie_genre.dart';
import 'package:view_tracker/data/models/movie_page.dart';
import 'package:view_tracker/data/repository/movie_repository.dart';
import 'package:view_tracker/di/providers.dart';
import 'package:view_tracker/main.dart';
import 'package:view_tracker/ui/home/home_notifier.dart';

import 'fakes/fake_settings_repository.dart';

void main() {
  testWidgets('Home shows saved movies with an offline notice', (tester) async {
    final repository = _Repository(cachedAt: DateTime(2026, 12, 13, 9, 5));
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

    expect(find.text('Saved movie'), findsOneWidget);
    expect(find.byIcon(Icons.cloud_off), findsOneWidget);
    final notice = tester.widget<Text>(
      find.textContaining('Offline. Showing movies saved'),
    );
    expect(notice.data, contains('Dec 13'));
    expect(notice.data, contains('9:05 AM'));

    // Back online: pull to refresh removes the notice.
    repository.cachedAt = null;
    await tester.fling(find.text('Saved movie'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();

    expect(find.text('Saved movie'), findsOneWidget);
    expect(find.byIcon(Icons.cloud_off), findsNothing);
  });

  testWidgets('Home has no offline notice for live data', (tester) async {
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          movieRepositoryProvider.overrideWithValue(_Repository()),
          settingsRepositoryProvider.overrideWithValue(
            FakeSettingsRepository(),
          ),
        ],
        child: const ViewTrackerApp(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Saved movie'), findsOneWidget);
    expect(find.byIcon(Icons.cloud_off), findsNothing);
  });

  testWidgets('Resume refreshes stale Home once and keeps the list visible', (
    tester,
  ) async {
    var now = DateTime(2026, 12, 13, 9);
    final repository = _Repository();
    await _pumpHome(tester, repository, () => now);

    now = now.add(const Duration(minutes: 59));
    _resume(tester);
    await tester.pumpAndSettle();
    expect(repository.requests, 1);

    now = now.add(const Duration(minutes: 1));
    final pending = repository.pending = Completer<void>();
    repository.title = 'Refreshed movie';
    _resume(tester);
    await tester.pump();
    expect(repository.requests, 2);
    expect(find.text('Saved movie'), findsOneWidget);

    _resume(tester);
    await tester.pump();
    expect(repository.requests, 2);
    pending.complete();
    await tester.pumpAndSettle();
    expect(find.text('Refreshed movie'), findsOneWidget);
  });

  testWidgets(
    'Cached Home waits a minute to retry and survives a failed refresh',
    (tester) async {
      var now = DateTime(2026, 12, 13, 9);
      final repository = _Repository(
        cachedAt: now.subtract(const Duration(days: 1)),
      );
      await _pumpHome(tester, repository, () => now);

      repository.fail = true;
      now = now.add(const Duration(seconds: 59));
      _resume(tester);
      await tester.pumpAndSettle();
      expect(repository.requests, 1);

      now = now.add(const Duration(seconds: 1));
      _resume(tester);
      await tester.pumpAndSettle();
      expect(repository.requests, 2);
      expect(find.text('Saved movie'), findsOneWidget);
      expect(find.text('Could not refresh movies.'), findsOneWidget);

      repository.fail = false;
      repository.cachedAt = null;
      await tester.tap(find.text('Retry'));
      await tester.pumpAndSettle();
      expect(repository.requests, 3);
      expect(find.byIcon(Icons.cloud_off), findsNothing);
    },
  );
}

Future<void> _pumpHome(
  WidgetTester tester,
  _Repository repository,
  DateTime Function() clock,
) async {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        movieRepositoryProvider.overrideWithValue(repository),
        settingsRepositoryProvider.overrideWithValue(FakeSettingsRepository()),
        homeClockProvider.overrideWithValue(clock),
      ],
      child: const ViewTrackerApp(),
    ),
  );
  await tester.pumpAndSettle();
}

void _resume(WidgetTester tester) {
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
  tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
}

class _Repository implements MovieRepository {
  @override
  Future<MoviePage> searchMovies(String query, {int page = 1}) =>
      throw UnimplementedError();

  _Repository({this.cachedAt});

  DateTime? cachedAt;
  int requests = 0;
  String title = 'Saved movie';
  Completer<void>? pending;
  bool fail = false;

  @override
  Future<MoviePage> getPopularMovies({int page = 1}) async {
    requests++;
    await pending?.future;
    if (fail) throw const MovieRepositoryException('Offline');
    return MoviePage(
      page: page,
      totalPages: 1,
      totalResults: 1,
      results: [
        Movie.fromJson({'id': 1, 'title': title}),
      ],
      cachedAt: cachedAt,
    );
  }

  @override
  Future<MoviePage> discoverMovies(MovieDiscovery discovery, {int page = 1}) =>
      throw UnimplementedError();

  @override
  Future<List<MovieGenre>> getMovieGenres() async => const [];

  @override
  Future<MovieDetail> getMovieDetails(int movieId) =>
      throw UnimplementedError();
}
