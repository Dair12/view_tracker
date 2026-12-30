import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ru.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ru'),
  ];

  /// No description provided for @retry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get retry;

  /// No description provided for @navHome.
  ///
  /// In en, this message translates to:
  /// **'Home'**
  String get navHome;

  /// No description provided for @navLibrary.
  ///
  /// In en, this message translates to:
  /// **'Library'**
  String get navLibrary;

  /// No description provided for @settingsTitle.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settingsTitle;

  /// No description provided for @goHome.
  ///
  /// In en, this message translates to:
  /// **'Go to Home'**
  String get goHome;

  /// No description provided for @invalidMovieId.
  ///
  /// In en, this message translates to:
  /// **'Invalid movie ID.'**
  String get invalidMovieId;

  /// No description provided for @pageNotFound.
  ///
  /// In en, this message translates to:
  /// **'Page not found.'**
  String get pageNotFound;

  /// No description provided for @errorNoConnection.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. Check your network and try again.'**
  String get errorNoConnection;

  /// No description provided for @errorInvalidToken.
  ///
  /// In en, this message translates to:
  /// **'Invalid TMDB token. Check the value in env.json.'**
  String get errorInvalidToken;

  /// No description provided for @errorMissingToken.
  ///
  /// In en, this message translates to:
  /// **'TMDB_TOKEN is missing. Run the app with --dart-define-from-file=env.json'**
  String get errorMissingToken;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'Server error ({status}). Please try again later.'**
  String errorServer(String status);

  /// No description provided for @errorLoadMovies.
  ///
  /// In en, this message translates to:
  /// **'Could not load movies. Please try again.'**
  String get errorLoadMovies;

  /// No description provided for @errorDetailsUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Movie details are unavailable.'**
  String get errorDetailsUnavailable;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @errorLoadMore.
  ///
  /// In en, this message translates to:
  /// **'Could not load more movies. Please try again.'**
  String get errorLoadMore;

  /// No description provided for @errorRefresh.
  ///
  /// In en, this message translates to:
  /// **'Could not refresh movies.'**
  String get errorRefresh;

  /// No description provided for @errorLoadEntry.
  ///
  /// In en, this message translates to:
  /// **'Could not load the library entry.'**
  String get errorLoadEntry;

  /// No description provided for @errorLoadMovie.
  ///
  /// In en, this message translates to:
  /// **'Could not load the movie.'**
  String get errorLoadMovie;

  /// No description provided for @errorLoadDetails.
  ///
  /// In en, this message translates to:
  /// **'Could not load movie details. Please try again.'**
  String get errorLoadDetails;

  /// No description provided for @errorLoadLibrary.
  ///
  /// In en, this message translates to:
  /// **'Could not load your library. Please try again.'**
  String get errorLoadLibrary;

  /// No description provided for @errorSaveMovie.
  ///
  /// In en, this message translates to:
  /// **'Could not save the movie. Please try again.'**
  String get errorSaveMovie;

  /// No description provided for @errorRemoveMovie.
  ///
  /// In en, this message translates to:
  /// **'Could not remove the movie. Please try again.'**
  String get errorRemoveMovie;

  /// No description provided for @errorSaveTheme.
  ///
  /// In en, this message translates to:
  /// **'Could not save the theme. Please try again.'**
  String get errorSaveTheme;

  /// No description provided for @errorSaveSetting.
  ///
  /// In en, this message translates to:
  /// **'Could not save the setting. Please try again.'**
  String get errorSaveSetting;

  /// No description provided for @errorSchedule.
  ///
  /// In en, this message translates to:
  /// **'Could not schedule the background refresh. Please try again.'**
  String get errorSchedule;

  /// No description provided for @searchMovies.
  ///
  /// In en, this message translates to:
  /// **'Search movies'**
  String get searchMovies;

  /// No description provided for @noMoviesFound.
  ///
  /// In en, this message translates to:
  /// **'No movies found'**
  String get noMoviesFound;

  /// No description provided for @noMoviesMatchFilters.
  ///
  /// In en, this message translates to:
  /// **'No movies match these filters'**
  String get noMoviesMatchFilters;

  /// No description provided for @refreshingSavedMovies.
  ///
  /// In en, this message translates to:
  /// **'Refreshing saved movies'**
  String get refreshingSavedMovies;

  /// No description provided for @offlineNotice.
  ///
  /// In en, this message translates to:
  /// **'Offline. Showing movies saved {savedAt}.'**
  String offlineNotice(String savedAt);

  /// No description provided for @endOfList.
  ///
  /// In en, this message translates to:
  /// **'You\'ve reached the end'**
  String get endOfList;

  /// No description provided for @loadingMovies.
  ///
  /// In en, this message translates to:
  /// **'Loading movies'**
  String get loadingMovies;

  /// No description provided for @posterOf.
  ///
  /// In en, this message translates to:
  /// **'Poster of {title}'**
  String posterOf(String title);

  /// No description provided for @unknownYear.
  ///
  /// In en, this message translates to:
  /// **'Unknown year'**
  String get unknownYear;

  /// No description provided for @tmdbRating.
  ///
  /// In en, this message translates to:
  /// **'TMDB rating {rating}'**
  String tmdbRating(String rating);

  /// No description provided for @tmdbRatingOutOfTen.
  ///
  /// In en, this message translates to:
  /// **'TMDB rating {rating} / 10'**
  String tmdbRatingOutOfTen(String rating);

  /// No description provided for @notRated.
  ///
  /// In en, this message translates to:
  /// **'Not yet rated on TMDB'**
  String get notRated;

  /// No description provided for @yourRating.
  ///
  /// In en, this message translates to:
  /// **'Your rating {rating}/10'**
  String yourRating(int rating);

  /// No description provided for @yourNote.
  ///
  /// In en, this message translates to:
  /// **'Your note'**
  String get yourNote;

  /// No description provided for @filterAndSort.
  ///
  /// In en, this message translates to:
  /// **'Filter & sort'**
  String get filterAndSort;

  /// No description provided for @filterAndSortMovies.
  ///
  /// In en, this message translates to:
  /// **'Filter and sort movies'**
  String get filterAndSortMovies;

  /// No description provided for @closeFilters.
  ///
  /// In en, this message translates to:
  /// **'Close filters'**
  String get closeFilters;

  /// No description provided for @filterChanges.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 change} other{{count} changes}}'**
  String filterChanges(int count);

  /// No description provided for @sortBy.
  ///
  /// In en, this message translates to:
  /// **'Sort by'**
  String get sortBy;

  /// No description provided for @sortMostPopular.
  ///
  /// In en, this message translates to:
  /// **'Most popular'**
  String get sortMostPopular;

  /// No description provided for @sortLeastPopular.
  ///
  /// In en, this message translates to:
  /// **'Least popular'**
  String get sortLeastPopular;

  /// No description provided for @sortNewest.
  ///
  /// In en, this message translates to:
  /// **'Newest releases'**
  String get sortNewest;

  /// No description provided for @sortOldest.
  ///
  /// In en, this message translates to:
  /// **'Oldest releases'**
  String get sortOldest;

  /// No description provided for @releaseYear.
  ///
  /// In en, this message translates to:
  /// **'Release year'**
  String get releaseYear;

  /// No description provided for @anyYear.
  ///
  /// In en, this message translates to:
  /// **'Any year'**
  String get anyYear;

  /// No description provided for @enterFourDigitYear.
  ///
  /// In en, this message translates to:
  /// **'Enter a four-digit year.'**
  String get enterFourDigitYear;

  /// No description provided for @popularOnly.
  ///
  /// In en, this message translates to:
  /// **'Popular movies only'**
  String get popularOnly;

  /// No description provided for @popularOnlyHint.
  ///
  /// In en, this message translates to:
  /// **'Top {count} matches by TMDB popularity'**
  String popularOnlyHint(int count);

  /// No description provided for @upcomingMovies.
  ///
  /// In en, this message translates to:
  /// **'Upcoming movies'**
  String get upcomingMovies;

  /// No description provided for @upcomingInclude.
  ///
  /// In en, this message translates to:
  /// **'Include'**
  String get upcomingInclude;

  /// No description provided for @upcomingExclude.
  ///
  /// In en, this message translates to:
  /// **'Exclude'**
  String get upcomingExclude;

  /// No description provided for @upcomingOnly.
  ///
  /// In en, this message translates to:
  /// **'Only'**
  String get upcomingOnly;

  /// No description provided for @upcomingHint.
  ///
  /// In en, this message translates to:
  /// **'Upcoming uses scheduled primary release dates.'**
  String get upcomingHint;

  /// No description provided for @genres.
  ///
  /// In en, this message translates to:
  /// **'Genres'**
  String get genres;

  /// No description provided for @loadingGenres.
  ///
  /// In en, this message translates to:
  /// **'Loading genres'**
  String get loadingGenres;

  /// No description provided for @errorLoadGenres.
  ///
  /// In en, this message translates to:
  /// **'Could not load genres.'**
  String get errorLoadGenres;

  /// No description provided for @retryGenres.
  ///
  /// In en, this message translates to:
  /// **'Retry genres'**
  String get retryGenres;

  /// No description provided for @noGenres.
  ///
  /// In en, this message translates to:
  /// **'No genres available.'**
  String get noGenres;

  /// No description provided for @genresHint.
  ///
  /// In en, this message translates to:
  /// **'Match any selected genre.'**
  String get genresHint;

  /// No description provided for @advancedFilters.
  ///
  /// In en, this message translates to:
  /// **'Advanced TMDB filters'**
  String get advancedFilters;

  /// No description provided for @advancedFiltersHint.
  ///
  /// In en, this message translates to:
  /// **'Ratings, credits and availability'**
  String get advancedFiltersHint;

  /// No description provided for @reset.
  ///
  /// In en, this message translates to:
  /// **'Reset'**
  String get reset;

  /// No description provided for @apply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get apply;

  /// No description provided for @includeAdult.
  ///
  /// In en, this message translates to:
  /// **'Include adult titles'**
  String get includeAdult;

  /// No description provided for @includeVideos.
  ///
  /// In en, this message translates to:
  /// **'Include videos'**
  String get includeVideos;

  /// No description provided for @groupRelease.
  ///
  /// In en, this message translates to:
  /// **'Release, language and country'**
  String get groupRelease;

  /// No description provided for @groupRatings.
  ///
  /// In en, this message translates to:
  /// **'Ratings, runtime and certifications'**
  String get groupRatings;

  /// No description provided for @groupCredits.
  ///
  /// In en, this message translates to:
  /// **'Credits, companies and keywords'**
  String get groupCredits;

  /// No description provided for @groupAvailability.
  ///
  /// In en, this message translates to:
  /// **'Streaming availability'**
  String get groupAvailability;

  /// No description provided for @creditsHint.
  ///
  /// In en, this message translates to:
  /// **'Use TMDB IDs. A comma means all, and a pipe means any.'**
  String get creditsHint;

  /// No description provided for @releaseTypesHint.
  ///
  /// In en, this message translates to:
  /// **'Release types: 1 premiere, 2 limited theatrical, 3 theatrical, 4 digital, 5 physical, 6 TV.'**
  String get releaseTypesHint;

  /// No description provided for @certificationNeedsRegion.
  ///
  /// In en, this message translates to:
  /// **'Set a release region for certification.'**
  String get certificationNeedsRegion;

  /// No description provided for @streamingNeedsRegion.
  ///
  /// In en, this message translates to:
  /// **'Set a streaming region first.'**
  String get streamingNeedsRegion;

  /// No description provided for @useValue.
  ///
  /// In en, this message translates to:
  /// **'Use {expected}.'**
  String useValue(String expected);

  /// No description provided for @exampleYear.
  ///
  /// In en, this message translates to:
  /// **'Four-digit year'**
  String get exampleYear;

  /// No description provided for @exampleDate.
  ///
  /// In en, this message translates to:
  /// **'YYYY-MM-DD'**
  String get exampleDate;

  /// No description provided for @exampleRating.
  ///
  /// In en, this message translates to:
  /// **'0 to 10'**
  String get exampleRating;

  /// No description provided for @exampleCount.
  ///
  /// In en, this message translates to:
  /// **'Any'**
  String get exampleCount;

  /// No description provided for @monetizationValues.
  ///
  /// In en, this message translates to:
  /// **'flatrate, free, ads, rent or buy'**
  String get monetizationValues;

  /// No description provided for @expectedCountry.
  ///
  /// In en, this message translates to:
  /// **'a country code such as US'**
  String get expectedCountry;

  /// No description provided for @expectedLanguage.
  ///
  /// In en, this message translates to:
  /// **'a language code such as en'**
  String get expectedLanguage;

  /// No description provided for @expectedLocale.
  ///
  /// In en, this message translates to:
  /// **'a locale such as en-US'**
  String get expectedLocale;

  /// No description provided for @expectedYear.
  ///
  /// In en, this message translates to:
  /// **'a four-digit year'**
  String get expectedYear;

  /// No description provided for @expectedDate.
  ///
  /// In en, this message translates to:
  /// **'YYYY-MM-DD'**
  String get expectedDate;

  /// No description provided for @expectedRating.
  ///
  /// In en, this message translates to:
  /// **'a number from 0 to 10'**
  String get expectedRating;

  /// No description provided for @expectedCount.
  ///
  /// In en, this message translates to:
  /// **'a non-negative whole number'**
  String get expectedCount;

  /// No description provided for @expectedIds.
  ///
  /// In en, this message translates to:
  /// **'TMDB IDs such as 12|18'**
  String get expectedIds;

  /// No description provided for @expectedReleaseTypes.
  ///
  /// In en, this message translates to:
  /// **'numbers 1–6 such as 2|3'**
  String get expectedReleaseTypes;

  /// No description provided for @optionReleaseYear.
  ///
  /// In en, this message translates to:
  /// **'Release year (TMDB year)'**
  String get optionReleaseYear;

  /// No description provided for @optionPrimaryFrom.
  ///
  /// In en, this message translates to:
  /// **'Primary release from'**
  String get optionPrimaryFrom;

  /// No description provided for @optionPrimaryTo.
  ///
  /// In en, this message translates to:
  /// **'Primary release through'**
  String get optionPrimaryTo;

  /// No description provided for @optionReleaseFrom.
  ///
  /// In en, this message translates to:
  /// **'Release date from'**
  String get optionReleaseFrom;

  /// No description provided for @optionReleaseTo.
  ///
  /// In en, this message translates to:
  /// **'Release date through'**
  String get optionReleaseTo;

  /// No description provided for @optionRegion.
  ///
  /// In en, this message translates to:
  /// **'Release region'**
  String get optionRegion;

  /// No description provided for @optionReleaseType.
  ///
  /// In en, this message translates to:
  /// **'Release types'**
  String get optionReleaseType;

  /// No description provided for @optionLanguage.
  ///
  /// In en, this message translates to:
  /// **'Original language'**
  String get optionLanguage;

  /// No description provided for @optionCountry.
  ///
  /// In en, this message translates to:
  /// **'Country of origin'**
  String get optionCountry;

  /// No description provided for @optionLocale.
  ///
  /// In en, this message translates to:
  /// **'Results language'**
  String get optionLocale;

  /// No description provided for @optionExcludedGenres.
  ///
  /// In en, this message translates to:
  /// **'Exclude genre IDs'**
  String get optionExcludedGenres;

  /// No description provided for @optionMinRating.
  ///
  /// In en, this message translates to:
  /// **'Minimum TMDB rating'**
  String get optionMinRating;

  /// No description provided for @optionMaxRating.
  ///
  /// In en, this message translates to:
  /// **'Maximum TMDB rating'**
  String get optionMaxRating;

  /// No description provided for @optionMinVotes.
  ///
  /// In en, this message translates to:
  /// **'Minimum votes'**
  String get optionMinVotes;

  /// No description provided for @optionMaxVotes.
  ///
  /// In en, this message translates to:
  /// **'Maximum votes'**
  String get optionMaxVotes;

  /// No description provided for @optionMinRuntime.
  ///
  /// In en, this message translates to:
  /// **'Minimum runtime (min)'**
  String get optionMinRuntime;

  /// No description provided for @optionMaxRuntime.
  ///
  /// In en, this message translates to:
  /// **'Maximum runtime (min)'**
  String get optionMaxRuntime;

  /// No description provided for @optionCertification.
  ///
  /// In en, this message translates to:
  /// **'Certification'**
  String get optionCertification;

  /// No description provided for @optionMinCertification.
  ///
  /// In en, this message translates to:
  /// **'Minimum certification'**
  String get optionMinCertification;

  /// No description provided for @optionMaxCertification.
  ///
  /// In en, this message translates to:
  /// **'Maximum certification'**
  String get optionMaxCertification;

  /// No description provided for @optionCertificationCountry.
  ///
  /// In en, this message translates to:
  /// **'Certification country'**
  String get optionCertificationCountry;

  /// No description provided for @optionCast.
  ///
  /// In en, this message translates to:
  /// **'Cast IDs'**
  String get optionCast;

  /// No description provided for @optionCrew.
  ///
  /// In en, this message translates to:
  /// **'Crew IDs'**
  String get optionCrew;

  /// No description provided for @optionPeople.
  ///
  /// In en, this message translates to:
  /// **'Cast or crew IDs'**
  String get optionPeople;

  /// No description provided for @optionCompanies.
  ///
  /// In en, this message translates to:
  /// **'Production company IDs'**
  String get optionCompanies;

  /// No description provided for @optionExcludedCompanies.
  ///
  /// In en, this message translates to:
  /// **'Exclude production company IDs'**
  String get optionExcludedCompanies;

  /// No description provided for @optionKeywords.
  ///
  /// In en, this message translates to:
  /// **'Keyword IDs'**
  String get optionKeywords;

  /// No description provided for @optionExcludedKeywords.
  ///
  /// In en, this message translates to:
  /// **'Exclude keyword IDs'**
  String get optionExcludedKeywords;

  /// No description provided for @optionWatchRegion.
  ///
  /// In en, this message translates to:
  /// **'Streaming region'**
  String get optionWatchRegion;

  /// No description provided for @optionProviders.
  ///
  /// In en, this message translates to:
  /// **'Watch provider IDs'**
  String get optionProviders;

  /// No description provided for @optionExcludedProviders.
  ///
  /// In en, this message translates to:
  /// **'Exclude watch provider IDs'**
  String get optionExcludedProviders;

  /// No description provided for @optionMonetization.
  ///
  /// In en, this message translates to:
  /// **'Availability types'**
  String get optionMonetization;

  /// No description provided for @statusWatched.
  ///
  /// In en, this message translates to:
  /// **'Watched'**
  String get statusWatched;

  /// No description provided for @statusPlanToWatch.
  ///
  /// In en, this message translates to:
  /// **'Plan to Watch'**
  String get statusPlanToWatch;

  /// No description provided for @statusDropped.
  ///
  /// In en, this message translates to:
  /// **'Dropped'**
  String get statusDropped;

  /// No description provided for @libraryTitle.
  ///
  /// In en, this message translates to:
  /// **'My Library'**
  String get libraryTitle;

  /// No description provided for @filterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get filterAll;

  /// No description provided for @libraryEmptyForStatus.
  ///
  /// In en, this message translates to:
  /// **'No movies in {status}'**
  String libraryEmptyForStatus(String status);

  /// No description provided for @libraryEmpty.
  ///
  /// In en, this message translates to:
  /// **'No saved movies yet'**
  String get libraryEmpty;

  /// No description provided for @libraryEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Open a movie and choose Watched, Plan to Watch or Dropped.'**
  String get libraryEmptyHint;

  /// No description provided for @browseMovies.
  ///
  /// In en, this message translates to:
  /// **'Browse movies'**
  String get browseMovies;

  /// No description provided for @selectMovie.
  ///
  /// In en, this message translates to:
  /// **'Select a movie to see its details'**
  String get selectMovie;

  /// No description provided for @libraryEntry.
  ///
  /// In en, this message translates to:
  /// **'Library entry'**
  String get libraryEntry;

  /// No description provided for @loadingLibraryEntry.
  ///
  /// In en, this message translates to:
  /// **'Loading library entry'**
  String get loadingLibraryEntry;

  /// No description provided for @addEntry.
  ///
  /// In en, this message translates to:
  /// **'Add entry'**
  String get addEntry;

  /// No description provided for @editEntry.
  ///
  /// In en, this message translates to:
  /// **'Edit entry'**
  String get editEntry;

  /// No description provided for @saveEntry.
  ///
  /// In en, this message translates to:
  /// **'Save entry'**
  String get saveEntry;

  /// No description provided for @saving.
  ///
  /// In en, this message translates to:
  /// **'Saving…'**
  String get saving;

  /// No description provided for @status.
  ///
  /// In en, this message translates to:
  /// **'Status'**
  String get status;

  /// No description provided for @favorite.
  ///
  /// In en, this message translates to:
  /// **'Favorite'**
  String get favorite;

  /// No description provided for @personalRating.
  ///
  /// In en, this message translates to:
  /// **'Personal rating (optional)'**
  String get personalRating;

  /// No description provided for @personalRatingHint.
  ///
  /// In en, this message translates to:
  /// **'Whole number from 1 to 10'**
  String get personalRatingHint;

  /// No description provided for @errorRatingRange.
  ///
  /// In en, this message translates to:
  /// **'Enter a rating from 1 to 10.'**
  String get errorRatingRange;

  /// No description provided for @noteOptional.
  ///
  /// In en, this message translates to:
  /// **'Note (optional)'**
  String get noteOptional;

  /// No description provided for @errorNoteTooLong.
  ///
  /// In en, this message translates to:
  /// **'Keep the note to 500 characters.'**
  String get errorNoteTooLong;

  /// No description provided for @searchHint.
  ///
  /// In en, this message translates to:
  /// **'Type a movie title to search'**
  String get searchHint;

  /// No description provided for @searchNoResults.
  ///
  /// In en, this message translates to:
  /// **'No movies found for “{query}”'**
  String searchNoResults(String query);

  /// No description provided for @clearSearch.
  ///
  /// In en, this message translates to:
  /// **'Clear search'**
  String get clearSearch;

  /// No description provided for @movieDetails.
  ///
  /// In en, this message translates to:
  /// **'Movie details'**
  String get movieDetails;

  /// No description provided for @closeDetails.
  ///
  /// In en, this message translates to:
  /// **'Close details'**
  String get closeDetails;

  /// No description provided for @loadingMovieDetails.
  ///
  /// In en, this message translates to:
  /// **'Loading movie details'**
  String get loadingMovieDetails;

  /// No description provided for @releaseDateUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Release date unavailable'**
  String get releaseDateUnavailable;

  /// No description provided for @releasedOn.
  ///
  /// In en, this message translates to:
  /// **'Released {date}'**
  String releasedOn(String date);

  /// No description provided for @runtimeMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String runtimeMinutes(int minutes);

  /// No description provided for @runtimeUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Runtime unavailable'**
  String get runtimeUnavailable;

  /// No description provided for @synopsis.
  ///
  /// In en, this message translates to:
  /// **'Synopsis'**
  String get synopsis;

  /// No description provided for @noSynopsis.
  ///
  /// In en, this message translates to:
  /// **'No synopsis available.'**
  String get noSynopsis;

  /// No description provided for @myLibrarySection.
  ///
  /// In en, this message translates to:
  /// **'My library'**
  String get myLibrarySection;

  /// No description provided for @removedFromLibrary.
  ///
  /// In en, this message translates to:
  /// **'Removed from your library'**
  String get removedFromLibrary;

  /// No description provided for @savedToStatus.
  ///
  /// In en, this message translates to:
  /// **'Saved to {status}'**
  String savedToStatus(String status);

  /// No description provided for @editLibraryEntry.
  ///
  /// In en, this message translates to:
  /// **'Edit library entry'**
  String get editLibraryEntry;

  /// No description provided for @addLibraryEntry.
  ///
  /// In en, this message translates to:
  /// **'Add library entry'**
  String get addLibraryEntry;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get themeSystem;

  /// No description provided for @themeSystemHint.
  ///
  /// In en, this message translates to:
  /// **'Follow the phone\'s dark theme setting'**
  String get themeSystemHint;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeLightHint.
  ///
  /// In en, this message translates to:
  /// **'Always use the light theme'**
  String get themeLightHint;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @themeDarkHint.
  ///
  /// In en, this message translates to:
  /// **'Always use the dark theme'**
  String get themeDarkHint;

  /// No description provided for @languageSection.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get languageSection;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'Device language'**
  String get languageSystem;

  /// No description provided for @errorSaveLanguage.
  ///
  /// In en, this message translates to:
  /// **'Could not save the language. Please try again.'**
  String get errorSaveLanguage;

  /// No description provided for @background.
  ///
  /// In en, this message translates to:
  /// **'Background'**
  String get background;

  /// No description provided for @dailyRefresh.
  ///
  /// In en, this message translates to:
  /// **'Daily refresh and reminders'**
  String get dailyRefresh;

  /// No description provided for @dailyRefreshHint.
  ///
  /// In en, this message translates to:
  /// **'Once a day, when online and the battery is not low: updates Popular movies and reminds you about Plan to Watch.'**
  String get dailyRefreshHint;

  /// No description provided for @runNow.
  ///
  /// In en, this message translates to:
  /// **'Run now'**
  String get runNow;

  /// No description provided for @runNowHint.
  ///
  /// In en, this message translates to:
  /// **'Start the background refresh right away'**
  String get runNowHint;

  /// No description provided for @androidOnly.
  ///
  /// In en, this message translates to:
  /// **'Daily refresh and reminders are available on Android.'**
  String get androidOnly;

  /// No description provided for @about.
  ///
  /// In en, this message translates to:
  /// **'About'**
  String get about;

  /// No description provided for @tmdbLogo.
  ///
  /// In en, this message translates to:
  /// **'The Movie Database logo'**
  String get tmdbLogo;

  /// No description provided for @tmdbNotice.
  ///
  /// In en, this message translates to:
  /// **'This product uses the TMDB API but is not endorsed or certified by TMDB.'**
  String get tmdbNotice;

  /// No description provided for @notificationsOff.
  ///
  /// In en, this message translates to:
  /// **'Notifications are off, so there will be no reminders. Movies still refresh daily.'**
  String get notificationsOff;

  /// No description provided for @refreshStarted.
  ///
  /// In en, this message translates to:
  /// **'Refresh started in the background.'**
  String get refreshStarted;

  /// No description provided for @reminderChannel.
  ///
  /// In en, this message translates to:
  /// **'Plan to Watch reminders'**
  String get reminderChannel;

  /// No description provided for @reminderChannelHint.
  ///
  /// In en, this message translates to:
  /// **'A daily reminder about the movies you plan to watch'**
  String get reminderChannelHint;

  /// No description provided for @reminderTitle.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{You have 1 movie to watch} other{You have {count} movies to watch}}'**
  String reminderTitle(int count);

  /// No description provided for @reminderMore.
  ///
  /// In en, this message translates to:
  /// **'{titles} and {count} more'**
  String reminderMore(String titles, int count);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ru'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ru':
      return AppLocalizationsRu();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
