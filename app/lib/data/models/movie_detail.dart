import 'package:json_annotation/json_annotation.dart';

import 'movie.dart';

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
  Map<String, dynamic> toJson() => _$MovieDetailToJson(this);
}

@JsonSerializable()
class MovieGenre {
  const MovieGenre({required this.id, required this.name});

  factory MovieGenre.fromJson(Map<String, dynamic> json) =>
      _$MovieGenreFromJson(json);

  final int id;
  final String name;

  Map<String, dynamic> toJson() => _$MovieGenreToJson(this);
}
