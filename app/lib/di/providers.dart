import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/api/auth_interceptor.dart';
import '../data/api/tmdb_api.dart';
import '../data/api/tmdb_config.dart';
import '../data/repository/movie_repository.dart';
import '../data/repository/tmdb_movie_repository.dart';

/// Configured HTTP client for TMDB.
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: TmdbConfig.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
    ),
  )..interceptors.add(AuthInterceptor(TmdbConfig.token));
  ref.onDispose(dio.close);
  return dio;
});

final tmdbApiProvider = Provider<TmdbApi>((ref) {
  return TmdbApi(ref.watch(dioProvider));
});

/// The only entry point the UI layer uses to get movie data.
final movieRepositoryProvider = Provider<MovieRepository>((ref) {
  return TmdbMovieRepository(ref.watch(tmdbApiProvider));
});
