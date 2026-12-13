import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:view_tracker/data/api/tmdb_api.dart';
import 'package:view_tracker/data/api/tmdb_config.dart';
import 'package:view_tracker/data/models/movie_discover_option.dart';
import 'package:view_tracker/data/models/movie_discovery.dart';
import 'package:view_tracker/data/repository/tmdb_movie_repository.dart';

void main() {
  test(
    'Upcoming modes send complementary date bounds across New Year',
    () async {
      final requests = <Map<String, String>>[];
      final repository = _repository((uri) {
        requests.add(uri.queryParameters);
        return _page(1, 1, []);
      }, now: () => DateTime(2026, 12, 31, 23));

      for (final mode in UpcomingMovies.values) {
        await repository.discoverMovies(MovieDiscovery(upcoming: mode));
      }

      expect(requests.map((query) => query['primary_release_date.gte']), [
        null,
        null,
        '2027-01-01',
      ]);
      expect(requests.map((query) => query['primary_release_date.lte']), [
        null,
        '2026-12-31',
        null,
      ]);
    },
  );

  test(
    'Advanced values survive pagination and narrower date bounds win',
    () async {
      final requests = <Map<String, String>>[];
      final repository = _repository((uri) {
        requests.add(uri.queryParameters);
        return _page(2, 2, []);
      }, now: () => DateTime(2026, 12, 31));

      await repository.discoverMovies(
        MovieDiscovery(
          upcoming: UpcomingMovies.only,
          includeAdult: true,
          includeVideo: true,
          options: {
            MovieDiscoverOption.primaryFrom: '2027-02-01',
            MovieDiscoverOption.primaryTo: '2027-06-01',
            MovieDiscoverOption.watchRegion: ' us ',
            MovieDiscoverOption.providers: '8 | 9',
            MovieDiscoverOption.minRating: '7.5',
            MovieDiscoverOption.region: ' gb ',
            MovieDiscoverOption.maxCertification: '15',
            MovieDiscoverOption.crew: '525, 1032',
            MovieDiscoverOption.locale: ' ',
          },
        ),
        page: 2,
      );

      expect(requests.single, {
        'page': '2',
        'sort_by': 'popularity.desc',
        'include_adult': 'true',
        'include_video': 'true',
        'primary_release_date.gte': '2027-02-01',
        'primary_release_date.lte': '2027-06-01',
        'watch_region': 'US',
        'with_watch_providers': '8|9',
        'vote_average.gte': '7.5',
        'region': 'GB',
        'certification.lte': '15',
        'certification_country': 'GB',
        'with_crew': '525,1032',
      });

      final empty = await repository.discoverMovies(
        MovieDiscovery(releaseYear: 2026, upcoming: UpcomingMovies.only),
      );
      expect(empty.results, isEmpty);
      expect(empty.totalPages, 0);
      expect(requests, hasLength(1));
    },
  );

  test(
    'Discovery sends the release year, genre IDs and sort to TMDB',
    () async {
      final requests = <Uri>[];
      final repository = _repository((uri) {
        requests.add(uri);
        return _page(2, 999, []);
      });

      final sorting = {
        MovieSort.mostPopular: 'popularity.desc',
        MovieSort.leastPopular: 'popularity.asc',
        MovieSort.newest: 'primary_release_date.desc',
        MovieSort.oldest: 'primary_release_date.asc',
      };
      for (final entry in sorting.entries) {
        final page = await repository.discoverMovies(
          MovieDiscovery(
            genreIds: {18, 12},
            releaseYear: 2001,
            sort: entry.key,
          ),
          page: 2,
        );

        expect(page.totalPages, 500);
        expect(requests.last.path, '/3/discover/movie');
        expect(requests.last.queryParameters, {
          'page': '2',
          'sort_by': entry.value,
          'include_adult': 'false',
          'with_genres': '12|18',
          'primary_release_year': '2001',
        });
      }
    },
  );

  test(
    'A year sort reorders the bounded set of most popular matches',
    () async {
      final requests = <Uri>[];
      final repository = _repository((uri) {
        requests.add(uri);
        final page = int.parse(uri.queryParameters['page']!);
        return _page(page, 50, [
          {
            'id': page,
            'title': 'Movie $page',
            'release_date': '200$page-01-01',
          },
          if (page == 2) {'id': 99, 'title': 'Unknown Release'},
          if (page == 3) {'id': 1, 'title': 'Duplicate'},
        ]);
      });

      final result = await repository.discoverMovies(
        MovieDiscovery(
          genreIds: {18},
          popularOnly: true,
          sort: MovieSort.newest,
        ),
      );

      expect(requests.map((uri) => uri.queryParameters['page']), [
        '1',
        '2',
        '3',
        '4',
        '5',
      ]);
      expect(
        requests.map((uri) => uri.queryParameters['sort_by']),
        everyElement('popularity.desc'),
      );
      expect(
        requests.map((uri) => uri.queryParameters['with_genres']),
        everyElement('18'),
      );
      expect(result.results.map((movie) => movie.id), [5, 4, 3, 2, 1, 99]);
      expect(result.totalPages, 1);
    },
  );

  test('Genre names are parsed from the official genre endpoint', () async {
    final requests = <Uri>[];
    final repository = _repository((uri) {
      requests.add(uri);
      return {
        'genres': [
          {'id': 18, 'name': 'Drama'},
        ],
      };
    });

    final genres = await repository.getMovieGenres();

    expect(requests.single.path, '/3/genre/movie/list');
    expect(genres.single.id, 18);
    expect(genres.single.name, 'Drama');
  });
}

Map<String, dynamic> _page(
  int page,
  int totalPages,
  List<Map<String, dynamic>> results,
) => {
  'page': page,
  'total_pages': totalPages,
  'total_results': results.length,
  'results': results,
};

TmdbMovieRepository _repository(
  Map<String, dynamic> Function(Uri) respond, {
  DateTime Function()? now,
}) {
  final dio = Dio(BaseOptions(baseUrl: TmdbConfig.baseUrl));
  addTearDown(dio.close);
  dio.interceptors.add(
    InterceptorsWrapper(
      onRequest: (request, handler) => handler.resolve(
        Response<Map<String, dynamic>>(
          requestOptions: request,
          data: respond(request.uri),
        ),
      ),
    ),
  );
  return TmdbMovieRepository(TmdbApi(dio), now: now);
}
