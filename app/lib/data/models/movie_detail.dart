import 'package:json_annotation/json_annotation.dart';

import 'movie.dart';
import 'movie_genre.dart';

part 'movie_detail.g.dart';

/// The full TMDB movie record, including fields missing from catalog lists.
@JsonSerializable(fieldRename: FieldRename.snake, explicitToJson: true)
class MovieDetail extends Movie {
  const MovieDetail({
    required super.id,
    required super.title,
    required super.overview,
    required super.posterPath,
    required super.releaseDate,
    required super.voteAverage,
    required this.runtime,
    required this.genres,
  });

  factory MovieDetail.fromJson(Map<String, dynamic> json) =>
      _$MovieDetailFromJson(json);

  final int? runtime;
  @JsonKey(defaultValue: <MovieGenre>[])
  final List<MovieGenre> genres;

  @override
  MovieDetail withOverview(String overview) => MovieDetail(
    id: id,
    title: title,
    overview: overview,
    posterPath: posterPath,
    releaseDate: releaseDate,
    voteAverage: voteAverage,
    runtime: runtime,
    genres: genres,
  );

  @override
  Map<String, dynamic> toJson() => _$MovieDetailToJson(this);
}
