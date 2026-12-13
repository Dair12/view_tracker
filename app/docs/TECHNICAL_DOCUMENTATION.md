# ViewTracker

Technical documentation

Repository: [https://github.com/Dair12/view_tracker](https://github.com/Dair12/view_tracker)

## Project overview

ViewTracker is a Flutter mobile application for discovering movies, managing a personal movie library and tracking viewing history. The app retrieves movie information directly from The Movie Database (TMDB) REST API and stores cached movie data and personal library entries in a local SQLite database. There are no accounts, logins or separate backend. Users transfer their library and preferences between devices using JSON export and import.

## Core functionality

Browse popular, trending and currently released movies; search by title; view movie details; organize titles as Watched, Plan to Watch or Dropped; mark favorites; add personal ratings and notes; access cached content offline; export and restore personal data.

The current app implements the paginated Popular feed with an offline cache, title search, movie details, a Library page that lists saved movies by status, and Settings for theme and background refresh. The library entry form saves status, favorite, personal rating and note. Additional catalog categories, favorites filtering, library sorting and statistics, and backup flows describe the target architecture.

## Screens and user flows

| Screen / route | Function and behavior |
| --- | --- |
| Home `/home` | Lazy poster grid, popular/trending/now playing categories, pagination, pull-to-refresh and offline indicator. The Filter & sort sheet supports genres, year, popularity, upcoming releases and advanced TMDB filters. |
| Search `/search` | Title search with 350 ms debounce; year filter and optional genre filtering of loaded results; retain previous results while typing. |
| Movie details `/movies/:id` | Poster, synopsis, genres, release date, runtime and public rating; add or edit library entry. |
| Library `/library` | All, Watched, Plan to Watch, Dropped and Favorites; sorting, library statistics and entry removal. |
| Edit entry `/movies/:id/edit` | Form for status, favorite, optional personal rating (1–10) and note (up to 500 characters). Validate and save locally. |
| Settings `/settings` | Theme, background refresh, notifications, TMDB attribution, Export data and Import data. |
| Import `/settings/import` | Select a JSON file, validate it, review the backup summary, confirm restore and display the result. |

Open **Add library entry** or **Edit library entry** from Movie Details to use the form. Existing entries load from Drift and can be edited offline. Clearing the optional rating or note removes that value when the entry is saved.

### Navigation and visual behavior

Use `go_router` with `StatefulShellRoute.indexedStack` and Material 3 `NavigationBar` for Home, Search, Library and Settings. Details and edit routes receive a numeric movie ID. Preserve tab back stacks, scroll position and form state on rotation. Use Hero poster transitions, `AnimatedSwitcher` for status changes, semantic labels, 48 dp touch targets and text scaling.

The current router has a `StatefulShellRoute` with four tabs, Home `/home`, Search `/search`, Library `/library` and Settings `/settings`, and a `NavigationBar`. Hidden tabs stay alive in an `IndexedStack` but sit inside `HeroMode(enabled: false)`, so a poster shown on both tabs never gives two Heroes the same tag. `/movies/:id` is a root-level route: it opens above the tabs, hides the navigation bar, and Back returns to the tab and scroll position it came from. Opening `/movies/:id` directly works with a positive TMDB ID alone.

Search sends the typed title to `SearchNotifier`, which waits 350 ms after the last keystroke before it calls `MovieRepository.searchMovies` (`/search/movie`). While a new search waits or loads, the previous results stay on screen under a thin progress bar. Each request has a number, and a response for text the user has already changed is ignored, so a slow early response cannot replace newer results. Clearing the field cancels the pending search. Search needs a connection: results are not cached, and a failed search shows Retry. The year and genre filters are not implemented yet.

**Adaptive layout.** Home, Search and Library use `MovieListDetail`. When the tab is at least 600 dp wide (tablets, and most phones in landscape), the list takes two fifths of the width and the tapped movie opens in a details pane beside it, with the row highlighted; no page is pushed. Narrower tabs show the list alone, and a tapped movie opens `/movies/:id` as before. The width comes from a `LayoutBuilder`, so split-screen mode uses the space the app really has. Each tab keeps its open movie in `selectedMovieProvider`, so it survives rotation and tab switches: rotating to portrait hides the pane, and rotating back shows the same movie. Close in the pane, or Back, clears it; Back is handled by a `BackButtonListener` because go_router sends Back to the root navigator, and it is ignored when the tab is hidden or something is open above the tabs.

The Library page shows saved movies, most recently updated first, with filter chips for All, Watched, Plan to Watch and Dropped. It reads `LibraryRepository.watchLibrary`, so a status change on details appears as soon as the user returns. The selected chip survives tab switches. Favorites, sorting, statistics and removal from the list are not implemented yet.

## System architecture

The UI observes Riverpod state; widgets do not access HTTP, SQL or files directly. Repositories coordinate the TMDB client, local persistence and backup operations. Personal library data is never sent to TMDB.

```mermaid
flowchart TD
    UI[Flutter widgets / go_router] -->|user events| State[Riverpod Notifier / AsyncNotifier]
    State -->|reactive state| UI
    State -->|injected repositories| Movie[MovieRepository]
    State -->|injected repositories| Library[LibraryRepository]
    State -->|injected repositories| Backup[BackupRepository]
    Movie --> API[TMDB API - HTTPS]
    Movie --> DB[Drift / SQLite - reactive local data]
    Library --> DB
    Backup --> DB
    Backup --> JSON[JSON file - import/export]
```

### Technology stack

| Layer | Technology and purpose |
| --- | --- |
| UI / language | Flutter, Dart 3, Material 3; null safety, sealed UI states, data models, extensions and generics. |
| State and injection | `flutter_riverpod`: `Notifier`, `AsyncNotifier`, `AsyncValue`, `Provider` and `ProviderScope` overrides. |
| Navigation and async | `go_router`, `Future`, `Stream` and async/await. |
| Networking / models | `dio`, `retrofit`, `json_serializable`; typed REST clients and response DTOs. |
| Local data / images | `drift` (SQLite), `shared_preferences`, `cached_network_image` with loading and error placeholders. |
| Backup and restore | `dart:convert` for JSON; `file_picker` for selection, `path_provider` for temporary storage, `share_plus` for the share sheet; Android document picker for saving files. |
| Background / tests | `workmanager`, `flutter_local_notifications`, `flutter_test`, `mocktail`, `integration_test` and `flutter_lints`. |

### Lifecycle and state management

Initialize and dispose controllers correctly. Use `AppLifecycleListener` to refresh stale catalog data on resume without duplicating requests. Retain category, search query, scroll state and edit form draft. Use reactive Drift streams for Home and Library. Riverpod providers inject repositories and data sources.

On resume, Home refreshes the active query from page one if its last successful online load was at least an hour ago. Cached results and failed loads can retry on a later resume after one minute. The resume refresh skips active requests and keeps the current list visible during loading and on failure.

### UI states and error handling

Every asynchronous screen exposes loading, data, empty and error states with retry. Preserve cached data during refresh and display a non-blocking error when a cached list is available. Import and export expose progress, success, cancellation and actionable errors. `ThemeData` and `ColorScheme.fromSeed` provide consistent light and dark themes.

Movie details use a Riverpod `FutureProvider.autoDispose.family` keyed by movie ID. It calls `MovieRepository.getMovieDetails` and exposes a retry action on failure. When opened from Home, the screen displays the selected movie summary immediately and retains it if the detail request fails. The summary is available in memory for the current app session. A direct visit loads the details from TMDB. The detail record adds genre names and runtime, and the screen displays the full release date, TMDB rating and synopsis. Missing poster art has a placeholder. Missing date, runtime, rating and synopsis have readable fallback text.

## TMDB REST API

Base URL: `https://api.themoviedb.org/3`

All catalog calls use HTTPS and JSON. The app injects the TMDB application read access token as `TMDB_TOKEN` at build time. A Dio interceptor sends it in the `Authorization: Bearer` header. No user authentication is involved.

| GET endpoint | Purpose / parameters |
| --- | --- |
| `/movie/popular` | Popular movies; `page`, `language`. |
| `/trending/movie/week` | Weekly trending movies; `page`, `language`. |
| `/movie/now_playing` | Currently released theatrical movies; `page`, `language`, `region`. |
| `/search/movie` | Title search; `query`, `page`, `language`, `include_adult=false`, `primary_release_year` (optional). |
| `/discover/movie` | Filtered discovery with genre, release date and year, language, country, ratings, votes, runtime, certification, credits, companies, keywords, release type and streaming availability. Adult titles and videos are opt-in. |
| `/movie/{movie_id}` | Movie details by TMDB ID; `language`. |
| `/genre/movie/list` | Genre ID and name mapping; `language`. |
| `/configuration` | Image base URL and supported poster sizes. |

The upcoming selector uses TMDB's primary release dates and the device's calendar date. Include upcoming leaves the date range open unless the user specifies one. Exclude upcoming accepts releases through today. Upcoming only starts tomorrow and requires a scheduled release date. These bounds intersect any selected primary date range. TMDB Discover has no production-status filter for announced titles without release dates.

### Request and response example

```http
GET /3/search/movie?query=batman&page=1
Authorization: Bearer <TMDB_TOKEN>
```

`200 OK`

```json
{
  "page": 1,
  "total_pages": 20,
  "total_results": 400,
  "results": [
    {
      "id": 42,
      "title": "Example Movie",
      "poster_path": null,
      "release_date": "2025-01-15",
      "overview": "Example synopsis",
      "vote_average": 7.5,
      "genre_ids": [18]
    }
  ]
}
```

Map list responses to `MoviePage` and the summary DTO `Movie`. `MovieDetail` extends `Movie` with runtime in minutes and a list of `MovieGenre` objects with IDs and names. Handle missing poster paths, empty release dates and nullable fields. Use stable TMDB IDs as local keys.

### Images and API access

The app currently constructs poster URLs using `https://image.tmdb.org/t/p/w500` plus `poster_path`. The catalog configuration endpoint will supply supported poster sizes when implemented. For 401/403, check the credential. For 404, show unavailable details. The current screens offer manual retry. When adding automated retries, respect `Retry-After` for 429 and use backoff for timeouts and 5xx responses while retaining cached data. Do not log or commit tokens. Credentials embedded in a mobile build are extractable.

API reference: [developer.themoviedb.org/reference/intro/getting-started](https://developer.themoviedb.org/reference/intro/getting-started)

## Local database and offline behavior

Use Drift with SQLite as the source of truth for the personal library and cached catalog. Keep movie metadata separate from user-created library records so refreshing TMDB data cannot overwrite personal fields.

| Table | Fields and constraints |
| --- | --- |
| `movies` | `id INTEGER PK` (TMDB ID); `title TEXT`; `overview TEXT`; `poster_path TEXT?`; `release_date TEXT?`; `runtime INTEGER?`; `vote_average REAL?`; `genre_json TEXT`; `fetched_at TEXT`. |
| `library_entries` | `movie_id INTEGER PK/FK movies.id`; `status TEXT`; `favorite BOOL`; `personal_rating INTEGER?`; `note TEXT?`; `updated_at TEXT`. Enforce valid status and rating. |
| `feed_items` | `category TEXT` + `page INTEGER` + `position INTEGER` composite PK; `movie_id FK movies.id`; `fetched_at TEXT`. Replace refreshed pages atomically. |

### Local library operations

| Repository operation | Behavior |
| --- | --- |
| `watchLibrary(status, favorite)` | Reactive join of `library_entries` and `movies`; filter by status and favorite; sort locally. Implemented with the `status` filter, ordered by `updated_at` (newest first, then title); the `favorite` filter is not yet added. |
| `saveEntry(movie, status, favorite, personalRating, note)` | Upsert the movie and its personal entry in one transaction. Status is `watched`, `plan_to_watch` or `dropped`, favorite is independent of status, rating is optional and ranges from 1 to 10, and notes accept up to 500 characters. |
| `removeEntry(movieId)` | Delete the personal entry only; keep cached movie metadata. |
| `watchStats()` | Compute counts by status, favorites and average personal rating from local entries. |
| `exportBackup()` / `restoreBackup()` | Read saved entries and related movie records into JSON; validate and restore with a Drift transaction. Refresh reactive state after commit. |

### Offline-first catalog

Read cached feed pages from Drift immediately. Fetch TMDB catalog on refresh, then transactionally upsert movie summaries and replace relevant feed ordering. Do not overwrite richer cached detail fields with absent summary fields. Index library status and feed `movie_id`. After an initial successful fetch, cached pages and saved titles remain accessible in airplane mode; uncached titles need internet. Local edits and backup/restore require no network.

Implemented for the Popular feed by `CachedMovieRepository` (`lib/data/repository/cached_movie_repository.dart`), which wraps `TmdbMovieRepository`. Each Popular page is fetched from TMDB, written into `movies` and `feed_items` (category `popular`) in one transaction, and read back from Drift, so Home shows what is stored on the device. Loading page 1 starts a new feed and drops later pages saved from an older ranking. When TMDB cannot be reached, the saved page is returned with `MoviePage.cachedAt` set; Home then shows an "Offline. Showing movies saved …" notice above the list, and pull-to-refresh tries TMDB again. Offline, only saved pages can be scrolled to. Filtered Discover queries, genres and details are not cached.

### Preferences and migration

Use `shared_preferences` for `theme_mode`, `background_refresh_enabled` and `notifications_enabled`; track last catalog refresh times separately. Test Drift schema migrations to preserve existing entries. Export portable preferences in JSON; apply them after a successful restore. Device permissions and temporary cache state remain device-specific. There is no automatic cross-device synchronization; exported backups are the recovery mechanism.

Implemented: `background_refresh_enabled` (see Background refresh and notifications) and `theme_mode` (`system`, `light` or `dark`; default `system`). Settings shows the three choices; the theme changes at once and survives restarts. `main()` loads `SharedPreferences` before the first frame and provides it through `sharedPreferencesProvider`, so a saved dark theme never flashes light on launch. `SettingsRepository` (`lib/data/repository/settings_repository.dart`, implemented by `SharedPrefsSettingsRepository`) is the only code that touches the stored value, and `ThemePreferenceNotifier` (`lib/ui/settings/theme_notifier.dart`) holds the current choice. If saving fails, the chosen theme still applies until the app closes, and Settings shows an error.

## Data export and import

Users can move their entire personal library to another device without an account. Backups contain all saved movies, their library status, favorites, ratings, notes, timestamps, movie snapshots for offline use and portable application settings. Catalog feed caches, image files and credentials are excluded.

### Export flow

Settings → Export data → read a consistent SQLite snapshot and preferences → serialize a UTF-8 JSON file (`viewtracker_backup_YYYY-MM-DD.json`) → save through the system document picker or share via the native share sheet (Telegram, WhatsApp, Files or other apps). Display success or a file-write error. Users choose where to keep the backup; ViewTracker does not upload it automatically.

### Backup JSON format

```json
{
  "format": "viewtracker_backup",
  "schema_version": 1,
  "exported_at": "2026-12-01T09:00:00Z",
  "settings": {
    "theme_mode": "dark",
    "background_refresh_enabled": true,
    "notifications_enabled": false
  },
  "movies": [
    {
      "id": 42,
      "title": "Example Movie",
      "overview": "Example synopsis",
      "poster_path": null,
      "release_date": "2025-01-15",
      "runtime": 110,
      "vote_average": 7.5,
      "genres": [18]
    }
  ],
  "library_entries": [
    {
      "movie_id": 42,
      "status": "watched",
      "favorite": true,
      "personal_rating": 8,
      "note": null,
      "updated_at": "2026-11-30T18:00:00Z"
    }
  ]
}
```

### Import flow

Settings → Import data → select a downloaded JSON file via the system picker → validate and preview movie counts → confirm restore → write to SQLite → apply portable preferences → display success and refresh Library. On a new device, this recreates the saved library offline. On an existing device, merge by TMDB ID, updating matching entries only after confirmation; preserve unrelated entries.

### Validation and transactional restore

Accept only a readable JSON object within a reasonable size limit (e.g. 20 MB). Require the exact format identifier, supported integer `schema_version`, required arrays and settings object. Validate field types, positive unique TMDB IDs, foreign-key references, nonempty titles, allowed status values, boolean favorites, rating range, note length, valid timestamps and supported preference values. Reject unrelated, malformed, unsupported or inconsistent files before any writes.

Restore movie snapshots first, then upsert library entries in a single Drift transaction using parameterized queries. Roll back on any database failure. Apply preferences only after commit; report and retry if saving preferences fails. Cancellation or validation failure leaves existing data unchanged. JSON backups are unencrypted; warn users before sharing personal notes and history.

## Background work, setup and testing

### Background refresh and notifications

Register a top-level Workmanager `callbackDispatcher`. Initialize the local database, Dio client and repositories in the background isolate. Schedule a unique periodic catalog refresh, for example every six hours with network connectivity, and write refreshed data into Drift. Android schedules execution opportunistically. Cancel the task in Settings and refresh on foreground resume when stale. Request Android 13+ `POST_NOTIFICATIONS` permission after opt-in; optionally notify when new releases are cached. Database updates continue if notifications are denied.

Implemented as a daily refresh with a Plan to Watch reminder:

| Part | File | Behavior |
| --- | --- | --- |
| Entry point | `lib/background/background_sync.dart` | Top-level `callbackDispatcher` (`@pragma('vm:entry-point')`). Builds its own `ProviderContainer`, so the task uses the same repositories, Drift database and Dio client as the app. Returns `false` on failure so WorkManager retries with exponential backoff. |
| Task logic | `lib/background/daily_sync.dart` | `runDailySync` refreshes Popular page 1 through `CachedMovieRepository` (saved in Drift), reads Plan to Watch from `LibraryRepository` and shows "You have N movies to watch" when the list is not empty. The result is a sealed `DailySyncResult` (`DailySyncDone` or `DailySyncFailed`). A page from the offline cache counts as a failure. |
| Scheduling | `lib/background/background_scheduler.dart` | `WorkmanagerScheduler`: a unique periodic task every 24 hours with the constraints *network connected* and *battery not low*; "Run now" registers a one-off task. |
| Notifications | `lib/data/notifications/notification_service.dart` | `LocalNotificationService` wraps `flutter_local_notifications` (channel `plan_to_watch`) and requests the permission. |
| Settings | `lib/ui/settings/background_sync_notifier.dart`, `settings_screen.dart` | The "Daily refresh and reminders" switch (saved as `background_refresh_enabled`, off by default) asks for the notification permission, then schedules the task; turning it off cancels it. "Run now" is enabled while the switch is on. |

The database opens with `DriftNativeOptions(shareAcrossIsolates: true)`, so the app and the background task share one connection. Android setup: `POST_NOTIFICATIONS` in `AndroidManifest.xml`; core library desugaring and `compileSdk` 37 in `android/app/build.gradle.kts`, both required by `flutter_local_notifications`.

To demo it: save a movie as Plan to Watch, turn on Settings → Daily refresh and reminders, allow notifications, then tap Run now. The reminder appears within seconds, and Home shows the refreshed Popular list.

### Source structure

The current implementation is under `lib/data/{api,local,models,repository}/`, `lib/di/` and `lib/ui/`. `lib/data/local/app_database.dart` defines the Drift `movies`, `library_entries` and `feed_items` tables (schema version 2; the v1 → v2 migration creates `feed_items`). `lib/data/repository/drift_library_repository.dart` implements saving, removing and watching a movie's library status, and `lib/data/repository/cached_movie_repository.dart` caches the Popular feed. `lib/ui/app_router.dart` registers the routes. `lib/ui/home/` and `lib/ui/movie_details/` contain their feature state and screens; the details screen lets the user set Watched, Plan to Watch or Dropped. `lib/ui/widgets/` holds the shared movie poster.

The target structure covers the remaining features.

```text
lib/
  core/{network,theme,router,background}/
  data/{api,models,local,repositories,backup}/
  features/{home,search,details,library,settings,backup}/
  providers/
test/
integration_test/
```

### Setup and verification commands

From the repository root, enter `app/`, install the Flutter dependencies, and create `env.json` from the example. Set `TMDB_TOKEN` in `env.json` to your TMDB API Read Access Token before running the app.

```bash
cd app/
flutter pub get
cp env.example.json env.json  # First-time setup only
```

Run the app and verification commands from `app/` after setting the token.

```bash
flutter run --dart-define-from-file=env.json
flutter analyze
flutter test
```

Run `dart run build_runner build` from `app/` after changing the Retrofit or JSON model definitions or the Drift tables. When a Drift table changes, also raise `schemaVersion`, add an `onUpgrade` migration step, and save the new schema for the migration tests:

```bash
dart run drift_dev schema dump lib/data/local/app_database.dart drift_schemas/
dart run drift_dev schema generate drift_schemas/ test/generated_migrations/
```

`test/database_migration_test.dart` upgrades every saved schema to the current one, checks that the result matches, and checks that saved library entries survive. To run the app walk-through on a phone or emulator, run `flutter test integration_test` from `app/`.

### Release build

The release APK is signed with an upload key that never enters Git. `android/key.properties` (ignored by `android/.gitignore`) holds the passwords, the alias `upload` and the path of a keystore kept outside the repository. To set it up on a new machine, create a keystore and a `key.properties` with these four entries:

```bash
keytool -genkeypair -keystore ~/keystores/view_tracker-upload.jks -storetype PKCS12 \
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload -dname "CN=ViewTracker"
```

```properties
storePassword=<keystore password>
keyPassword=<same password>
keyAlias=upload
storeFile=<absolute path to the .jks file, with forward slashes>
```

Then build from `app/`; the APK is `build/app/outputs/flutter-apk/app-release.apk`. The TMDB token is compiled into the APK, so build it only with your own token and do not publish it.

```bash
flutter build apk --release --dart-define-from-file=env.json
```

`android/app/build.gradle.kts` reads `key.properties` when it exists; without it the release build falls back to the debug key with a warning, so a fresh clone still builds. Losing the keystore or its password means a new key, and phones with the old APK must uninstall it before installing one signed with the new key.

The app is named ViewTracker (`android:label`). The launcher icon is an eye whose pupil is a play button, on the theme seed colour `#6750A4`. Android 8+ uses the adaptive icon `mipmap-anydpi-v26/ic_launcher.xml` (foreground `drawable/ic_launcher_foreground.xml`, also used as the monochrome layer for Android 13 themed icons); Android 7 uses the PNGs in `mipmap-*dpi`. Notifications use the one-colour `drawable/ic_stat_notification.xml`, because Android draws only the shape of a status-bar icon. Dart refers to it only by name, so `res/raw/keep.xml` stops release resource shrinking from removing it.

Keep real credentials out of Git, backups, examples and logs. Android requires `INTERNET` permission and notification permission for optional notifications. Use the system document picker rather than broad storage permissions. Include the TMDB logo and required attribution statement in Settings and follow TMDB attribution terms.

### Testing and code quality

**Unit tests (minimum five):** DTO parsing with missing fields, catalog caching and fallback, library validation/upsert, reactive status filtering, and search debounce/stale-response handling. Add backup round-trip, wrong format/version, malformed JSON, duplicate IDs, invalid references and rollback tests.

**Widget tests (minimum three):** Home loading/error/empty/data states, edit form validation and save, Library filtering or navigation; also test import preview, cancellation and validation errors. Use fakes, mocktail and `ProviderScope` overrides instead of the real API.

**Integration tests:** Home → Details → Edit → Library; export a library, import into an empty database and verify movies, preferences and statistics. Verify cached Home, library edits and restore in airplane mode, theme persistence, rotation and a background database update. All tests must pass and `flutter analyze` must report zero issues. Maintain at least 15 meaningful Git commits over two weeks. README includes app overview, stack rationale, light/dark screenshots, setup, API and requirement-to-file references.

The current app walk-through is `test/app_flow_test.dart`. It goes Home → Details (save as Plan to Watch) → Library → Search → Details → Settings (dark theme), then restarts the app in airplane mode and checks that the dark theme, the cached Popular list (with the offline notice) and the library are still there. Only the Retrofit `TmdbApi` is replaced; the repositories, an in-memory drift database and SharedPreferences are real. It runs with the other tests in `flutter test`, and `integration_test/app_flow_test.dart` runs the same test on a device. The database uses `closeStreamsSynchronously: true`: drift otherwise closes a stream one event-loop turn later, which the test clock never runs, and closing the database would wait forever.
