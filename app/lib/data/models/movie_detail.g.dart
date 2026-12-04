// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'movie_detail.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MovieDetail _$MovieDetailFromJson(Map<String, dynamic> json) => MovieDetail(
  id: (json['id'] as num).toInt(),
  title: json['title'] as String,
  overview: json['overview'] as String? ?? '',
  posterPath: json['poster_path'] as String?,
  releaseDate: json['release_date'] as String?,
  voteAverage: (json['vote_average'] as num?)?.toDouble() ?? 0.0,
  runtime: (json['runtime'] as num?)?.toInt(),
  genres:
      (json['genres'] as List<dynamic>?)
          ?.map((e) => MovieGenre.fromJson(e as Map<String, dynamic>))
          .toList() ??
      [],
);

Map<String, dynamic> _$MovieDetailToJson(MovieDetail instance) =>
    <String, dynamic>{
      'id': instance.id,
      'title': instance.title,
      'overview': instance.overview,
      'poster_path': instance.posterPath,
      'release_date': instance.releaseDate,
      'vote_average': instance.voteAverage,
      'runtime': instance.runtime,
      'genres': instance.genres.map((e) => e.toJson()).toList(),
    };

MovieGenre _$MovieGenreFromJson(Map<String, dynamic> json) =>
    MovieGenre(id: (json['id'] as num).toInt(), name: json['name'] as String);

Map<String, dynamic> _$MovieGenreToJson(MovieGenre instance) =>
    <String, dynamic>{'id': instance.id, 'name': instance.name};
