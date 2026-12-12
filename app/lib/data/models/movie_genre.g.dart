// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'movie_genre.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MovieGenre _$MovieGenreFromJson(Map<String, dynamic> json) =>
    MovieGenre(id: (json['id'] as num).toInt(), name: json['name'] as String);

Map<String, dynamic> _$MovieGenreToJson(MovieGenre instance) =>
    <String, dynamic>{'id': instance.id, 'name': instance.name};

MovieGenres _$MovieGenresFromJson(Map<String, dynamic> json) => MovieGenres(
  genres: (json['genres'] as List<dynamic>)
      .map((e) => MovieGenre.fromJson(e as Map<String, dynamic>))
      .toList(),
);
