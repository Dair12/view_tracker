// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get retry => 'Retry';

  @override
  String get navHome => 'Home';

  @override
  String get navLibrary => 'Library';

  @override
  String get settingsTitle => 'Settings';

  @override
  String get goHome => 'Go to Home';

  @override
  String get invalidMovieId => 'Invalid movie ID.';

  @override
  String get pageNotFound => 'Page not found.';

  @override
  String get errorNoConnection =>
      'No internet connection. Check your network and try again.';

  @override
  String get errorInvalidToken =>
      'Invalid TMDB token. Check the value in env.json.';

  @override
  String get errorMissingToken =>
      'TMDB_TOKEN is missing. Run the app with --dart-define-from-file=env.json';

  @override
  String errorServer(String status) {
    return 'Server error ($status). Please try again later.';
  }

  @override
  String get errorLoadMovies => 'Could not load movies. Please try again.';

  @override
  String get errorDetailsUnavailable => 'Movie details are unavailable.';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get errorLoadMore => 'Could not load more movies. Please try again.';

  @override
  String get errorRefresh => 'Could not refresh movies.';

  @override
  String get errorLoadEntry => 'Could not load the library entry.';

  @override
  String get errorLoadMovie => 'Could not load the movie.';

  @override
  String get errorLoadDetails =>
      'Could not load movie details. Please try again.';

  @override
  String get errorLoadLibrary =>
      'Could not load your library. Please try again.';

  @override
  String get errorSaveMovie => 'Could not save the movie. Please try again.';

  @override
  String get errorRemoveMovie =>
      'Could not remove the movie. Please try again.';

  @override
  String get errorSaveTheme => 'Could not save the theme. Please try again.';

  @override
  String get errorSaveSetting =>
      'Could not save the setting. Please try again.';

  @override
  String get errorSchedule =>
      'Could not schedule the background refresh. Please try again.';

  @override
  String get searchMovies => 'Search movies';

  @override
  String get noMoviesFound => 'No movies found';

  @override
  String get noMoviesMatchFilters => 'No movies match these filters';

  @override
  String get refreshingSavedMovies => 'Refreshing saved movies';

  @override
  String offlineNotice(String savedAt) {
    return 'Offline. Showing movies saved $savedAt.';
  }

  @override
  String get endOfList => 'You\'ve reached the end';

  @override
  String get loadingMovies => 'Loading movies';

  @override
  String posterOf(String title) {
    return 'Poster of $title';
  }

  @override
  String get unknownYear => 'Unknown year';

  @override
  String tmdbRating(String rating) {
    return 'TMDB rating $rating';
  }

  @override
  String tmdbRatingOutOfTen(String rating) {
    return 'TMDB rating $rating / 10';
  }

  @override
  String get notRated => 'Not yet rated on TMDB';

  @override
  String yourRating(int rating) {
    return 'Your rating $rating/10';
  }

  @override
  String get yourNote => 'Your note';

  @override
  String get filterAndSort => 'Filter & sort';

  @override
  String get filterAndSortMovies => 'Filter and sort movies';

  @override
  String get closeFilters => 'Close filters';

  @override
  String filterChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count changes',
      one: '1 change',
    );
    return '$_temp0';
  }

  @override
  String get sortBy => 'Sort by';

  @override
  String get sortMostPopular => 'Most popular';

  @override
  String get sortLeastPopular => 'Least popular';

  @override
  String get sortNewest => 'Newest releases';

  @override
  String get sortOldest => 'Oldest releases';

  @override
  String get releaseYear => 'Release year';

  @override
  String get anyYear => 'Any year';

  @override
  String get enterFourDigitYear => 'Enter a four-digit year.';

  @override
  String get popularOnly => 'Popular movies only';

  @override
  String popularOnlyHint(int count) {
    return 'Top $count matches by TMDB popularity';
  }

  @override
  String get upcomingMovies => 'Upcoming movies';

  @override
  String get upcomingInclude => 'Include';

  @override
  String get upcomingExclude => 'Exclude';

  @override
  String get upcomingOnly => 'Only';

  @override
  String get upcomingHint => 'Upcoming uses scheduled primary release dates.';

  @override
  String get genres => 'Genres';

  @override
  String get loadingGenres => 'Loading genres';

  @override
  String get errorLoadGenres => 'Could not load genres.';

  @override
  String get retryGenres => 'Retry genres';

  @override
  String get noGenres => 'No genres available.';

  @override
  String get genresHint => 'Match any selected genre.';

  @override
  String get advancedFilters => 'Advanced TMDB filters';

  @override
  String get advancedFiltersHint => 'Ratings, credits and availability';

  @override
  String get reset => 'Reset';

  @override
  String get apply => 'Apply';

  @override
  String get includeAdult => 'Include adult titles';

  @override
  String get includeVideos => 'Include videos';

  @override
  String get groupRelease => 'Release, language and country';

  @override
  String get groupRatings => 'Ratings, runtime and certifications';

  @override
  String get groupCredits => 'Credits, companies and keywords';

  @override
  String get groupAvailability => 'Streaming availability';

  @override
  String get creditsHint =>
      'Use TMDB IDs. A comma means all, and a pipe means any.';

  @override
  String get releaseTypesHint =>
      'Release types: 1 premiere, 2 limited theatrical, 3 theatrical, 4 digital, 5 physical, 6 TV.';

  @override
  String get certificationNeedsRegion =>
      'Set a release region for certification.';

  @override
  String get streamingNeedsRegion => 'Set a streaming region first.';

  @override
  String useValue(String expected) {
    return 'Use $expected.';
  }

  @override
  String get exampleYear => 'Four-digit year';

  @override
  String get exampleDate => 'YYYY-MM-DD';

  @override
  String get exampleRating => '0 to 10';

  @override
  String get exampleCount => 'Any';

  @override
  String get monetizationValues => 'flatrate, free, ads, rent or buy';

  @override
  String get expectedCountry => 'a country code such as US';

  @override
  String get expectedLanguage => 'a language code such as en';

  @override
  String get expectedLocale => 'a locale such as en-US';

  @override
  String get expectedYear => 'a four-digit year';

  @override
  String get expectedDate => 'YYYY-MM-DD';

  @override
  String get expectedRating => 'a number from 0 to 10';

  @override
  String get expectedCount => 'a non-negative whole number';

  @override
  String get expectedIds => 'TMDB IDs such as 12|18';

  @override
  String get expectedReleaseTypes => 'numbers 1–6 such as 2|3';

  @override
  String get optionReleaseYear => 'Release year (TMDB year)';

  @override
  String get optionPrimaryFrom => 'Primary release from';

  @override
  String get optionPrimaryTo => 'Primary release through';

  @override
  String get optionReleaseFrom => 'Release date from';

  @override
  String get optionReleaseTo => 'Release date through';

  @override
  String get optionRegion => 'Release region';

  @override
  String get optionReleaseType => 'Release types';

  @override
  String get optionLanguage => 'Original language';

  @override
  String get optionCountry => 'Country of origin';

  @override
  String get optionLocale => 'Results language';

  @override
  String get optionExcludedGenres => 'Exclude genre IDs';

  @override
  String get optionMinRating => 'Minimum TMDB rating';

  @override
  String get optionMaxRating => 'Maximum TMDB rating';

  @override
  String get optionMinVotes => 'Minimum votes';

  @override
  String get optionMaxVotes => 'Maximum votes';

  @override
  String get optionMinRuntime => 'Minimum runtime (min)';

  @override
  String get optionMaxRuntime => 'Maximum runtime (min)';

  @override
  String get optionCertification => 'Certification';

  @override
  String get optionMinCertification => 'Minimum certification';

  @override
  String get optionMaxCertification => 'Maximum certification';

  @override
  String get optionCertificationCountry => 'Certification country';

  @override
  String get optionCast => 'Cast IDs';

  @override
  String get optionCrew => 'Crew IDs';

  @override
  String get optionPeople => 'Cast or crew IDs';

  @override
  String get optionCompanies => 'Production company IDs';

  @override
  String get optionExcludedCompanies => 'Exclude production company IDs';

  @override
  String get optionKeywords => 'Keyword IDs';

  @override
  String get optionExcludedKeywords => 'Exclude keyword IDs';

  @override
  String get optionWatchRegion => 'Streaming region';

  @override
  String get optionProviders => 'Watch provider IDs';

  @override
  String get optionExcludedProviders => 'Exclude watch provider IDs';

  @override
  String get optionMonetization => 'Availability types';

  @override
  String get statusWatched => 'Watched';

  @override
  String get statusPlanToWatch => 'Plan to Watch';

  @override
  String get statusDropped => 'Dropped';

  @override
  String get libraryTitle => 'My Library';

  @override
  String get filterAll => 'All';

  @override
  String libraryEmptyForStatus(String status) {
    return 'No movies in $status';
  }

  @override
  String get libraryEmpty => 'No saved movies yet';

  @override
  String get libraryEmptyHint =>
      'Open a movie and choose Watched, Plan to Watch or Dropped.';

  @override
  String get browseMovies => 'Browse movies';

  @override
  String get selectMovie => 'Select a movie to see its details';

  @override
  String get libraryEntry => 'Library entry';

  @override
  String get loadingLibraryEntry => 'Loading library entry';

  @override
  String get addEntry => 'Add entry';

  @override
  String get editEntry => 'Edit entry';

  @override
  String get saveEntry => 'Save entry';

  @override
  String get saving => 'Saving…';

  @override
  String get status => 'Status';

  @override
  String get favorite => 'Favorite';

  @override
  String get personalRating => 'Personal rating (optional)';

  @override
  String get personalRatingHint => 'Whole number from 1 to 10';

  @override
  String get errorRatingRange => 'Enter a rating from 1 to 10.';

  @override
  String get noteOptional => 'Note (optional)';

  @override
  String get errorNoteTooLong => 'Keep the note to 500 characters.';

  @override
  String get searchHint => 'Type a movie title to search';

  @override
  String searchNoResults(String query) {
    return 'No movies found for “$query”';
  }

  @override
  String get clearSearch => 'Clear search';

  @override
  String get movieDetails => 'Movie details';

  @override
  String get closeDetails => 'Close details';

  @override
  String get loadingMovieDetails => 'Loading movie details';

  @override
  String get releaseDateUnavailable => 'Release date unavailable';

  @override
  String releasedOn(String date) {
    return 'Released $date';
  }

  @override
  String runtimeMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get runtimeUnavailable => 'Runtime unavailable';

  @override
  String get synopsis => 'Synopsis';

  @override
  String get noSynopsis => 'No synopsis available.';

  @override
  String get myLibrarySection => 'My library';

  @override
  String get removedFromLibrary => 'Removed from your library';

  @override
  String savedToStatus(String status) {
    return 'Saved to $status';
  }

  @override
  String get editLibraryEntry => 'Edit library entry';

  @override
  String get addLibraryEntry => 'Add library entry';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeSystem => 'System default';

  @override
  String get themeSystemHint => 'Follow the phone\'s dark theme setting';

  @override
  String get themeLight => 'Light';

  @override
  String get themeLightHint => 'Always use the light theme';

  @override
  String get themeDark => 'Dark';

  @override
  String get themeDarkHint => 'Always use the dark theme';

  @override
  String get languageSection => 'Language';

  @override
  String get languageSystem => 'Device language';

  @override
  String get errorSaveLanguage =>
      'Could not save the language. Please try again.';

  @override
  String get background => 'Background';

  @override
  String get dailyRefresh => 'Daily refresh and reminders';

  @override
  String get dailyRefreshHint =>
      'Once a day, when online and the battery is not low: updates Popular movies and reminds you about Plan to Watch.';

  @override
  String get runNow => 'Run now';

  @override
  String get runNowHint => 'Start the background refresh right away';

  @override
  String get androidOnly =>
      'Daily refresh and reminders are available on Android.';

  @override
  String get about => 'About';

  @override
  String get tmdbLogo => 'The Movie Database logo';

  @override
  String get tmdbNotice =>
      'This product uses the TMDB API but is not endorsed or certified by TMDB.';

  @override
  String get notificationsOff =>
      'Notifications are off, so there will be no reminders. Movies still refresh daily.';

  @override
  String get refreshStarted => 'Refresh started in the background.';

  @override
  String get reminderChannel => 'Plan to Watch reminders';

  @override
  String get reminderChannelHint =>
      'A daily reminder about the movies you plan to watch';

  @override
  String reminderTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'You have $count movies to watch',
      one: 'You have 1 movie to watch',
    );
    return '$_temp0';
  }

  @override
  String reminderMore(String titles, int count) {
    return '$titles and $count more';
  }
}
