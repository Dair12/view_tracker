enum MovieSort { mostPopular, leastPopular, newest, oldest }

/// The filters and ordering for one catalog request.
final class MovieDiscovery {
  MovieDiscovery({
    Set<int> genreIds = const {},
    this.releaseYear,
    this.popularOnly = false,
    this.sort = MovieSort.mostPopular,
  }) : genreIds = Set.unmodifiable(genreIds);

  static final defaults = MovieDiscovery();
  static const popularLimit = 100;

  final Set<int> genreIds;
  final int? releaseYear;
  final bool popularOnly;
  final MovieSort sort;

  @override
  bool operator ==(Object other) =>
      other is MovieDiscovery &&
      releaseYear == other.releaseYear &&
      popularOnly == other.popularOnly &&
      sort == other.sort &&
      genreIds.length == other.genreIds.length &&
      genreIds.containsAll(other.genreIds);

  @override
  int get hashCode => Object.hash(
    Object.hashAllUnordered(genreIds),
    releaseYear,
    popularOnly,
    sort,
  );
}
