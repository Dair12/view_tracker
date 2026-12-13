import 'package:dio/dio.dart';

import '../api/auth_interceptor.dart';
import '../api/tmdb_api.dart';
import '../models/movie_detail.dart';
import '../models/movie_discover_option.dart';
import '../models/movie_discovery.dart';
import '../models/movie_genre.dart';
import '../models/movie_page.dart';
import 'movie_repository.dart';

/// [MovieRepository] backed by the TMDB REST API.
class TmdbMovieRepository implements MovieRepository {
  TmdbMovieRepository(this._api, {DateTime Function()? now})
    : _now = now ?? DateTime.now;

  /// TMDB rejects `page` values above 500, even when `total_pages` is larger.
  static const maxPage = 500;
  static const _pageSize = 20;

  final TmdbApi _api;
  final DateTime Function() _now;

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
    final filters = {...discovery.options};
    final region = filters[MovieDiscoverOption.region];
    if (region != null &&
        (filters.containsKey(MovieDiscoverOption.certification) ||
            filters.containsKey(MovieDiscoverOption.minCertification) ||
            filters.containsKey(MovieDiscoverOption.maxCertification))) {
      filters.putIfAbsent(
        MovieDiscoverOption.certificationCountry,
        () => region,
      );
    }
    const fromKey = MovieDiscoverOption.primaryFrom;
    const throughKey = MovieDiscoverOption.primaryTo;
    final now = _now();
    if (discovery.upcoming == UpcomingMovies.only) {
      final tomorrow = DateTime.utc(
        now.year,
        now.month,
        now.day + 1,
      ).toIso8601String().substring(0, 10);
      final from = filters[fromKey];
      if (from == null || from.compareTo(tomorrow) < 0) {
        filters[fromKey] = tomorrow;
      }
    } else if (discovery.upcoming == UpcomingMovies.exclude) {
      final today = DateTime.utc(
        now.year,
        now.month,
        now.day,
      ).toIso8601String().substring(0, 10);
      final through = filters[throughKey];
      if (through == null || through.compareTo(today) > 0) {
        filters[throughKey] = today;
      }
    }
    final from = filters[fromKey];
    final through = filters[throughKey];
    final year = discovery.releaseYear;
    if ((from != null && through != null && from.compareTo(through) > 0) ||
        (year != null &&
            ((from != null && from.compareTo('$year-12-31') > 0) ||
                (through != null && through.compareTo('$year-01-01') < 0)))) {
      return Future.value(
        MoviePage(
          page: page,
          results: const [],
          totalPages: 0,
          totalResults: 0,
        ),
      );
    }

    final options = {
      for (final entry in filters.entries) entry.key.queryKey: entry.value,
      if (discovery.includeVideo) 'include_video': true,
    };

    Future<MoviePage> fetchPage(int page) => _api.discoverMovies(
      page: page,
      sortBy: discovery.popularOnly ? 'popularity.desc' : sortBy,
      genres: genreIds.isEmpty ? null : genreIds.join('|'),
      releaseYear: year,
      includeAdult: discovery.includeAdult,
      options: options,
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
  Future<MoviePage> searchMovies(String query, {int page = 1}) =>
      _getPage(() => _api.searchMovies(query, page));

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
