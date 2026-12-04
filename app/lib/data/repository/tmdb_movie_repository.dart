import 'package:dio/dio.dart';

import '../api/auth_interceptor.dart';
import '../api/tmdb_api.dart';
import '../models/movie_detail.dart';
import '../models/movie_page.dart';
import 'movie_repository.dart';

/// [MovieRepository] backed by the TMDB REST API.
class TmdbMovieRepository implements MovieRepository {
  TmdbMovieRepository(this._api);

  /// TMDB rejects `page` values above 500, even when `total_pages` is larger.
  static const maxPage = 500;

  final TmdbApi _api;

  @override
  Future<MoviePage> getPopularMovies({int page = 1}) async {
    try {
      final response = await _api.getPopularMovies(page);
      return MoviePage(
        page: response.page,
        results: response.results,
        totalPages: response.totalPages.clamp(0, maxPage),
        totalResults: response.totalResults,
      );
    } on DioException catch (e) {
      throw MovieRepositoryException(_messageFor(e));
    }
  }

  @override
  Future<MovieDetail> getMovieDetails(int movieId) async {
    try {
      return await _api.getMovieDetails(movieId);
    } on DioException catch (e) {
      if (e.response?.statusCode == 404) {
        throw const MovieRepositoryException('Movie details are unavailable.');
      }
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
        if (status == 401 || status == 403) {
          return 'Invalid TMDB token. Check the value in env.json.';
        }
        return 'Server error ($status). Please try again later.';
      default:
        return 'Could not load movies. Please try again.';
    }
  }
}
