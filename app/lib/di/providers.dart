import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../background/background_scheduler.dart';
import '../data/api/auth_interceptor.dart';
import '../data/api/tmdb_api.dart';
import '../data/api/tmdb_config.dart';
import '../data/local/app_database.dart';
import '../data/notifications/notification_service.dart';
import '../data/repository/cached_movie_repository.dart';
import '../data/repository/drift_library_repository.dart';
import '../data/repository/library_repository.dart';
import '../data/repository/movie_repository.dart';
import '../data/repository/settings_repository.dart';
import '../data/repository/shared_prefs_settings_repository.dart';
import '../data/repository/tmdb_movie_repository.dart';
import 'language_providers.dart';

/// Configured HTTP client for TMDB.
final dioProvider = Provider<Dio>((ref) {
  final dio = Dio(
    BaseOptions(
      baseUrl: TmdbConfig.baseUrl,
      connectTimeout: const Duration(seconds: 10),
      receiveTimeout: const Duration(seconds: 15),
    ),
  )..interceptors.add(AuthInterceptor(TmdbConfig.token));
  ref.onDispose(dio.close);
  return dio;
});

final tmdbApiProvider = Provider<TmdbApi>((ref) {
  return TmdbApi(ref.watch(dioProvider));
});

/// The only entry point the UI layer uses to get movie data. TMDB results
/// for the Popular feed are saved in the database for offline use. It is
/// rebuilt when the language changes, so movies load again translated.
final movieRepositoryProvider = Provider<MovieRepository>((ref) {
  return CachedMovieRepository(
    TmdbMovieRepository(
      ref.watch(tmdbApiProvider),
      l10n: ref.watch(appLocalizationsProvider),
    ),
    ref.watch(appDatabaseProvider),
  );
});

/// The on-device SQLite database. Opened once and closed with the app scope.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

/// Key-value storage, loaded in `main()` before the app starts so settings
/// can be read synchronously; there it is provided with `overrideWithValue`.
final sharedPreferencesProvider = Provider<SharedPreferences>(
  (ref) => throw UnimplementedError(
    'Override sharedPreferencesProvider with a loaded SharedPreferences.',
  ),
);

/// The only entry point the UI layer uses for app settings.
final settingsRepositoryProvider = Provider<SettingsRepository>((ref) {
  return SharedPrefsSettingsRepository(
    ref.watch(sharedPreferencesProvider),
    // Translations depend on the saved language, so `ref.read` would report
    // a circular dependency. This runs only later, when saving fails.
    l10n: () => ref.container.read(appLocalizationsProvider),
  );
});

/// Local notifications, used by Settings and by the background task.
final notificationServiceProvider = Provider<NotificationService>((ref) {
  return LocalNotificationService(() => ref.read(appLocalizationsProvider));
});

/// Whether this build exposes the Android background controls.
final backgroundSyncAvailableProvider = Provider<bool>((ref) => !kIsWeb);

/// Schedules and cancels the daily background refresh.
final backgroundSchedulerProvider = Provider<BackgroundScheduler>((ref) {
  return WorkmanagerScheduler(null, () => ref.read(appLocalizationsProvider));
});

/// The only entry point the UI layer uses for the personal movie library.
final libraryRepositoryProvider = Provider<LibraryRepository>((ref) {
  return DriftLibraryRepository(
    ref.watch(appDatabaseProvider),
    l10n: () => ref.read(appLocalizationsProvider),
  );
});
