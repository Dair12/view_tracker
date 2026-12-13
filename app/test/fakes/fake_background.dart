import 'package:view_tracker/background/background_scheduler.dart';
import 'package:view_tracker/data/notifications/notification_service.dart';

/// Records what the app asked WorkManager to do.
class FakeBackgroundScheduler implements BackgroundScheduler {
  final calls = <String>[];

  /// When `true`, every call fails like an unavailable WorkManager.
  bool fail = false;

  @override
  Future<void> scheduleDailySync() => _record('schedule');

  @override
  Future<void> cancelDailySync() => _record('cancel');

  @override
  Future<void> runSyncNow() => _record('runNow');

  Future<void> _record(String call) async {
    if (fail) {
      throw const BackgroundSchedulerException('Could not schedule.');
    }
    calls.add(call);
  }
}

/// Records shown notifications instead of posting them.
class FakeNotificationService implements NotificationService {
  FakeNotificationService({this.allowed = true});

  /// The answer to the permission dialog.
  bool allowed;
  int permissionRequests = 0;
  final reminders = <List<String>>[];

  /// When `true`, showing a notification throws.
  bool failShowing = false;

  @override
  Future<bool> requestPermission() async {
    permissionRequests++;
    return allowed;
  }

  @override
  Future<void> showPlanToWatchReminder(List<String> titles) async {
    if (failShowing) throw Exception('Notifications are unavailable.');
    reminders.add(titles);
  }
}
