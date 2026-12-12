enum DiscoverOptionGroup { release, ratings, credits, availability }

enum DiscoverValue {
  text,
  countryCode,
  languageCode,
  locale,
  year,
  date,
  rating,
  count,
  ids,
  releaseTypes,
  monetization,
}

/// Optional Discover parameters beyond the main genre, year and sort controls.
enum MovieDiscoverOption {
  releaseYear('year', 'Release year (TMDB year)', DiscoverValue.year),
  primaryFrom(
    'primary_release_date.gte',
    'Primary release from',
    DiscoverValue.date,
  ),
  primaryTo(
    'primary_release_date.lte',
    'Primary release through',
    DiscoverValue.date,
  ),
  releaseFrom('release_date.gte', 'Release date from', DiscoverValue.date),
  releaseTo('release_date.lte', 'Release date through', DiscoverValue.date),
  region('region', 'Release region', DiscoverValue.countryCode),
  releaseType('with_release_type', 'Release types', DiscoverValue.releaseTypes),
  language(
    'with_original_language',
    'Original language',
    DiscoverValue.languageCode,
  ),
  country(
    'with_origin_country',
    'Country of origin',
    DiscoverValue.countryCode,
  ),
  locale('language', 'Results language', DiscoverValue.locale),
  excludedGenres('without_genres', 'Exclude genre IDs', DiscoverValue.ids),

  minRating(
    'vote_average.gte',
    'Minimum TMDB rating',
    DiscoverValue.rating,
    DiscoverOptionGroup.ratings,
  ),
  maxRating(
    'vote_average.lte',
    'Maximum TMDB rating',
    DiscoverValue.rating,
    DiscoverOptionGroup.ratings,
  ),
  minVotes(
    'vote_count.gte',
    'Minimum votes',
    DiscoverValue.count,
    DiscoverOptionGroup.ratings,
  ),
  maxVotes(
    'vote_count.lte',
    'Maximum votes',
    DiscoverValue.count,
    DiscoverOptionGroup.ratings,
  ),
  minRuntime(
    'with_runtime.gte',
    'Minimum runtime (min)',
    DiscoverValue.count,
    DiscoverOptionGroup.ratings,
  ),
  maxRuntime(
    'with_runtime.lte',
    'Maximum runtime (min)',
    DiscoverValue.count,
    DiscoverOptionGroup.ratings,
  ),
  certification(
    'certification',
    'Certification',
    DiscoverValue.text,
    DiscoverOptionGroup.ratings,
  ),
  minCertification(
    'certification.gte',
    'Minimum certification',
    DiscoverValue.text,
    DiscoverOptionGroup.ratings,
  ),
  maxCertification(
    'certification.lte',
    'Maximum certification',
    DiscoverValue.text,
    DiscoverOptionGroup.ratings,
  ),
  certificationCountry(
    'certification_country',
    'Certification country',
    DiscoverValue.countryCode,
    DiscoverOptionGroup.ratings,
  ),

  cast('with_cast', 'Cast IDs', DiscoverValue.ids, DiscoverOptionGroup.credits),
  crew('with_crew', 'Crew IDs', DiscoverValue.ids, DiscoverOptionGroup.credits),
  people(
    'with_people',
    'Cast or crew IDs',
    DiscoverValue.ids,
    DiscoverOptionGroup.credits,
  ),
  companies(
    'with_companies',
    'Production company IDs',
    DiscoverValue.ids,
    DiscoverOptionGroup.credits,
  ),
  excludedCompanies(
    'without_companies',
    'Exclude production company IDs',
    DiscoverValue.ids,
    DiscoverOptionGroup.credits,
  ),
  keywords(
    'with_keywords',
    'Keyword IDs',
    DiscoverValue.ids,
    DiscoverOptionGroup.credits,
  ),
  excludedKeywords(
    'without_keywords',
    'Exclude keyword IDs',
    DiscoverValue.ids,
    DiscoverOptionGroup.credits,
  ),

  watchRegion(
    'watch_region',
    'Streaming region',
    DiscoverValue.countryCode,
    DiscoverOptionGroup.availability,
  ),
  providers(
    'with_watch_providers',
    'Watch provider IDs',
    DiscoverValue.ids,
    DiscoverOptionGroup.availability,
  ),
  excludedProviders(
    'without_watch_providers',
    'Exclude watch provider IDs',
    DiscoverValue.ids,
    DiscoverOptionGroup.availability,
  ),
  monetization(
    'with_watch_monetization_types',
    'Availability types',
    DiscoverValue.monetization,
    DiscoverOptionGroup.availability,
  );

  const MovieDiscoverOption(
    this.queryKey,
    this.label,
    this.valueType, [
    this.group = DiscoverOptionGroup.release,
  ]);

  final String queryKey;
  final String label;
  final DiscoverValue valueType;
  final DiscoverOptionGroup group;

  String normalize(String input) {
    final value = input.trim();
    return switch (valueType) {
      DiscoverValue.countryCode => value.toUpperCase(),
      DiscoverValue.languageCode => value.toLowerCase(),
      DiscoverValue.ids ||
      DiscoverValue.releaseTypes => value.replaceAll(RegExp(r'\s'), ''),
      DiscoverValue.monetization => value.toLowerCase().replaceAll(
        RegExp(r'\s'),
        '',
      ),
      _ => value,
    };
  }
}
