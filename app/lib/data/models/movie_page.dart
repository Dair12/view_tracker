import 'package:json_annotation/json_annotation.dart';

import 'movie.dart';

part 'movie_page.g.dart';

/// One page of a paginated TMDB movie list response.
@JsonSerializable(fieldRename: FieldRename.snake)
class MoviePage {
  const MoviePage({
    required this.page,
    required this.results,
    required this.totalPages,
    required this.totalResults,
  });

  factory MoviePage.fromJson(Map<String, dynamic> json) =>
      _$MoviePageFromJson(json);

  final int page;
  final List<Movie> results;
  final int totalPages;
  final int totalResults;

  Map<String, dynamic> toJson() => _$MoviePageToJson(this);
}
