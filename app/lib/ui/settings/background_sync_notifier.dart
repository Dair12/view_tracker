import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../background/background_scheduler.dart';
import '../../data/repository/settings_repository.dart';
import '../../di/language_providers.dart';
import '../../di/providers.dart';

/// Whether the daily background refresh is turned on.
final backgroundSyncProvider = NotifierProvider<BackgroundSyncNotifier, bool>(
  BackgroundSyncNotifier.new,
);

class BackgroundSyncNotifier extends Notifier<bool> {
  @override
  bool build() => ref.watch(settingsRepositoryProvider).backgroundSyncEnabled;

  /// Turns the daily refresh on or off and saves the choice.
  ///
  /// Turning it on first asks for notification permission; when it is
  /// denied the refresh still runs, only without reminders. Returns a
  /// message to show the user, or `null` when there is nothing to report.
  Future<String?> setEnabled(bool enabled) async {
    if (enabled == state) return null;
    final scheduler = ref.read(backgroundSchedulerProvider);
    final settings = ref.read(settingsRepositoryProvider);

    try {
      var notificationsAllowed = true;
      if (enabled) {
        notificationsAllowed = await ref
            .read(notificationServiceProvider)
            .requestPermission();
        await scheduler.scheduleDailySync();
      } else {
        await scheduler.cancelDailySync();
      }
      state = enabled;
      await settings.setBackgroundSyncEnabled(enabled);
      return notificationsAllowed
          ? null
          : ref.read(appLocalizationsProvider).notificationsOff;
    } on BackgroundSchedulerException catch (e) {
      return e.message;
    } on SettingsRepositoryException catch (e) {
      return e.message;
    }
  }

  /// Starts the refresh once, right away. Returns a message for the user.
  Future<String> runNow() async {
    try {
      await ref.read(backgroundSchedulerProvider).runSyncNow();
      return ref.read(appLocalizationsProvider).refreshStarted;
    } on BackgroundSchedulerException catch (e) {
      return e.message;
    }
  }
}
