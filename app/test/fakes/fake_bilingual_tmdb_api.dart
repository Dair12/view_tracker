import 'package:view_tracker/data/api/tmdb_api.dart';
import 'package:view_tracker/data/models/movie.dart';
import 'package:view_tracker/data/models/movie_detail.dart';
import 'package:view_tracker/data/models/movie_genre.dart';
import 'package:view_tracker/data/models/movie_page.dart';

/// Answers in Russian for `ru-RU` and in English otherwise, like TMDB.
///
/// Movie 1 is fully translated; movie 2 has no Russian overview.
class FakeBilingualTmdbApi implements TmdbApi {
  /// The language of every request, in order.
  final languages = <String?>[];

  Movie _movie(int id, String? language) {
    final russian = language == 'ru-RU';
    return Movie(
      id: id,
      title: switch (id) {
        1 => russian ? 'Прибытие' : 'Arrival',
        _ => russian ? 'Дюна' : 'Dune',
      },
      overview: switch (id) {
        1 => russian ? 'Лингвист говорит с пришельцами.' : 'A linguist.',
        _ => russian ? '' : 'A desert planet.',
      },
      posterPath: null,
      releaseDate: '2021-09-15',
      voteAverage: 8.3,
    );
  }

  MoviePage _page(String? language) {
    languages.add(language);
    return MoviePage(
      page: 1,
      totalPages: 1,
      totalResults: 2,
      results: [_movie(1, language), _movie(2, language)],
    );
  }

  @override
  Future<MoviePage> getPopularMovies(int page, {String? language}) async =>
      _page(language);

  @override
  Future<MoviePage> searchMovies(
    String query,
    int page, {
    bool includeAdult = false,
    String? language,
  }) async => _page(language);

  @override
  Future<MoviePage> discoverMovies({
    required int page,
    required String sortBy,
    bool includeAdult = false,
    String? genres,
    int? releaseYear,
    Map<String, dynamic> options = const {},
  }) async => _page(options['language'] as String?);

  @override
  Future<MovieGenres> getMovieGenres({String? language}) async => MovieGenres(
    genres: [
      MovieGenre(id: 1, name: language == 'ru-RU' ? 'фантастика' : 'Sci-Fi'),
    ],
  );

  @override
  Future<MovieDetail> getMovieDetails(int movieId, {String? language}) async {
    languages.add(language);
    return MovieDetail.fromJson({
      ..._movie(movieId, language).toJson(),
      'runtime': 116,
      'genres': [
        for (final genre in (await getMovieGenres(language: language)).genres)
          genre.toJson(),
      ],
    });
  }
}
