import 'package:dio/dio.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/api/auth_interceptor.dart';
import '../data/api/tmdb_api.dart';
import '../data/api/tmdb_config.dart';
import '../data/local/app_database.dart';
import '../data/repository/cached_movie_repository.dart';
import '../data/repository/drift_library_repository.dart';
import '../data/repository/library_repository.dart';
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

/// The only entry point the UI layer uses to get movie data. TMDB results
/// for the Popular feed are saved in the database for offline use.
final movieRepositoryProvider = Provider<MovieRepository>((ref) {
  return CachedMovieRepository(
    TmdbMovieRepository(ref.watch(tmdbApiProvider)),
    ref.watch(appDatabaseProvider),
  );
});

/// The on-device SQLite database. Opened once and closed with the app scope.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

/// The only entry point the UI layer uses for the personal movie library.
final libraryRepositoryProvider = Provider<LibraryRepository>((ref) {
  return DriftLibraryRepository(ref.watch(appDatabaseProvider));
});
