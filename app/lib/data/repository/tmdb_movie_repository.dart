import 'package:dio/dio.dart';

import '../api/auth_interceptor.dart';
import '../api/tmdb_api.dart';
import '../models/movie.dart';
import 'movie_repository.dart';

/// [MovieRepository] backed by the TMDB REST API.
class TmdbMovieRepository implements MovieRepository {
  TmdbMovieRepository(this._api);

  final TmdbApi _api;

  @override
  Future<List<Movie>> getPopularMovies({int page = 1}) async {
    try {
      final response = await _api.getPopularMovies(page);
      return response.results;
    } on DioException catch (e) {
      throw MovieRepositoryException(_messageFor(e));
    }
  }

  String _messageFor(DioException e) {
    if (e.error is MissingTokenException) {
      return MissingTokenException.description;
    }
    switch (e.type) {
      case DioExceptionType.connectionError:
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.receiveTimeout:
      case DioExceptionType.sendTimeout:
        return 'No internet connection. Check your network and try again.';
      case DioExceptionType.badResponse:
        final status = e.response?.statusCode;
        if (status == 401) {
          return 'Invalid TMDB token. Check the value in env.json.';
        }
        return 'Server error ($status). Please try again later.';
      default:
        return 'Could not load movies. Please try again.';
    }
  }
}
