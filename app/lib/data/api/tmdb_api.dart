import 'package:dio/dio.dart';
import 'package:retrofit/retrofit.dart';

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
  Future<MoviePage> getPopularMovies(@Query('page') int page);
}
