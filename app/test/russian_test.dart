import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show DatabaseConnection;
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:view_tracker/data/local/app_database.dart';
import 'package:view_tracker/data/models/app_language.dart';
import 'package:view_tracker/data/models/library_status.dart';
import 'package:view_tracker/data/models/movie.dart';
import 'package:view_tracker/data/models/movie_discover_option.dart';
import 'package:view_tracker/data/models/movie_discovery.dart';
import 'package:view_tracker/data/repository/cached_movie_repository.dart';
import 'package:view_tracker/data/repository/drift_library_repository.dart';
import 'package:view_tracker/data/repository/library_repository.dart';
import 'package:view_tracker/data/repository/shared_prefs_settings_repository.dart';
import 'package:view_tracker/data/repository/tmdb_movie_repository.dart';
import 'package:view_tracker/di/language_providers.dart';
import 'package:view_tracker/di/providers.dart';
import 'package:view_tracker/l10n/l10n.dart';
import 'package:view_tracker/main.dart';
import 'package:view_tracker/ui/app_router.dart';

import 'fakes/fake_bilingual_tmdb_api.dart';
import 'fakes/fake_settings_repository.dart';

final _russian = lookupAppLocalizations(const Locale('ru'));

void main() {
  test('Every message is translated', () {
    Set<String> keys(String language) => {
      for (final key in (jsonDecode(
        File('lib/l10n/app_$language.arb').readAsStringSync(),
      ) as Map<String, dynamic>).keys)
        if (!key.startsWith('@')) key,
    };
    expect(keys('ru'), keys('en'));
  });

  test('Russian plurals agree with the number', () {
    expect(_russian.reminderTitle(1), 'Вас ждёт 1 фильм');
    expect(_russian.reminderTitle(3), 'Вас ждут 3 фильма');
    expect(_russian.reminderTitle(5), 'Вас ждут 5 фильмов');
    expect(_russian.reminderTitle(11), 'Вас ждут 11 фильмов');
    expect(_russian.reminderTitle(21), 'Вас ждёт 21 фильм');
  });

  group('TmdbMovieRepository', () {
    late FakeBilingualTmdbApi api;
    setUp(() => api = FakeBilingualTmdbApi());

    test('asks for Russian and fills missing overviews in English', () async {
      final page = await TmdbMovieRepository(
        api,
        l10n: _russian,
      ).getPopularMovies();

      expect(api.languages, ['ru-RU', null]);
      expect(page.results.map((m) => m.title), ['Прибытие', 'Дюна']);
      expect(page.results.map((m) => m.overview), [
        'Лингвист говорит с пришельцами.',
        'A desert planet.',
      ]);
    });

    test('details ask for English only when the overview is missing', () async {
      final repository = TmdbMovieRepository(api, l10n: _russian);

      final translated = await repository.getMovieDetails(1);
      expect(translated.genres.single.name, 'фантастика');
      expect(api.languages, ['ru-RU']);

      final partial = await repository.getMovieDetails(2);
      expect(partial.title, 'Дюна');
      expect(partial.overview, 'A desert planet.');
      expect(partial.runtime, 116);
    });

    test('English sends no language and no second request', () async {
      await TmdbMovieRepository(api).getPopularMovies();
      expect(api.languages, [null]);
    });

    test('Results language from the filters wins', () async {
      await TmdbMovieRepository(api, l10n: _russian).discoverMovies(
        MovieDiscovery(options: {MovieDiscoverOption.locale: 'de-DE'}),
      );
      expect(api.languages, ['de-DE']);
    });
  });

  test('Opening a saved movie stores its translated title', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final api = FakeBilingualTmdbApi();
    final library = DriftLibraryRepository(db);
    final english = await TmdbMovieRepository(api).getMovieDetails(1);
    await library.saveMovie(english, LibraryStatus.watched);

    final russian = CachedMovieRepository(
      TmdbMovieRepository(api, l10n: _russian),
      db,
    );
    await russian.getMovieDetails(1);
    await russian.getMovieDetails(2);

    expect((await library.getEntry(1))!.movie.title, 'Прибытие');
    // A movie that is only viewed is not stored.
    expect(await db.select(db.movies).get(), hasLength(1));
  });

  test('A decimal comma is accepted in rating filters', () {
    expect(MovieDiscoverOption.minRating.normalize('7,5'), '7.5');
  });

  test('The language is saved and unknown values are ignored', () async {
    SharedPreferences.setMockInitialValues({'language': 'klingon'});
    final repository = SharedPrefsSettingsRepository(
      await SharedPreferences.getInstance(),
    );
    expect(repository.language, AppLanguage.system);
    await repository.setLanguage(AppLanguage.russian);
    expect(repository.language, AppLanguage.russian);
  });

  testWidgets('A Russian device gets a Russian app', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('ru', 'KZ')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await _pumpApp(tester, FakeSettingsRepository());

    expect(find.text('Главная'), findsOneWidget);
    expect(find.text('Прибытие'), findsOneWidget);
    expect(find.text('8,3'), findsNWidgets(2));
  });

  testWidgets('An untranslated device language falls back to English', (
    tester,
  ) async {
    tester.platformDispatcher.localesTestValue = const [Locale('fr')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await _pumpApp(tester, FakeSettingsRepository());
    expect(find.text('Home'), findsOneWidget);
  });

  testWidgets('Choosing Russian translates the app, movies and search', (
    tester,
  ) async {
    final settings = FakeSettingsRepository();
    final container = await _pumpApp(tester, settings);
    final router = container.read(appRouterProvider);

    router.go('/home/search');
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'a');
    await tester.pump(const Duration(milliseconds: 400));
    await tester.pumpAndSettle();
    expect(find.text('Arrival'), findsOneWidget);

    router.go('/settings');
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Русский'));
    await tester.tap(find.text('Русский'));
    await tester.pumpAndSettle();
    expect(find.text('Язык устройства'), findsOneWidget);
    expect(settings.language, AppLanguage.russian);

    router.go('/home/search');
    await tester.pumpAndSettle();
    expect(find.text('Прибытие'), findsOneWidget);
    expect(find.text('Arrival'), findsNothing);

    router.go('/home');
    await tester.pumpAndSettle();
    expect(find.text('Прибытие'), findsOneWidget);
    expect(find.text('Самые популярные'), findsOneWidget);
  });

  testWidgets('Errors from long-lived repositories follow the language', (
    tester,
  ) async {
    final container = await _pumpApp(tester, FakeSettingsRepository());
    final library = container.read(libraryRepositoryProvider);
    Future<void> saveInvalid() => library.saveEntry(
      Movie.fromJson({'id': 1, 'title': 'A'}),
      LibraryStatus.watched,
      favorite: false,
      personalRating: 11,
    );
    Matcher fails(String message) => throwsA(
      isA<LibraryRepositoryException>().having(
        (e) => e.message,
        'message',
        message,
      ),
    );

    await expectLater(saveInvalid(), fails('Enter a rating from 1 to 10.'));
    await container
        .read(appLanguageProvider.notifier)
        .select(AppLanguage.russian);
    await tester.pumpAndSettle();
    await expectLater(saveInvalid(), fails('Введите оценку от 1 до 10.'));
  });

  testWidgets('A failed settings save is reported in Russian', (tester) async {
    final container = ProviderContainer.test(
      overrides: [
        sharedPreferencesProvider.overrideWithValue(_BrokenPreferences()),
      ],
    );
    expect(
      await container
          .read(appLanguageProvider.notifier)
          .select(AppLanguage.russian),
      'Не удалось сохранить язык. Повторите попытку.',
    );
  });

  // Russian text is longer: a RenderFlex overflow fails these tests.
  for (final scale in [1.0, 2.0]) {
    testWidgets('Russian fits a small phone at text scale $scale', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(360, 740);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = scale;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final container = await _pumpApp(
        tester,
        FakeSettingsRepository()..language = AppLanguage.russian,
      );
      await container
          .read(libraryRepositoryProvider)
          .saveMovie(
            await container.read(movieRepositoryProvider).getMovieDetails(1),
            LibraryStatus.planToWatch,
          );
      final router = container.read(appRouterProvider);
      for (final path in ['/library', '/settings', '/movies/1', '/home']) {
        router.go(path);
        await tester.pumpAndSettle();
      }
      await tester.tap(find.text('Самые популярные'));
      await tester.pumpAndSettle();
      await tester.ensureVisible(find.text('Расширенные фильтры TMDB'));
      await tester.tap(find.text('Расширенные фильтры TMDB'));
      await tester.pumpAndSettle();
      expect(find.text('Язык оригинала'), findsOneWidget);
      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      router.go('/movies/1/edit');
      await tester.pumpAndSettle();
      expect(find.text('Изменить запись'), findsOneWidget);
    });
  }
}

Future<ProviderContainer> _pumpApp(
  WidgetTester tester,
  FakeSettingsRepository settings,
) async {
  final db = AppDatabase(
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );
  addTearDown(db.close);
  final container = ProviderContainer.test(
    overrides: [
      settingsRepositoryProvider.overrideWithValue(settings),
      tmdbApiProvider.overrideWithValue(FakeBilingualTmdbApi()),
      appDatabaseProvider.overrideWithValue(db),
    ],
  );
  await tester.pumpWidget(
    UncontrolledProviderScope(
      container: container,
      child: const ViewTrackerApp(),
    ),
  );
  await tester.pumpAndSettle();
  return container;
}

class _BrokenPreferences extends Fake implements SharedPreferences {
  @override
  String? getString(String key) => null;

  @override
  Future<bool> setString(String key, String value) async => false;
}
