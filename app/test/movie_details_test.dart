import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:view_tracker/data/models/movie.dart';
import 'package:view_tracker/data/models/movie_detail.dart';
import 'package:view_tracker/data/models/movie_page.dart';
import 'package:view_tracker/data/repository/movie_repository.dart';
import 'package:view_tracker/di/providers.dart';
import 'package:view_tracker/main.dart';
import 'package:view_tracker/ui/app_router.dart';

void main() {
  testWidgets('Home opens details, keeps the summary, and supports retry', (
    tester,
  ) async {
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
    expect(find.text('Catalog synopsis'), findsOneWidget);
    expect(find.bySemanticsLabel('Loading movie details'), findsOneWidget);

    initialRequest.completeError(
      const MovieRepositoryException('Movie details are unavailable.'),
    );
    await tester.pumpAndSettle();
    expect(find.text('Catalog synopsis'), findsOneWidget);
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
}

Future<ProviderContainer> _pumpApp(
  WidgetTester tester,
  MovieRepository repository,
) async {
  const app = ViewTrackerApp();
  await tester.pumpWidget(
    ProviderScope(
      overrides: [movieRepositoryProvider.overrideWithValue(repository)],
      child: app,
    ),
  );
  return ProviderScope.containerOf(tester.element(find.byWidget(app)));
}

class _MovieRepository implements MovieRepository {
  _MovieRepository(this.getDetails);

  Future<MovieDetail> Function() getDetails;
  final requestedIds = <int>[];
  int feedRequests = 0;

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
