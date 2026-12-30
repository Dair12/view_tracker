import 'package:material_ui/material_ui.dart';

import '../../data/models/movie_discover_option.dart';
import '../../data/models/movie_discovery.dart';
import '../../l10n/l10n.dart';

extension MovieSortUi on MovieSort {
  String label(AppLocalizations l10n) => switch (this) {
    MovieSort.mostPopular => l10n.sortMostPopular,
    MovieSort.leastPopular => l10n.sortLeastPopular,
    MovieSort.newest => l10n.sortNewest,
    MovieSort.oldest => l10n.sortOldest,
  };

  IconData get icon => switch (this) {
    MovieSort.mostPopular => Icons.trending_up,
    MovieSort.leastPopular => Icons.trending_down,
    MovieSort.newest => Icons.event_outlined,
    MovieSort.oldest => Icons.history,
  };
}

extension UpcomingMoviesUi on UpcomingMovies {
  String label(AppLocalizations l10n) => switch (this) {
    UpcomingMovies.include => l10n.upcomingInclude,
    UpcomingMovies.exclude => l10n.upcomingExclude,
    UpcomingMovies.only => l10n.upcomingOnly,
  };
}

extension MovieDiscoverOptionUi on MovieDiscoverOption {
  String label(AppLocalizations l10n) => switch (this) {
    MovieDiscoverOption.releaseYear => l10n.optionReleaseYear,
    MovieDiscoverOption.primaryFrom => l10n.optionPrimaryFrom,
    MovieDiscoverOption.primaryTo => l10n.optionPrimaryTo,
    MovieDiscoverOption.releaseFrom => l10n.optionReleaseFrom,
    MovieDiscoverOption.releaseTo => l10n.optionReleaseTo,
    MovieDiscoverOption.region => l10n.optionRegion,
    MovieDiscoverOption.releaseType => l10n.optionReleaseType,
    MovieDiscoverOption.language => l10n.optionLanguage,
    MovieDiscoverOption.country => l10n.optionCountry,
    MovieDiscoverOption.locale => l10n.optionLocale,
    MovieDiscoverOption.excludedGenres => l10n.optionExcludedGenres,
    MovieDiscoverOption.minRating => l10n.optionMinRating,
    MovieDiscoverOption.maxRating => l10n.optionMaxRating,
    MovieDiscoverOption.minVotes => l10n.optionMinVotes,
    MovieDiscoverOption.maxVotes => l10n.optionMaxVotes,
    MovieDiscoverOption.minRuntime => l10n.optionMinRuntime,
    MovieDiscoverOption.maxRuntime => l10n.optionMaxRuntime,
    MovieDiscoverOption.certification => l10n.optionCertification,
    MovieDiscoverOption.minCertification => l10n.optionMinCertification,
    MovieDiscoverOption.maxCertification => l10n.optionMaxCertification,
    MovieDiscoverOption.certificationCountry => l10n.optionCertificationCountry,
    MovieDiscoverOption.cast => l10n.optionCast,
    MovieDiscoverOption.crew => l10n.optionCrew,
    MovieDiscoverOption.people => l10n.optionPeople,
    MovieDiscoverOption.companies => l10n.optionCompanies,
    MovieDiscoverOption.excludedCompanies => l10n.optionExcludedCompanies,
    MovieDiscoverOption.keywords => l10n.optionKeywords,
    MovieDiscoverOption.excludedKeywords => l10n.optionExcludedKeywords,
    MovieDiscoverOption.watchRegion => l10n.optionWatchRegion,
    MovieDiscoverOption.providers => l10n.optionProviders,
    MovieDiscoverOption.excludedProviders => l10n.optionExcludedProviders,
    MovieDiscoverOption.monetization => l10n.optionMonetization,
  };
}

extension MovieDiscoveryUi on MovieDiscovery {
  /// How many choices differ from the default feed; every genre and every
  /// advanced field counts as one.
  int get changeCount =>
      [
        sort != MovieDiscovery.defaults.sort,
        releaseYear != null,
        popularOnly,
        upcoming != MovieDiscovery.defaults.upcoming,
        includeAdult,
        includeVideo,
      ].where((changed) => changed).length +
      genreIds.length +
      options.length;
}
