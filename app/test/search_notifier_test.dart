import 'dart:async';

import 'package:fake_async/fake_async.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:view_tracker/data/models/movie.dart';
import 'package:view_tracker/data/models/movie_detail.dart';
import 'package:view_tracker/data/models/movie_discovery.dart';
import 'package:view_tracker/data/models/movie_genre.dart';
import 'package:view_tracker/data/models/movie_page.dart';
import 'package:view_tracker/data/repository/movie_repository.dart';
import 'package:view_tracker/di/providers.dart';
import 'package:view_tracker/ui/search/search_notifier.dart';
import 'package:view_tracker/ui/search/search_state.dart';

void main() {
  test('waits until typing stops, then searches once with the last text', () {
    fakeAsync((async) {
      final (:repository, :read, :notifier) = _setUp();

      notifier.onQueryChanged('a');
      async.elapse(const Duration(milliseconds: 200));
      notifier.onQueryChanged('av');
      async.elapse(const Duration(milliseconds: 200));
      notifier.onQueryChanged('avatar');
      async.elapse(const Duration(milliseconds: 349));
      expect(repository.queries, isEmpty);

      async.elapse(const Duration(milliseconds: 1));
      expect(repository.queries, ['avatar']);
      expect(read().isLoading, isTrue);

      repository.respond('avatar', ['Avatar']);
      async.flushMicrotasks();
      expect(_titles(read()), ['Avatar']);
      expect(read().isLoading, isFalse);
    });
  });

  test('keeps the last results on screen while the next search runs', () {
    fakeAsync((async) {
      final (:repository, :read, :notifier) = _setUp();
      notifier.onQueryChanged('avatar');
      async.elapse(const Duration(milliseconds: 350));
      repository.respond('avatar', ['Avatar']);
      async.flushMicrotasks();

      notifier.onQueryChanged('avatar 2');
      expect(read().query, 'avatar 2');
      expect(read().isLoading, isTrue);
      expect(_titles(read()), ['Avatar']);

      async.elapse(const Duration(milliseconds: 350));
      expect(_titles(read()), ['Avatar']);

      repository.respond('avatar 2', ['Avatar: The Way of Water']);
      async.flushMicrotasks();
      expect(_titles(read()), ['Avatar: The Way of Water']);
      expect(read().isLoading, isFalse);
    });
  });

  test(
    'an older response that arrives late does not replace newer results',
    () {
      fakeAsync((async) {
        final (:repository, :read, :notifier) = _setUp();
        notifier.onQueryChanged('star');
        async.elapse(const Duration(milliseconds: 350));
        notifier.onQueryChanged('star wars');
        async.elapse(const Duration(milliseconds: 350));

        repository.respond('star wars', ['Star Wars']);
        async.flushMicrotasks();
        repository.respond('star', ['Star Trek']);
        async.flushMicrotasks();

        expect(read().query, 'star wars');
        expect(_titles(read()), ['Star Wars']);
        expect(read().isLoading, isFalse);
      });
    },
  );

  test('a failed search shows its error, and retry searches again', () {
    fakeAsync((async) {
      final (:repository, :read, :notifier) = _setUp();
      notifier.onQueryChanged('avatar');
      async.elapse(const Duration(milliseconds: 350));
      repository.fail('avatar', 'No internet connection.');
      async.flushMicrotasks();

      expect(read().error, 'No internet connection.');
      expect(read().isLoading, isFalse);
      expect(read().movies, isEmpty);

      notifier.retry();
      expect(read().error, isNull);
      expect(read().isLoading, isTrue);
      expect(repository.queries, ['avatar', 'avatar']);

      repository.respond('avatar', ['Avatar']);
      async.flushMicrotasks();
      expect(_titles(read()), ['Avatar']);
    });
  });

  test('clearing the text cancels the pending search and its response', () {
    fakeAsync((async) {
      final (:repository, :read, :notifier) = _setUp();
      notifier.onQueryChanged('avatar');
      async.elapse(const Duration(milliseconds: 350));

      notifier.onQueryChanged('star');
      notifier.onQueryChanged('   ');
      async.elapse(const Duration(seconds: 1));
      repository.respond('avatar', ['Avatar']);
      async.flushMicrotasks();

      expect(repository.queries, ['avatar']);
      expect(read().query, isEmpty);
      expect(read().movies, isEmpty);
      expect(read().isLoading, isFalse);
    });
  });
}

({
  _SearchRepository repository,
  SearchState Function() read,
  SearchNotifier notifier,
})
_setUp() {
  final repository = _SearchRepository();
  final container = ProviderContainer(
    overrides: [movieRepositoryProvider.overrideWithValue(repository)],
  );
  addTearDown(container.dispose);
  container.listen(searchProvider, (_, _) {});
  return (
    repository: repository,
    read: () => container.read(searchProvider),
    notifier: container.read(searchProvider.notifier),
  );
}

List<String> _titles(SearchState state) => [
  for (final movie in state.movies) movie.title,
];

/// Answers each search only when the test says so, so tests decide the
/// order in which responses arrive.
class _SearchRepository implements MovieRepository {
  final queries = <String>[];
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
  Future<MoviePage> getPopularMovies({int page = 1}) =>
      throw UnimplementedError();

  @override
  Future<MoviePage> discoverMovies(MovieDiscovery discovery, {int page = 1}) =>
      throw UnimplementedError();

  @override
  Future<List<MovieGenre>> getMovieGenres() => throw UnimplementedError();

  @override
  Future<MovieDetail> getMovieDetails(int movieId) =>
      throw UnimplementedError();
}
