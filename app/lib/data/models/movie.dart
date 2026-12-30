import 'package:json_annotation/json_annotation.dart';

import '../api/tmdb_config.dart';

part 'movie.g.dart';

@JsonSerializable(fieldRename: FieldRename.snake)
class Movie {
  const Movie({
    required this.id,
    required this.title,
    required this.overview,
    required this.posterPath,
    required this.releaseDate,
    required this.voteAverage,
  });

  factory Movie.fromJson(Map<String, dynamic> json) => _$MovieFromJson(json);

  final int id;
  final String title;
  @JsonKey(defaultValue: '')
  final String overview;
  final String? posterPath;
  final String? releaseDate;
  @JsonKey(defaultValue: 0.0)
  final double voteAverage;

  /// Full poster URL, or `null` when TMDB has no poster for this movie.
  String? get posterUrl =>
      posterPath == null ? null : '${TmdbConfig.imageBaseUrl}$posterPath';

  /// Release year (e.g. "2024"), or `null` when the date is missing/invalid.
  String? get releaseYear => releaseDateTime?.year.toString();

  DateTime? get releaseDateTime => DateTime.tryParse(releaseDate ?? '');

  /// This movie with another [overview], e.g. one in a fallback language.
  Movie withOverview(String overview) => Movie(
    id: id,
    title: title,
    overview: overview,
    posterPath: posterPath,
    releaseDate: releaseDate,
    voteAverage: voteAverage,
  );

  Map<String, dynamic> toJson() => _$MovieToJson(this);
}
