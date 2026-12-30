# ViewTracker

ViewTracker is an Android Flutter app for discovering movies and keeping a personal watch library. It browses and filters TMDB, searches by title, and saves status, favorites, ratings, and notes on the device. Previously loaded Popular pages and saved library entries are available offline. Movie requests go directly to TMDB over HTTPS. Personal library data stays in SQLite.

## Stack

- Flutter and Dart provide the UI and type-safe models. Material 3 uses a custom neutral-and-orange color scheme with the bundled Reddit Sans font (SIL Open Font License) and supports system, light, and dark themes. Cyrillic letters come from a bundled subset of Onest (also OFL).
- Riverpod owns feature state and injects repositories. go_router preserves the navigation stacks of the Home, Library, and Settings tabs. Search opens from Home.
- Dio, Retrofit, and json_serializable provide typed TMDB requests and DTOs.
- Drift and SQLite store movies, the Popular feed, and library entries. SharedPreferences stores theme, language and background-refresh preferences. Cached Network Image handles poster caching.
- Android WorkManager refreshes Popular and can post a Plan to Watch reminder through flutter_local_notifications.

## Setup

Install the Flutter and Dart versions accepted by [pubspec.yaml](pubspec.yaml), an Android SDK with compile SDK 37, a JDK suitable for the Android Gradle build, and a connected Android device.

From the repository root:

```sh
cd app/
flutter pub get
cp env.example.json env.json
```

Copy the example only on first setup. Set `TMDB_TOKEN` in the ignored `env.json` to your own TMDB **API Read Access Token**. Run from `app/`:

```sh
flutter run --dart-define-from-file=env.json
```

The app sends the token as a Bearer header to TMDB API v3. Settings includes TMDB attribution. A local build embeds the token, so use the intended token for the distribution. [TMDB API and attribution](https://developer.themoviedb.org/docs/faq)

### Run in Chrome

```sh
flutter run --dart-define-from-file=env.json -d chrome --web-port=8751
```

The browser stores its own SQLite database and theme settings. To reuse the same browser profile and origin across development sessions, run `flutter run --dart-define-from-file=env.json -d web-server --web-port=8751` and open `http://localhost:8751` in your usual Chrome profile. Daily background refresh and reminders are available on Android.

## Screenshots

Light and dark mode screenshots are pending capture from a running Android build. Chrome is also supported for local development.

## Verification

Run from `app/`:

```sh
flutter analyze
flutter test
flutter test integration_test
```

The full host test run includes a five-screen walk-through using fake TMDB responses, real repositories, SQLite, and a simulated offline restart. The last command runs that walk-through on a connected Android target. Chrome can also run the UI-only suites:

```sh
flutter test --platform chrome test/home_offline_test.dart test/movie_details_test.dart test/adaptive_layout_test.dart
```

Regenerate Retrofit, DTO, or Drift code with `dart run build_runner build` when their declarations change.

## Translations

The app is available in English and Russian. It follows the device language, and Settings can override it. Texts live in `lib/l10n/app_en.arb` and `lib/l10n/app_ru.arb`; after editing them run `flutter gen-l10n` and commit the generated files. Movie titles, synopses and genres are requested from TMDB in the app language. A synopsis that TMDB has no Russian text for is shown in English.

## Signed release

Use the existing release/upload keystore. Keep it outside Git and configure the ignored `android/key.properties` file with `storeFile` (absolute path), `keyAlias`, `storePassword`, and `keyPassword`. A release build requires that signing configuration.

```sh
flutter build apk --release --dart-define-from-file=env.json
apksigner verify --verbose --print-certs build/app/outputs/flutter-apk/app-release.apk
```

Compare the reported certificate fingerprint with the expected upload certificate before submission. The APK is named **ViewTracker** on the device and uses the custom launcher icon.

## Mandatory requirements

| Requirement | Source and evidence |
| --- | --- |
| At least four screens, including feed, detail and write form | [Router](lib/ui/app_router.dart), [Home](lib/ui/home/home_screen.dart), [Details](lib/ui/movie_details/movie_details_screen.dart), [Entry editor](lib/ui/library/edit_library_entry_screen.dart), plus Search, Library and Settings |
| Lazy API/DB lists | [Home](lib/ui/home/home_screen.dart), [Search](lib/ui/search/search_screen.dart), [Library](lib/ui/library/library_screen.dart) |
| Material 3 and persisted light/dark theme | [App theme](lib/ui/theme/app_theme.dart), [theme notifier](lib/ui/settings/theme_notifier.dart), [preferences](lib/data/repository/shared_prefs_settings_repository.dart) |
| Hero and meaningful animation | [Poster Hero](lib/ui/widgets/movie_poster.dart), [entry action transition](lib/ui/movie_details/movie_details_screen.dart) |
| Accessibility | [Theme and touch targets](lib/ui/theme/app_theme.dart), [details controls](lib/ui/movie_details/movie_details_screen.dart), [scaled editor test](test/movie_details_test.dart) |
| Lifecycle, rotation and drafts | [Home resume](lib/ui/home/home_screen.dart), [adaptive pane](lib/ui/list_detail/movie_list_detail.dart), [entry editor](lib/ui/library/edit_library_entry_screen.dart), [rotation tests](test/adaptive_layout_test.dart) |
| Riverpod state and isolated business logic | [Home notifier](lib/ui/home/home_notifier.dart), [Search notifier](lib/ui/search/search_notifier.dart), [library provider](lib/ui/library/library_provider.dart), [library repository](lib/data/repository/drift_library_repository.dart) |
| Bottom navigation and Back | [Router](lib/ui/app_router.dart), [adaptive pane](lib/ui/list_detail/movie_list_detail.dart), [walk-through](test/app_flow_test.dart) |
| Asynchronous states and retry | [Home](lib/ui/home/home_screen.dart), [Details](lib/ui/movie_details/movie_details_screen.dart), [Search](lib/ui/search/search_screen.dart), [Library](lib/ui/library/library_screen.dart), [Entry editor](lib/ui/library/edit_library_entry_screen.dart) |
| Typed networking and errors | [Retrofit API](lib/data/api/tmdb_api.dart), [movie DTO](lib/data/models/movie.dart), [TMDB repository](lib/data/repository/tmdb_movie_repository.dart) |
| Dependency injection | [Riverpod providers](lib/di/providers.dart), [movie repository contract](lib/data/repository/movie_repository.dart), [library repository contract](lib/data/repository/library_repository.dart) |
| Relational, reactive and offline persistence | [Drift schema](lib/data/local/app_database.dart), [library queries](lib/data/repository/drift_library_repository.dart), [cache](lib/data/repository/cached_movie_repository.dart), [preferences](lib/data/repository/shared_prefs_settings_repository.dart) |
| Cached posters and placeholders | [Poster widget](lib/ui/widgets/movie_poster.dart), [movie model](lib/data/models/movie.dart) |
| WorkManager, notifications and permission | [Dispatcher](lib/background/background_sync.dart), [worker](lib/background/daily_sync.dart), [notification service](lib/data/notifications/notification_service.dart), [manifest](android/app/src/main/AndroidManifest.xml). Native closed-app execution needs an Android device check. |
| Dart course concepts | [Sealed sync outcome](lib/background/daily_sync.dart), [nullable DTOs](lib/data/models/movie_detail.dart), [generic providers](lib/di/providers.dart), [theme extension](lib/ui/settings/theme_preference_ui.dart), [async and timers](lib/ui/search/search_notifier.dart) |

## Extra credit

- Periodic WorkManager refresh with connected-network and battery constraints. Settings cancels both periodic and queued manual work.
- 350 ms debounced API search with retained results and stale-response rejection.
- Tested Drift v1 → v2 migration that preserves existing library data.
- Adaptive list and detail view from 600 dp, with scroll and per-tab selection retained.
- Five-screen navigation test with an offline restart.
- Custom Android app name and launcher icon. Submission credit for a signed APK requires an artifact verified with the configured upload key.

See the [technical documentation](docs/TECHNICAL_DOCUMENTATION.md) for implementation boundaries and planned features.
