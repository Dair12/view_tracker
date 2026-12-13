import '../data/models/library_status.dart';
import '../data/notifications/notification_service.dart';
import '../data/repository/library_repository.dart';
import '../data/repository/movie_repository.dart';

/// The outcome of one background refresh.
sealed class DailySyncResult {
  const DailySyncResult();
}

/// TMDB was reached and the Popular feed was saved.
final class DailySyncDone extends DailySyncResult {
  const DailySyncDone({required this.savedMovies, required this.planToWatch});

  final int savedMovies;

  /// Movies in Plan to Watch; a reminder was shown when this is above 0.
  final int planToWatch;
}

/// Nothing new was saved; the task should be retried later.
final class DailySyncFailed extends DailySyncResult {
  const DailySyncFailed(this.message);

  final String message;
}

/// Refreshes the first Popular page in the database and reminds the user
/// about Plan to Watch movies.
///
/// Uses the same repositories as the app. Kept free of WorkManager so it
/// can be tested with fakes.
Future<DailySyncResult> runDailySync({
  required MovieRepository movies,
  required LibraryRepository library,
  required NotificationService notifications,
}) async {
  final int savedMovies;
  try {
    final page = await movies.getPopularMovies();
    // A cached page means TMDB could not be reached.
    if (page.cachedAt != null) {
      return const DailySyncFailed('TMDB could not be reached.');
    }
    savedMovies = page.results.length;
  } on MovieRepositoryException catch (e) {
    return DailySyncFailed(e.message);
  }

  final planned = await library
      .watchLibrary(status: LibraryStatus.planToWatch)
      .first;
  if (planned.isNotEmpty) {
    try {
      await notifications.showPlanToWatchReminder([
        for (final item in planned) item.movie.title,
      ]);
    } on Exception {
      // The database is already updated; a missing reminder is no reason
      // to run the whole task again.
    }
  }
  return DailySyncDone(savedMovies: savedMovies, planToWatch: planned.length);
}
