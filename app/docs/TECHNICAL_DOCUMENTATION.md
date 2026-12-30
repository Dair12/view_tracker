# ViewTracker technical documentation

## Scope and routes

ViewTracker is a Flutter application for Android and local Chrome development. TMDB supplies catalog metadata over HTTPS. Drift and SQLite store cached movie data and the personal library. SharedPreferences stores the theme, language and background-refresh preference. The app has no separate backend or user accounts.

| Route | Implemented behavior |
| --- | --- |
| `/home` | Lazy, paginated Popular feed with offline cache, pull-to-refresh, and a Filter & sort sheet. Discover filters include genres, year, upcoming releases, ratings, runtime, release types, language, region, credits, keywords, and streaming availability. |
| `/home/search` | Title search from the Home app bar with a 350 ms debounce. The previous results stay visible while typing and during the next request. Stale responses are ignored. |
| `/library` | Reactive list of saved movies with All, Watched, Plan to Watch, and Dropped filters. Entries show the saved personal rating and full note when present, and sort by most recent update and then title. |
| `/movies/:id` | Poster, synopsis, dates, runtime, genres, and TMDB rating. The summary stays available if the detail request fails. Status controls save or remove the movie. |
| `/movies/:id/edit` | Create or edit status, favorite, optional integer rating from 1 to 10, and optional note up to 500 characters. Clearing an optional field clears its stored value. Saved entries load and edit locally. |
| `/settings` | System, Light, and Dark theme choices, device, English, or Russian language, opt-in daily background refresh and reminders, manual refresh, and About with TMDB attribution. |

Planned features include separate Trending and Now Playing feeds, search-specific filters, favorites filtering, library sort options and statistics, and JSON backup and restore.

## Navigation, lifecycle and presentation

`lib/ui/app_router.dart` uses a `StatefulShellRoute` and indexed navigators for the Home, Library, and Settings tabs. Movie details and editor routes validate a numeric TMDB ID and open above the tabs. Back restores the previous route. `MovieListDetail` measures available width and shows a separate details pane at 600 dp and above. The list stays mounted across the breakpoint. Each tab retains its selected movie in Riverpod, and the editor keeps its controllers and unsaved draft across rotation.

Home uses `AppLifecycleListener` to recheck the active query when it is at least one hour old. Failed and cached loads can retry on resume after one minute. Active refreshes and pagination suppress duplicate resume requests. The listener and text controllers are disposed with their screens.

`AppTheme` defines the Material 3 light and dark `ColorScheme`s, the Reddit Sans text theme and the component themes, with standard padded touch targets. `AppColors` is a theme extension for the few colors that have no Material role. Shared pieces (`Pill`, `PillSelector`, `MessageView`, `AppLogo`) live in `lib/ui/widgets`. Shared poster Hero tags animate the phone list-to-details transition. The entry action animates as the saved status changes and respects reduced motion. Status controls stack when they do not fit in one row, for example at increased text scaling. Posters use `cached_network_image` with semantic labels and loading, missing-image, and failed-image placeholders.

## State and API

`lib/di/providers.dart` supplies repository interfaces, the authenticated Dio client, and Drift to Riverpod feature providers. Widgets render async state and submit user actions through injected dependencies. Repositories own HTTP calls, database queries, transactions, and persisted field validation. Dart DTOs use nullable fields and typed JSON mapping. `DailySyncResult` is a sealed outcome type. Theme display uses a Dart extension.

`lib/data/api/tmdb_api.dart` provides Retrofit interfaces for `/movie/popular`, `/discover/movie`, `/search/movie`, `/movie/{movie_id}`, and `/genre/movie/list`. The app loads `TMDB_TOKEN` from Dart defines and sends it as a Bearer header. Repository errors give user-facing messages and the UI offers retry. Posters use TMDB's `w500` CDN URL. The **About** section uses a bundled official TMDB logo and the required notice. [TMDB requirements](https://developer.themoviedb.org/docs/faq)

Discover's upcoming modes use the device calendar and TMDB primary release dates. Including upcoming applies no additional date bound. Excluding upcoming accepts release dates through today. Upcoming only starts tomorrow and requires a scheduled date. Explicit primary date bounds still apply.

## Languages

`lib/di/language_providers.dart` resolves the app locale from the saved choice or the device languages, with English as the fallback. Widgets read `context.l10n`; repositories, notifiers and the background task get the same translations from `appLocalizationsProvider`. Changing the language rebuilds the movie repository, so Home, Search, Details and genres load again. `TmdbMovieRepository` sends `language=ru-RU` for Russian and makes a second, English request only when a synopsis is missing. A **Results language** chosen in the filters takes priority.

Library rows show the title that was stored when the movie was saved. Opening the movie, or a Popular refresh that contains it, stores the title in the current language.

## Persistence and offline behavior

| Drift table | Purpose |
| --- | --- |
| `movies` | TMDB ID, title, overview, poster, release date, runtime, public rating, genres and fetch timestamp. |
| `library_entries` | Movie foreign key, status, favorite, personal rating, note, update timestamp. |
| `feed_items` | Feed name, page and position, movie foreign key and fetch timestamp. |

`AppDatabase` enables foreign keys. The v1 → v2 migration creates `feed_items`; schema fixtures and tests verify that old library data survives. The Drift repository watches the library and individual movie statuses. Library edits upsert movie and personal data in one transaction. A catalog summary preserves runtime and genre details stored earlier.

The default Popular query shows page one from Drift while the initial TMDB request runs. `CachedMovieRepository` writes successful Popular results transactionally and reads them back from Drift. Page-one refresh replaces the feed and invalidates its old later pages. On connection failure, Home uses any saved page and labels it with its cache timestamp. A fresh installation needs one successful request before offline browsing. This is cache-first display with API-to-database updates for Popular. Search and filtered Discover remain online queries. Settings persist `theme_mode`, `language` and `background_refresh_enabled`.

### Chrome storage

`AppDatabase` uses Drift's WebAssembly backend in Chrome. The matching SQLite module and Drift worker are served by the app from `web/`, and browser data is scoped to the origin. The native database path and isolate configuration continue to apply on Android. [Drift web setup](https://drift.simonbinder.eu/platforms/web/)

## Background work

`lib/background/background_scheduler.dart` schedules unique periodic work every 24 hours with connected-network and battery-not-low constraints. WorkManager chooses the execution time. **Run now** enqueues a one-off constrained request. Switching refresh off cancels both names.

The Android entry point in `lib/background/background_sync.dart` is registered with `@pragma('vm:entry-point')`. It uses its own provider container and awaits database close when done. Drift shares the database connection across isolates. `runDailySync` refreshes Popular page one through the cache repository and can post a Plan to Watch reminder if the library has planned titles. A cached fallback tells WorkManager to retry. Android 13+ notification permission is requested at opt-in. A denied reminder permission still allows catalog refresh.

Chrome skips WorkManager initialization and displays the Android availability of reminders in Settings.

## Build and verification

See [README.md](../README.md) for setup, tests, and release commands. The walkthrough lives in `test/app_flow_test.dart`; `integration_test/app_flow_test.dart` runs it on an Android target. Use `dart run build_runner build` after changing Retrofit, DTO, or Drift declarations. When changing a schema, also save the new schema fixture and add a migration test for preserved data.

Android declares Internet and notification permissions, uses compile SDK 37 and core library desugaring, and includes a custom ViewTracker launcher icon and a monochrome notification icon. Release tasks require the configured upload keystore via ignored `android/key.properties`. The built APK includes the build-time TMDB token. Keep tokens, signing properties, and private keystores out of Git.
