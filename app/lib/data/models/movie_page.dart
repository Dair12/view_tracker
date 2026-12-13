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
    this.cachedAt,
  });

  factory MoviePage.fromJson(Map<String, dynamic> json) =>
      _$MoviePageFromJson(json);

  final int page;
  final List<Movie> results;
  final int totalPages;
  final int totalResults;

  /// When the page was saved on the device. Set only when TMDB could not be
  /// reached and this page comes from the offline cache.
  @JsonKey(includeFromJson: false, includeToJson: false)
  final DateTime? cachedAt;

  Map<String, dynamic> toJson() => _$MoviePageToJson(this);
}
