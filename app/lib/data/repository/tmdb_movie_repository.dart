import 'package:dio/dio.dart';

import '../api/auth_interceptor.dart';
import '../api/tmdb_api.dart';
import '../models/movie_detail.dart';
import '../models/movie_discovery.dart';
import '../models/movie_genre.dart';
import '../models/movie_page.dart';
import 'movie_repository.dart';

/// [MovieRepository] backed by the TMDB REST API.
class TmdbMovieRepository implements MovieRepository {
  TmdbMovieRepository(this._api);

  /// TMDB rejects `page` values above 500, even when `total_pages` is larger.
  static const maxPage = 500;
  static const _pageSize = 20;

  final TmdbApi _api;

  @override
  Future<MoviePage> getPopularMovies({int page = 1}) =>
      _getPage(() => _api.getPopularMovies(page));

  @override
  Future<MoviePage> discoverMovies(MovieDiscovery discovery, {int page = 1}) {
    final genreIds = discovery.genreIds.toList()..sort();
    final sortBy = switch (discovery.sort) {
      MovieSort.mostPopular => 'popularity.desc',
      MovieSort.leastPopular => 'popularity.asc',
      MovieSort.newest => 'primary_release_date.desc',
      MovieSort.oldest => 'primary_release_date.asc',
    };

    Future<MoviePage> fetchPage(int page) => _api.discoverMovies(
      page: page,
      sortBy: discovery.popularOnly ? 'popularity.desc' : sortBy,
      genres: genreIds.isEmpty ? null : genreIds.join('|'),
      releaseYear: discovery.releaseYear,
    );

    return _getPage(
      () => discovery.popularOnly
          ? _getMostPopularMatches(discovery.sort, page, fetchPage)
          : fetchPage(page),
    );
  }

  Future<MoviePage> _getMostPopularMatches(
    MovieSort sort,
    int page,
    Future<MoviePage> Function(int) fetchPage,
  ) async {
    if (page > 1) {
      return MoviePage(
        page: page,
        results: const [],
        totalPages: 1,
        totalResults: 0,
      );
    }

    // Discover can sort by popularity, so fetch the top matches first and
    // apply the requested display order within that set.
    final first = await fetchPage(1);
    final maxPages = MovieDiscovery.popularLimit ~/ _pageSize;
    final lastPage = first.totalPages.clamp(1, maxPages);
    final remaining = await Future.wait([
      for (var page = 2; page <= lastPage; page++) fetchPage(page),
    ]);
    final seen = <int>{};
    final results = [
      for (final page in [first, ...remaining])
        for (final movie in page.results)
          if (seen.add(movie.id)) movie,
    ].take(MovieDiscovery.popularLimit).toList();

    switch (sort) {
      case MovieSort.mostPopular:
        break;
      case MovieSort.leastPopular:
        results.setAll(0, results.reversed.toList());
      case MovieSort.newest:
      case MovieSort.oldest:
        results.sort((a, b) {
          final firstDate = a.releaseDateTime;
          final secondDate = b.releaseDateTime;
          if (firstDate == null && secondDate == null) {
            return a.id.compareTo(b.id);
          }
          if (firstDate == null) return 1;
          if (secondDate == null) return -1;
          final order = firstDate.compareTo(secondDate);
          if (order == 0) return a.id.compareTo(b.id);
          return sort == MovieSort.newest ? -order : order;
        });
    }

    return MoviePage(
      page: 1,
      results: results,
      totalPages: results.isEmpty ? 0 : 1,
      totalResults: results.length,
    );
  }

  Future<MoviePage> _getPage(Future<MoviePage> Function() request) async {
    try {
      final response = await request();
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
  Future<List<MovieGenre>> getMovieGenres() async {
    try {
      final response = await _api.getMovieGenres();
      return response.genres;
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
