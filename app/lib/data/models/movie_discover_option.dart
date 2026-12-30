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
  releaseYear('year', DiscoverValue.year),
  primaryFrom('primary_release_date.gte', DiscoverValue.date),
  primaryTo('primary_release_date.lte', DiscoverValue.date),
  releaseFrom('release_date.gte', DiscoverValue.date),
  releaseTo('release_date.lte', DiscoverValue.date),
  region('region', DiscoverValue.countryCode),
  releaseType('with_release_type', DiscoverValue.releaseTypes),
  language('with_original_language', DiscoverValue.languageCode),
  country('with_origin_country', DiscoverValue.countryCode),
  locale('language', DiscoverValue.locale),
  excludedGenres('without_genres', DiscoverValue.ids),

  minRating(
    'vote_average.gte',
    DiscoverValue.rating,
    DiscoverOptionGroup.ratings,
  ),
  maxRating(
    'vote_average.lte',
    DiscoverValue.rating,
    DiscoverOptionGroup.ratings,
  ),
  minVotes('vote_count.gte', DiscoverValue.count, DiscoverOptionGroup.ratings),
  maxVotes('vote_count.lte', DiscoverValue.count, DiscoverOptionGroup.ratings),
  minRuntime(
    'with_runtime.gte',
    DiscoverValue.count,
    DiscoverOptionGroup.ratings,
  ),
  maxRuntime(
    'with_runtime.lte',
    DiscoverValue.count,
    DiscoverOptionGroup.ratings,
  ),
  certification(
    'certification',
    DiscoverValue.text,
    DiscoverOptionGroup.ratings,
  ),
  minCertification(
    'certification.gte',
    DiscoverValue.text,
    DiscoverOptionGroup.ratings,
  ),
  maxCertification(
    'certification.lte',
    DiscoverValue.text,
    DiscoverOptionGroup.ratings,
  ),
  certificationCountry(
    'certification_country',
    DiscoverValue.countryCode,
    DiscoverOptionGroup.ratings,
  ),

  cast('with_cast', DiscoverValue.ids, DiscoverOptionGroup.credits),
  crew('with_crew', DiscoverValue.ids, DiscoverOptionGroup.credits),
  people('with_people', DiscoverValue.ids, DiscoverOptionGroup.credits),
  companies('with_companies', DiscoverValue.ids, DiscoverOptionGroup.credits),
  excludedCompanies(
    'without_companies',
    DiscoverValue.ids,
    DiscoverOptionGroup.credits,
  ),
  keywords('with_keywords', DiscoverValue.ids, DiscoverOptionGroup.credits),
  excludedKeywords(
    'without_keywords',
    DiscoverValue.ids,
    DiscoverOptionGroup.credits,
  ),

  watchRegion(
    'watch_region',
    DiscoverValue.countryCode,
    DiscoverOptionGroup.availability,
  ),
  providers(
    'with_watch_providers',
    DiscoverValue.ids,
    DiscoverOptionGroup.availability,
  ),
  excludedProviders(
    'without_watch_providers',
    DiscoverValue.ids,
    DiscoverOptionGroup.availability,
  ),
  monetization(
    'with_watch_monetization_types',
    DiscoverValue.monetization,
    DiscoverOptionGroup.availability,
  );

  const MovieDiscoverOption(
    this.queryKey,
    this.valueType, [
    this.group = DiscoverOptionGroup.release,
  ]);

  final String queryKey;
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
      // Many keyboards, such as the Russian one, type a decimal comma.
      DiscoverValue.rating => value.replaceAll(',', '.'),
      _ => value,
    };
  }
}
