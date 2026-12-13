import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:view_tracker/data/models/movie.dart';
import 'package:view_tracker/data/models/movie_detail.dart';
import 'package:view_tracker/data/models/movie_discovery.dart';
import 'package:view_tracker/data/models/movie_genre.dart';
import 'package:view_tracker/data/models/movie_page.dart';
import 'package:view_tracker/data/models/theme_preference.dart';
import 'package:view_tracker/data/repository/movie_repository.dart';
import 'package:view_tracker/data/repository/shared_prefs_settings_repository.dart';
import 'package:view_tracker/di/providers.dart';
import 'package:view_tracker/main.dart';
import 'package:view_tracker/ui/settings/settings_screen.dart';
import 'package:view_tracker/ui/settings/theme_notifier.dart';

import 'fakes/fake_settings_repository.dart';

void main() {
  group('SharedPrefsSettingsRepository', () {
    Future<SharedPrefsSettingsRepository> open(Map<String, Object> stored) {
      SharedPreferences.setMockInitialValues(stored);
      return SharedPreferences.getInstance().then(
        SharedPrefsSettingsRepository.new,
      );
    }

    test('uses the system theme when nothing is saved', () async {
      final repository = await open({});
      expect(repository.themePreference, ThemePreference.system);
    });

    test('reads the saved theme and ignores unknown values', () async {
      expect(
        (await open({'theme_mode': 'dark'})).themePreference,
        ThemePreference.dark,
      );
      expect(
        (await open({'theme_mode': 'purple'})).themePreference,
        ThemePreference.system,
      );
    });

    test('saves the theme under the theme_mode key', () async {
      final repository = await open({});
      await repository.setThemePreference(ThemePreference.light);

      final preferences = await SharedPreferences.getInstance();
      expect(preferences.getString('theme_mode'), 'light');
      expect(repository.themePreference, ThemePreference.light);
    });
  });

  group('ThemePreferenceNotifier', () {
    test('applies and saves the chosen theme', () async {
      final settings = FakeSettingsRepository(ThemePreference.light);
      final container = ProviderContainer.test(
        overrides: [settingsRepositoryProvider.overrideWithValue(settings)],
      );
      expect(container.read(themePreferenceProvider), ThemePreference.light);

      final error = await container
          .read(themePreferenceProvider.notifier)
          .select(ThemePreference.dark);

      expect(error, isNull);
      expect(container.read(themePreferenceProvider), ThemePreference.dark);
      expect(settings.themePreference, ThemePreference.dark);
    });

    test('keeps the theme for this session when saving fails', () async {
      final settings = FakeSettingsRepository()..failSaving = true;
      final container = ProviderContainer.test(
        overrides: [settingsRepositoryProvider.overrideWithValue(settings)],
      );

      final error = await container
          .read(themePreferenceProvider.notifier)
          .select(ThemePreference.dark);

      expect(error, 'Could not save the theme.');
      expect(container.read(themePreferenceProvider), ThemePreference.dark);
      expect(settings.themePreference, ThemePreference.system);
    });
  });

  testWidgets('Choosing Dark in Settings switches the app theme', (
    tester,
  ) async {
    final settings = FakeSettingsRepository();
    await _pumpApp(tester, settings);

    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Settings'),
      ),
    );
    await tester.pumpAndSettle();
    expect(_brightness(tester), Brightness.light);

    await tester.tap(find.text('Dark'));
    await tester.pumpAndSettle();

    expect(_brightness(tester), Brightness.dark);
    expect(settings.themePreference, ThemePreference.dark);
    expect(
      tester
          .widget<RadioGroup<ThemePreference>>(
            find.byType(RadioGroup<ThemePreference>),
          )
          .groupValue,
      ThemePreference.dark,
    );
  });

  testWidgets('A saved Light theme wins over a dark phone setting', (
    tester,
  ) async {
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);

    await _pumpApp(tester, FakeSettingsRepository(ThemePreference.light));
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();
    expect(_brightness(tester), Brightness.light);

    await tester.tap(find.text('System default'));
    await tester.pumpAndSettle();
    expect(_brightness(tester), Brightness.dark);
  });

  testWidgets('Settings shows an error when the theme cannot be saved', (
    tester,
  ) async {
    await _pumpApp(tester, FakeSettingsRepository()..failSaving = true);
    await tester.tap(find.byIcon(Icons.settings_outlined));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Light'));
    await tester.pumpAndSettle();

    expect(find.text('Could not save the theme.'), findsOneWidget);
  });
}

Brightness _brightness(WidgetTester tester) =>
    Theme.of(tester.element(find.byType(SettingsScreen))).brightness;

Future<void> _pumpApp(
  WidgetTester tester,
  FakeSettingsRepository settings,
) async {
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        settingsRepositoryProvider.overrideWithValue(settings),
        movieRepositoryProvider.overrideWithValue(_MovieRepository()),
      ],
      child: const ViewTrackerApp(),
    ),
  );
  await tester.pumpAndSettle();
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
