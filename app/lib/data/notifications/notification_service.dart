import 'package:flutter_local_notifications/flutter_local_notifications.dart';

import '../../l10n/l10n.dart';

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
  LocalNotificationService(
    this._l10n, {
    FlutterLocalNotificationsPlugin? plugin,
  }) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static const _reminderId = 1;
  static const _channelId = 'plan_to_watch';

  final L10nReader _l10n;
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
    final l10n = _l10n();
    final shown = titles.take(3).join(', ');
    final body = count > 3 ? l10n.reminderMore(shown, count - 3) : shown;

    await _plugin.show(
      id: _reminderId,
      title: l10n.reminderTitle(count),
      body: body,
      notificationDetails: NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          l10n.reminderChannel,
          channelDescription: l10n.reminderChannelHint,
          styleInformation: BigTextStyleInformation(body),
        ),
      ),
    );
  }
}
