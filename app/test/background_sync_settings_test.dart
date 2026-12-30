import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:view_tracker/data/models/movie.dart';
import 'package:view_tracker/data/models/movie_detail.dart';
import 'package:view_tracker/data/models/movie_discovery.dart';
import 'package:view_tracker/data/models/movie_genre.dart';
import 'package:view_tracker/data/models/movie_page.dart';
import 'package:view_tracker/data/repository/movie_repository.dart';
import 'package:view_tracker/data/repository/shared_prefs_settings_repository.dart';
import 'package:view_tracker/di/providers.dart';
import 'package:view_tracker/main.dart';
import 'package:view_tracker/ui/settings/background_sync_notifier.dart';

import 'fakes/fake_background.dart';
import 'fakes/fake_settings_repository.dart';
import 'helpers/phone_screen.dart';

void main() {
  late FakeSettingsRepository settings;
  late FakeBackgroundScheduler scheduler;
  late FakeNotificationService notifications;

  setUp(() {
    settings = FakeSettingsRepository();
    scheduler = FakeBackgroundScheduler();
    notifications = FakeNotificationService();
  });

  ProviderContainer container() => ProviderContainer.test(
    overrides: [
      settingsRepositoryProvider.overrideWithValue(settings),
      backgroundSchedulerProvider.overrideWithValue(scheduler),
      notificationServiceProvider.overrideWithValue(notifications),
    ],
  );

  test('The background refresh setting is saved and off by default', () async {
    SharedPreferences.setMockInitialValues({});
    final repository = SharedPrefsSettingsRepository(
      await SharedPreferences.getInstance(),
    );
    expect(repository.backgroundSyncEnabled, isFalse);

    await repository.setBackgroundSyncEnabled(true);

    final preferences = await SharedPreferences.getInstance();
    expect(preferences.getBool('background_refresh_enabled'), isTrue);
  });

  group('BackgroundSyncNotifier', () {
    test('turning on asks for permission, schedules and saves', () async {
      final app = container();

      final message = await app
          .read(backgroundSyncProvider.notifier)
          .setEnabled(true);

      expect(message, isNull);
      expect(notifications.permissionRequests, 1);
      expect(scheduler.calls, ['schedule']);
      expect(settings.backgroundSyncEnabled, isTrue);
      expect(app.read(backgroundSyncProvider), isTrue);
    });

    test('a denied permission still schedules the refresh', () async {
      notifications.allowed = false;
      final app = container();

      final message = await app
          .read(backgroundSyncProvider.notifier)
          .setEnabled(true);

      expect(message, contains('Notifications are off'));
      expect(scheduler.calls, ['schedule']);
      expect(app.read(backgroundSyncProvider), isTrue);
    });

    test('turning off cancels and saves', () async {
      settings.backgroundSyncEnabled = true;
      final app = container();

      await app.read(backgroundSyncProvider.notifier).setEnabled(false);

      expect(scheduler.calls, ['cancel']);
      expect(settings.backgroundSyncEnabled, isFalse);
      expect(app.read(backgroundSyncProvider), isFalse);
    });

    test('a scheduling failure keeps the switch off', () async {
      scheduler.fail = true;
      final app = container();

      final message = await app
          .read(backgroundSyncProvider.notifier)
          .setEnabled(true);

      expect(message, 'Could not schedule.');
      expect(app.read(backgroundSyncProvider), isFalse);
      expect(settings.backgroundSyncEnabled, isFalse);
    });
  });

  testWidgets('Settings turns the daily refresh on, runs it and turns it off', (
    tester,
  ) async {
    usePhoneScreen(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsRepositoryProvider.overrideWithValue(settings),
          backgroundSchedulerProvider.overrideWithValue(scheduler),
          backgroundSyncAvailableProvider.overrideWithValue(true),
          notificationServiceProvider.overrideWithValue(notifications),
          movieRepositoryProvider.overrideWithValue(_MovieRepository()),
        ],
        child: const ViewTrackerApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();

    final runNow = find.widgetWithText(ListTile, 'Run now');
    expect(tester.widget<ListTile>(runNow).enabled, isFalse);

    await tester.tap(find.text('Daily refresh and reminders'));
    await tester.pumpAndSettle();
    expect(
      tester.widget<SwitchListTile>(find.byType(SwitchListTile)).value,
      isTrue,
    );
    expect(scheduler.calls, ['schedule']);

    await tester.tap(runNow);
    await tester.pumpAndSettle();
    expect(scheduler.calls, ['schedule', 'runNow']);
    expect(find.text('Refresh started in the background.'), findsOneWidget);

    await tester.tap(find.text('Daily refresh and reminders'));
    await tester.pumpAndSettle();
    expect(scheduler.calls, ['schedule', 'runNow', 'cancel']);
    expect(tester.widget<ListTile>(runNow).enabled, isFalse);
  });

  testWidgets('Settings explains when Android background work is unavailable', (
    tester,
  ) async {
    usePhoneScreen(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          settingsRepositoryProvider.overrideWithValue(settings),
          backgroundSyncAvailableProvider.overrideWithValue(false),
          movieRepositoryProvider.overrideWithValue(_MovieRepository()),
        ],
        child: const ViewTrackerApp(),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();

    expect(
      find.text('Daily refresh and reminders are available on Android.'),
      findsOneWidget,
    );
    expect(find.byType(SwitchListTile), findsNothing);
    expect(find.text('Run now'), findsNothing);
  });
}

class _MovieRepository implements MovieRepository {
  @override
  Future<MoviePage> searchMovies(String query, {int page = 1}) =>
      throw UnimplementedError();

  @override
  Future<MoviePage> getPopularMovies({int page = 1}) async => MoviePage(
    page: 1,
    totalPages: 1,
    totalResults: 1,
    results: [
      Movie.fromJson({'id': 1, 'title': 'A movie'}),
    ],
  );

  @override
  Future<MoviePage> discoverMovies(MovieDiscovery discovery, {int page = 1}) =>
      throw UnimplementedError();

  @override
  Future<List<MovieGenre>> getMovieGenres() async => const [];

  @override
  Future<MovieDetail> getMovieDetails(int movieId) =>
      throw UnimplementedError();
}
