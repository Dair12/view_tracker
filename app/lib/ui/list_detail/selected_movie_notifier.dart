import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/models/movie.dart';

/// The tabs that show their movie list next to movie details on wide
/// screens. Each tab remembers its own open movie.
enum MoviePane { home, search, library }

/// The movie open beside the list of a [MoviePane], or `null` for none.
///
/// It lives outside the screens, so it survives rotation and tab switches:
/// rotating a tablet to portrait hides the pane, and rotating back shows
/// the same movie again.
final selectedMovieProvider =
    NotifierProvider.family<SelectedMovie, Movie?, MoviePane>(
      (_) => SelectedMovie(),
    );

class SelectedMovie extends Notifier<Movie?> {
  @override
  Movie? build() => null;

  void select(Movie movie) => state = movie;

  void clear() => state = null;
}
