import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// Shows local notifications. Used by the app and by the background task.
abstract interface class NotificationService {
  /// Asks for permission to post notifications (a system dialog on
  /// Android 13+). Returns whether notifications are allowed.
  Future<bool> requestPermission();

  /// Shows the daily reminder for the movies in Plan to Watch.
  /// [titles] is not empty.
  Future<void> showPlanToWatchReminder(List<String> titles);
}

/// [NotificationService] backed by `flutter_local_notifications`.
class LocalNotificationService implements NotificationService {
  LocalNotificationService([FlutterLocalNotificationsPlugin? plugin])
    : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const _reminderId = 1;
  static const _channelId = 'plan_to_watch';
  static const _channelName = 'Plan to Watch reminders';

  final FlutterLocalNotificationsPlugin _plugin;
  Future<void>? _initialized;

  Future<void> _ensureInitialized() => _initialized ??= _plugin
      .initialize(
        settings: const InitializationSettings(
          // res/drawable/ic_stat_notification.xml, a one-colour icon for
          // the status bar. res/raw/keep.xml stops release builds from
          // removing it, since only this name refers to it.
          android: AndroidInitializationSettings('ic_stat_notification'),
        ),
      )
      .then((_) {});

  @override
  Future<bool> requestPermission() async {
    try {
      await _ensureInitialized();
      final android = _plugin
          .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin
          >();
      return await android?.requestNotificationsPermission() ?? false;
    } on Exception {
      return false;
    }
  }

  @override
  Future<void> showPlanToWatchReminder(List<String> titles) async {
    await _ensureInitialized();
    final count = titles.length;
    final title = count == 1
        ? 'You have 1 movie to watch'
        : 'You have $count movies to watch';
    final shown = titles.take(3).join(', ');
    final body = count > 3 ? '$shown and ${count - 3} more' : shown;

    await _plugin.show(
      id: _reminderId,
      title: title,
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          _channelName,
          channelDescription:
              'A daily reminder about the movies you plan to watch',
          styleInformation: BigTextStyleInformation(body),
        ),
      ),
    );
  }
}
