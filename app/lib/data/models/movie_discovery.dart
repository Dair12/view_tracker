import 'movie_discover_option.dart';

enum MovieSort { mostPopular, leastPopular, newest, oldest }

enum UpcomingMovies { include, exclude, only }

/// The filters and ordering for one catalog request.
final class MovieDiscovery {
  MovieDiscovery({
    Set<int> genreIds = const {},
    this.releaseYear,
    this.popularOnly = false,
    this.sort = MovieSort.mostPopular,
    this.upcoming = UpcomingMovies.include,
    this.includeAdult = false,
    this.includeVideo = false,
    Map<MovieDiscoverOption, String> options = const {},
  }) : genreIds = Set.unmodifiable(genreIds),
       options = Map.unmodifiable({
         for (final entry in options.entries)
           if (entry.value.trim().isNotEmpty)
             entry.key: entry.key.normalize(entry.value),
       });

  static final defaults = MovieDiscovery();
  static const popularLimit = 100;

  final Set<int> genreIds;
  final int? releaseYear;
  final bool popularOnly;
  final MovieSort sort;
  final UpcomingMovies upcoming;
  final bool includeAdult;
  final bool includeVideo;
  final Map<MovieDiscoverOption, String> options;

  @override
  bool operator ==(Object other) =>
      other is MovieDiscovery &&
      releaseYear == other.releaseYear &&
      popularOnly == other.popularOnly &&
      sort == other.sort &&
      upcoming == other.upcoming &&
      includeAdult == other.includeAdult &&
      includeVideo == other.includeVideo &&
      options.length == other.options.length &&
      options.entries.every(
        (entry) => other.options[entry.key] == entry.value,
      ) &&
      genreIds.length == other.genreIds.length &&
      genreIds.containsAll(other.genreIds);

  @override
  int get hashCode => Object.hash(
    Object.hashAllUnordered(genreIds),
    releaseYear,
    popularOnly,
    sort,
    upcoming,
    includeAdult,
    includeVideo,
    Object.hashAllUnordered(
      options.entries.map((entry) => Object.hash(entry.key, entry.value)),
    ),
  );
}
