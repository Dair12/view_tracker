import 'package:workmanager/workmanager.dart';

import '../l10n/l10n.dart';

/// The WorkManager task name of the daily refresh; `callbackDispatcher`
/// runs it.
const dailySyncTask = 'viewtracker.dailySync';

/// Schedules the daily background refresh.
abstract interface class BackgroundScheduler {
  /// Runs the refresh about once a day, only when the phone is online and
  /// the battery is not low. Survives app restarts and reboots.
  Future<void> scheduleDailySync();

  /// Cancels the daily refresh and any queued manual refresh.
  Future<void> cancelDailySync();

  /// Runs the refresh once, as soon as the phone is online.
  Future<void> runSyncNow();
}

/// Error thrown by a [BackgroundScheduler], with a message that is safe to
/// show to the user.
class BackgroundSchedulerException implements Exception {
  const BackgroundSchedulerException(this.message);

  final String message;

  @override
  String toString() => message;
}

/// [BackgroundScheduler] backed by Android WorkManager.
class WorkmanagerScheduler implements BackgroundScheduler {
  WorkmanagerScheduler([Workmanager? workmanager, this._l10n = englishL10n])
    : _workmanager = workmanager ?? Workmanager();

  static const dailyUniqueName = 'daily-sync';
  static const runNowUniqueName = 'daily-sync-now';

  final Workmanager _workmanager;
  final L10nReader _l10n;

  @override
  Future<void> scheduleDailySync() => _guard(
    () => _workmanager.registerPeriodicTask(
      dailyUniqueName,
      dailySyncTask,
      frequency: const Duration(hours: 24),
      constraints: Constraints(
        networkType: NetworkType.connected,
        requiresBatteryNotLow: true,
      ),
      // Keep the existing schedule instead of restarting the 24-hour wait.
      existingWorkPolicy: ExistingPeriodicWorkPolicy.keep,
      backoffPolicy: BackoffPolicy.exponential,
      backoffPolicyDelay: const Duration(minutes: 15),
    ),
  );

  @override
  Future<void> cancelDailySync() => _guard(() async {
    await Future.wait([
      _workmanager.cancelByUniqueName(dailyUniqueName),
      _workmanager.cancelByUniqueName(runNowUniqueName),
    ]);
  });

  @override
  Future<void> runSyncNow() => _guard(
    () => _workmanager.registerOneOffTask(
      runNowUniqueName,
      dailySyncTask,
      constraints: Constraints(networkType: NetworkType.connected),
      existingWorkPolicy: ExistingWorkPolicy.replace,
    ),
  );

  Future<void> _guard(Future<void> Function() action) async {
    try {
      await action();
    } on Exception {
      throw BackgroundSchedulerException(_l10n().errorSchedule);
    }
  }
}
