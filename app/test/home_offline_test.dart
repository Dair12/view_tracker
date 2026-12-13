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
}

class _Repository implements MovieRepository {
  _Repository({this.cachedAt});

  DateTime? cachedAt;

  @override
  Future<MoviePage> getPopularMovies({int page = 1}) async => MoviePage(
    page: page,
    totalPages: 1,
    totalResults: 1,
    results: [
      Movie.fromJson({'id': 1, 'title': 'Saved movie'}),
    ],
    cachedAt: cachedAt,
  );

  @override
  Future<MoviePage> discoverMovies(MovieDiscovery discovery, {int page = 1}) =>
      throw UnimplementedError();

  @override
  Future<List<MovieGenre>> getMovieGenres() async => const [];

  @override
  Future<MovieDetail> getMovieDetails(int movieId) =>
      throw UnimplementedError();
}
