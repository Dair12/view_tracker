import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:view_tracker/data/api/auth_interceptor.dart';
import 'package:view_tracker/data/api/tmdb_api.dart';
import 'package:view_tracker/data/api/tmdb_config.dart';
import 'package:view_tracker/data/repository/movie_repository.dart';
import 'package:view_tracker/data/repository/tmdb_movie_repository.dart';

void main() {
  test(
    'The details request resolves under /3 and maps the TMDB record',
    () async {
      final dio = Dio(BaseOptions(baseUrl: TmdbConfig.baseUrl));
      addTearDown(dio.close);
      late RequestOptions request;
      dio.interceptors.addAll([
        AuthInterceptor('test-token'),
        InterceptorsWrapper(
          onRequest: (options, handler) {
            request = options;
            handler.resolve(
              Response<Map<String, dynamic>>(
                requestOptions: options,
                statusCode: 200,
                data: {
                  'id': 42,
                  'title': 'Example Movie',
                  'runtime': 111,
                  'genres': [
                    {'id': 18, 'name': 'Drama'},
                  ],
                },
              ),
            );
          },
        ),
      ]);

      final repository = TmdbMovieRepository(TmdbApi(dio));
      final details = await repository.getMovieDetails(42);
      expect(request.method, 'GET');
      expect(request.uri.toString(), 'https://api.themoviedb.org/3/movie/42');
      expect(request.headers['Authorization'], 'Bearer test-token');
      expect(details.runtime, 111);
      expect(details.genres.single.name, 'Drama');
      expect(details.posterUrl, isNull);
      expect(details.overview, isEmpty);
    },
  );

  test('TMDB 404s produce a readable movie details error', () async {
    final dio = Dio(BaseOptions(baseUrl: TmdbConfig.baseUrl));
    addTearDown(dio.close);
    dio.interceptors.add(
      InterceptorsWrapper(
        onRequest: (options, handler) {
          handler.reject(
            DioException.badResponse(
              statusCode: 404,
              requestOptions: options,
              response: Response<void>(
                requestOptions: options,
                statusCode: 404,
              ),
            ),
          );
        },
      ),
    );

    final repository = TmdbMovieRepository(TmdbApi(dio));
    await expectLater(
      repository.getMovieDetails(42),
      throwsA(
        isA<MovieRepositoryException>().having(
          (error) => error.message,
          'message',
          'Movie details are unavailable.',
        ),
      ),
    );
  });
}
