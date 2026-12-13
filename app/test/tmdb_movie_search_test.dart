import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:view_tracker/data/api/tmdb_api.dart';
import 'package:view_tracker/data/api/tmdb_config.dart';
import 'package:view_tracker/data/repository/movie_repository.dart';
import 'package:view_tracker/data/repository/tmdb_movie_repository.dart';

void main() {
  test(
    'Search calls /3/search/movie with the query and maps results',
    () async {
      final dio = Dio(BaseOptions(baseUrl: TmdbConfig.baseUrl));
      addTearDown(dio.close);
      late RequestOptions request;
      dio.interceptors.add(
        InterceptorsWrapper(
          onRequest: (options, handler) {
            request = options;
            handler.resolve(
              Response<Map<String, dynamic>>(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'page': 1,
                  'total_pages': 3,
                  'total_results': 41,
                  'results': [
                    {'id': 19995, 'title': 'Avatar'},
                  ],
                },
              ),
            );
          },
        ),
      );

      final page = await TmdbMovieRepository(TmdbApi(dio))
          .searchMovies('star wars');

      expect(request.method, 'GET');
      expect(request.uri.path, '/3/search/movie');
      expect(request.uri.queryParameters, {
        'query': 'star wars',
        'page': '1',
        'include_adult': 'false',
      });
      expect(page.results.single.title, 'Avatar');
      expect(page.totalPages, 3);
    },
  );

  test('Search network failures produce a readable error', () async {
    final dio = Dio(BaseOptions(baseUrl: TmdbConfig.baseUrl));
    addTearDown(dio.close);
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) => handler.reject(
          DioException.connectionError(
            requestOptions: options,
            reason: 'offline',
          ),
        ),
      ),
    );

    await expectLater(
      TmdbMovieRepository(TmdbApi(dio)).searchMovies('avatar'),
      throwsA(isA<MovieRepositoryException>()),
    );
  });
}
