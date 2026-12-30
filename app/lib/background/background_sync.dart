import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:workmanager/workmanager.dart';

import '../data/local/app_database.dart';
import '../di/providers.dart';
import 'background_scheduler.dart';
import 'daily_sync.dart';

/// Entry point WorkManager calls to run background tasks, also when the app
/// is closed. It must be a top-level function.
@pragma('vm:entry-point')
void callbackDispatcher() {
  Workmanager().executeTask((task, inputData) async {
    if (task != dailySyncTask) return true;

    // A "Run now" task can run inside the open app, which already has the
    // database open. Both connections share one drift isolate, so this
    // second AppDatabase is safe.
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

    // The task has no app ProviderScope, so it builds its own from the same
    // providers: same repositories, database and API client as the app.
    // The saved language decides the language of movies and the reminder.
    // Reload it: this isolate may hold values from an earlier run.
    final preferences = await SharedPreferences.getInstance();
    await preferences.reload();
    final database = AppDatabase();
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(database),
        sharedPreferencesProvider.overrideWithValue(preferences),
      ],
    );
    try {
      final result = await runDailySync(
        movies: container.read(movieRepositoryProvider),
        library: container.read(libraryRepositoryProvider),
        notifications: container.read(notificationServiceProvider),
      );
      // Returning false asks WorkManager to retry with backoff.
      return switch (result) {
        DailySyncDone() => true,
        DailySyncFailed() => false,
      };
    } finally {
      container.dispose();
      await database.close();
    }
  });
}
