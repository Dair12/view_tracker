import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

import '../models/movie_detail.dart';
import '../models/movie_genre.dart';
import '../models/movie_page.dart';

part 'tmdb_api.g.dart';

/// Retrofit description of the TMDB REST API.
///
/// Paths have no leading slash so they are resolved against the
/// `/3/` base URL configured on [Dio].
@RestApi()
abstract class TmdbApi {
  factory TmdbApi(Dio dio, {String? baseUrl, ParseErrorLogger? errorLogger}) =
      _TmdbApi;

  @GET('movie/popular')
  Future<MoviePage> getPopularMovies(
    @Query('page') int page, {
    @Query('language') String? language,
  });

  @GET('discover/movie')
  Future<MoviePage> discoverMovies({
    @Query('page') required int page,
    @Query('sort_by') required String sortBy,
    @Query('include_adult') bool includeAdult = false,
    @Query('with_genres') String? genres,
    @Query('primary_release_year') int? releaseYear,
    @Queries() Map<String, dynamic> options = const {},
  });

  @GET('search/movie')
  Future<MoviePage> searchMovies(
    @Query('query') String query,
    @Query('page') int page, {
    @Query('include_adult') bool includeAdult = false,
    @Query('language') String? language,
  });

  @GET('genre/movie/list')
  Future<MovieGenres> getMovieGenres({@Query('language') String? language});

  @GET('movie/{movie_id}')
  Future<MovieDetail> getMovieDetails(
    @Path('movie_id') int movieId, {
    @Query('language') String? language,
  });
}
