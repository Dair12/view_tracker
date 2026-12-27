import 'package:material_ui/material_ui.dart';

import '../../data/models/movie_discovery.dart';

extension MovieSortUi on MovieSort {
  String get label => switch (this) {
    MovieSort.mostPopular => 'Most popular',
    MovieSort.leastPopular => 'Least popular',
    MovieSort.newest => 'Newest releases',
    MovieSort.oldest => 'Oldest releases',
  };

  IconData get icon => switch (this) {
    MovieSort.mostPopular => Icons.trending_up,
    MovieSort.leastPopular => Icons.trending_down,
    MovieSort.newest => Icons.event_outlined,
    MovieSort.oldest => Icons.history,
  };
}

extension UpcomingMoviesUi on UpcomingMovies {
  String get label => switch (this) {
    UpcomingMovies.include => 'Include',
    UpcomingMovies.exclude => 'Exclude',
    UpcomingMovies.only => 'Only',
  };
}

extension MovieDiscoveryUi on MovieDiscovery {
  /// How many choices differ from the default feed; every genre and every
  /// advanced field counts as one.
  int get changeCount => [
    sort != MovieDiscovery.defaults.sort,
    releaseYear != null,
    popularOnly,
    upcoming != MovieDiscovery.defaults.upcoming,
    includeAdult,
    includeVideo,
  ].where((changed) => changed).length + genreIds.length + options.length;
}
