// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Russian (`ru`).
class AppLocalizationsRu extends AppLocalizations {
  AppLocalizationsRu([String locale = 'ru']) : super(locale);

  @override
  String get retry => 'Повторить';

  @override
  String get navHome => 'Главная';

  @override
  String get navLibrary => 'Библиотека';

  @override
  String get settingsTitle => 'Настройки';

  @override
  String get goHome => 'На главную';

  @override
  String get invalidMovieId => 'Неверный ID фильма.';

  @override
  String get pageNotFound => 'Страница не найдена.';

  @override
  String get errorNoConnection =>
      'Нет подключения к интернету. Проверьте сеть и повторите попытку.';

  @override
  String get errorInvalidToken =>
      'Неверный токен TMDB. Проверьте значение в env.json.';

  @override
  String get errorMissingToken =>
      'Не задан TMDB_TOKEN. Запустите приложение с --dart-define-from-file=env.json';

  @override
  String errorServer(String status) {
    return 'Ошибка сервера ($status). Повторите попытку позже.';
  }

  @override
  String get errorLoadMovies =>
      'Не удалось загрузить фильмы. Повторите попытку.';

  @override
  String get errorDetailsUnavailable => 'Сведения о фильме недоступны.';

  @override
  String get errorGeneric => 'Что-то пошло не так. Повторите попытку.';

  @override
  String get errorLoadMore =>
      'Не удалось загрузить ещё фильмы. Повторите попытку.';

  @override
  String get errorRefresh => 'Не удалось обновить список фильмов.';

  @override
  String get errorLoadEntry => 'Не удалось загрузить запись из библиотеки.';

  @override
  String get errorLoadMovie => 'Не удалось загрузить фильм.';

  @override
  String get errorLoadDetails =>
      'Не удалось загрузить сведения о фильме. Повторите попытку.';

  @override
  String get errorLoadLibrary =>
      'Не удалось загрузить библиотеку. Повторите попытку.';

  @override
  String get errorSaveMovie => 'Не удалось сохранить фильм. Повторите попытку.';

  @override
  String get errorRemoveMovie => 'Не удалось удалить фильм. Повторите попытку.';

  @override
  String get errorSaveTheme => 'Не удалось сохранить тему. Повторите попытку.';

  @override
  String get errorSaveSetting =>
      'Не удалось сохранить настройку. Повторите попытку.';

  @override
  String get errorSchedule =>
      'Не удалось запланировать фоновое обновление. Повторите попытку.';

  @override
  String get searchMovies => 'Поиск фильмов';

  @override
  String get noMoviesFound => 'Фильмы не найдены';

  @override
  String get noMoviesMatchFilters => 'Нет фильмов, подходящих под эти фильтры';

  @override
  String get refreshingSavedMovies => 'Обновление сохранённых фильмов';

  @override
  String offlineNotice(String savedAt) {
    return 'Нет сети. Показаны фильмы, сохранённые $savedAt.';
  }

  @override
  String get endOfList => 'Это конец списка';

  @override
  String get loadingMovies => 'Загрузка фильмов';

  @override
  String posterOf(String title) {
    return 'Постер фильма «$title»';
  }

  @override
  String get unknownYear => 'Год неизвестен';

  @override
  String tmdbRating(String rating) {
    return 'Рейтинг TMDB $rating';
  }

  @override
  String tmdbRatingOutOfTen(String rating) {
    return 'Рейтинг TMDB $rating / 10';
  }

  @override
  String get notRated => 'На TMDB пока нет оценок';

  @override
  String yourRating(int rating) {
    return 'Ваша оценка $rating/10';
  }

  @override
  String get yourNote => 'Ваша заметка';

  @override
  String get filterAndSort => 'Фильтры и сортировка';

  @override
  String get filterAndSortMovies => 'Фильтры и сортировка фильмов';

  @override
  String get closeFilters => 'Закрыть фильтры';

  @override
  String filterChanges(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count изменения',
      many: '$count изменений',
      few: '$count изменения',
      one: '$count изменение',
    );
    return '$_temp0';
  }

  @override
  String get sortBy => 'Сортировка';

  @override
  String get sortMostPopular => 'Самые популярные';

  @override
  String get sortLeastPopular => 'Наименее популярные';

  @override
  String get sortNewest => 'Сначала новые';

  @override
  String get sortOldest => 'Сначала старые';

  @override
  String get releaseYear => 'Год выхода';

  @override
  String get anyYear => 'Любой год';

  @override
  String get enterFourDigitYear => 'Введите год из четырёх цифр.';

  @override
  String get popularOnly => 'Только популярные фильмы';

  @override
  String popularOnlyHint(int count) {
    return 'Первые $count по популярности на TMDB';
  }

  @override
  String get upcomingMovies => 'Ещё не вышедшие фильмы';

  @override
  String get upcomingInclude => 'Показать';

  @override
  String get upcomingExclude => 'Скрыть';

  @override
  String get upcomingOnly => 'Только они';

  @override
  String get upcomingHint => 'Учитывается запланированная дата премьеры.';

  @override
  String get genres => 'Жанры';

  @override
  String get loadingGenres => 'Загрузка жанров';

  @override
  String get errorLoadGenres => 'Не удалось загрузить жанры.';

  @override
  String get retryGenres => 'Повторить';

  @override
  String get noGenres => 'Жанры недоступны.';

  @override
  String get genresHint => 'Фильм подходит, если совпал хотя бы один жанр.';

  @override
  String get advancedFilters => 'Расширенные фильтры TMDB';

  @override
  String get advancedFiltersHint => 'Рейтинги, участники и доступность';

  @override
  String get reset => 'Сбросить';

  @override
  String get apply => 'Применить';

  @override
  String get includeAdult => 'Показывать фильмы для взрослых';

  @override
  String get includeVideos => 'Показывать видео';

  @override
  String get groupRelease => 'Выход, язык и страна';

  @override
  String get groupRatings => 'Рейтинги, длительность и возрастные ограничения';

  @override
  String get groupCredits => 'Участники, компании и ключевые слова';

  @override
  String get groupAvailability => 'Доступность онлайн';

  @override
  String get creditsHint =>
      'Используйте ID TMDB. Запятая означает «все», вертикальная черта — «любой».';

  @override
  String get releaseTypesHint =>
      'Типы релиза: 1 — премьера, 2 — ограниченный прокат, 3 — кинопрокат, 4 — цифровой, 5 — на носителях, 6 — ТВ.';

  @override
  String get certificationNeedsRegion =>
      'Для возрастного рейтинга укажите регион релиза.';

  @override
  String get streamingNeedsRegion => 'Сначала укажите регион онлайн-показа.';

  @override
  String useValue(String expected) {
    return 'Укажите $expected.';
  }

  @override
  String get exampleYear => 'Четыре цифры';

  @override
  String get exampleDate => 'ГГГГ-ММ-ДД';

  @override
  String get exampleRating => 'От 0 до 10';

  @override
  String get exampleCount => 'Любое';

  @override
  String get monetizationValues => 'flatrate, free, ads, rent или buy';

  @override
  String get expectedCountry => 'код страны, например US';

  @override
  String get expectedLanguage => 'код языка, например en';

  @override
  String get expectedLocale => 'код локали, например en-US';

  @override
  String get expectedYear => 'год из четырёх цифр';

  @override
  String get expectedDate => 'дату в формате ГГГГ-ММ-ДД';

  @override
  String get expectedRating => 'число от 0 до 10';

  @override
  String get expectedCount => 'целое неотрицательное число';

  @override
  String get expectedIds => 'ID TMDB, например 12|18';

  @override
  String get expectedReleaseTypes => 'числа от 1 до 6, например 2|3';

  @override
  String get optionReleaseYear => 'Год выхода (по TMDB)';

  @override
  String get optionPrimaryFrom => 'Премьера с';

  @override
  String get optionPrimaryTo => 'Премьера по';

  @override
  String get optionReleaseFrom => 'Дата релиза с';

  @override
  String get optionReleaseTo => 'Дата релиза по';

  @override
  String get optionRegion => 'Регион релиза';

  @override
  String get optionReleaseType => 'Типы релиза';

  @override
  String get optionLanguage => 'Язык оригинала';

  @override
  String get optionCountry => 'Страна';

  @override
  String get optionLocale => 'Язык результатов';

  @override
  String get optionExcludedGenres => 'Без жанров (ID)';

  @override
  String get optionMinRating => 'Рейтинг TMDB от';

  @override
  String get optionMaxRating => 'Рейтинг TMDB до';

  @override
  String get optionMinVotes => 'Голосов от';

  @override
  String get optionMaxVotes => 'Голосов до';

  @override
  String get optionMinRuntime => 'Минут от';

  @override
  String get optionMaxRuntime => 'Минут до';

  @override
  String get optionCertification => 'Возраст. рейтинг';

  @override
  String get optionMinCertification => 'Возр. рейтинг от';

  @override
  String get optionMaxCertification => 'Возр. рейтинг до';

  @override
  String get optionCertificationCountry => 'Страна рейтинга';

  @override
  String get optionCast => 'ID актёров';

  @override
  String get optionCrew => 'ID съёмочной группы';

  @override
  String get optionPeople => 'ID актёров или съёмочной группы';

  @override
  String get optionCompanies => 'ID кинокомпаний';

  @override
  String get optionExcludedCompanies => 'Без кинокомпаний (ID)';

  @override
  String get optionKeywords => 'Ключевые слова (ID)';

  @override
  String get optionExcludedKeywords => 'Без слов (ID)';

  @override
  String get optionWatchRegion => 'Регион показа';

  @override
  String get optionProviders => 'ID сервисов';

  @override
  String get optionExcludedProviders => 'Без сервисов (ID)';

  @override
  String get optionMonetization => 'Типы доступа';

  @override
  String get statusWatched => 'Просмотрено';

  @override
  String get statusPlanToWatch => 'Буду смотреть';

  @override
  String get statusDropped => 'Брошено';

  @override
  String get libraryTitle => 'Моя библиотека';

  @override
  String get filterAll => 'Все';

  @override
  String libraryEmptyForStatus(String status) {
    return 'В списке «$status» нет фильмов';
  }

  @override
  String get libraryEmpty => 'Сохранённых фильмов пока нет';

  @override
  String get libraryEmptyHint =>
      'Откройте фильм и выберите «Просмотрено», «Буду смотреть» или «Брошено».';

  @override
  String get browseMovies => 'Смотреть фильмы';

  @override
  String get selectMovie => 'Выберите фильм, чтобы увидеть сведения о нём';

  @override
  String get libraryEntry => 'Запись в библиотеке';

  @override
  String get loadingLibraryEntry => 'Загрузка записи';

  @override
  String get addEntry => 'Новая запись';

  @override
  String get editEntry => 'Изменить запись';

  @override
  String get saveEntry => 'Сохранить';

  @override
  String get saving => 'Сохранение…';

  @override
  String get status => 'Статус';

  @override
  String get favorite => 'Избранное';

  @override
  String get personalRating => 'Ваша оценка (необязательно)';

  @override
  String get personalRatingHint => 'Целое число от 1 до 10';

  @override
  String get errorRatingRange => 'Введите оценку от 1 до 10.';

  @override
  String get noteOptional => 'Заметка (необязательно)';

  @override
  String get errorNoteTooLong => 'Заметка должна быть не длиннее 500 символов.';

  @override
  String get searchHint => 'Введите название фильма';

  @override
  String searchNoResults(String query) {
    return 'По запросу «$query» ничего не найдено';
  }

  @override
  String get clearSearch => 'Очистить поиск';

  @override
  String get movieDetails => 'О фильме';

  @override
  String get closeDetails => 'Закрыть сведения';

  @override
  String get loadingMovieDetails => 'Загрузка сведений о фильме';

  @override
  String get releaseDateUnavailable => 'Дата выхода неизвестна';

  @override
  String releasedOn(String date) {
    return 'Дата выхода: $date';
  }

  @override
  String runtimeMinutes(int minutes) {
    return '$minutes мин';
  }

  @override
  String get runtimeUnavailable => 'Длительность неизвестна';

  @override
  String get synopsis => 'Описание';

  @override
  String get noSynopsis => 'Описание отсутствует.';

  @override
  String get myLibrarySection => 'Моя библиотека';

  @override
  String get removedFromLibrary => 'Удалено из библиотеки';

  @override
  String savedToStatus(String status) {
    return 'Сохранено в «$status»';
  }

  @override
  String get editLibraryEntry => 'Изменить запись в библиотеке';

  @override
  String get addLibraryEntry => 'Добавить запись в библиотеку';

  @override
  String get appearance => 'Оформление';

  @override
  String get themeSystem => 'Как в системе';

  @override
  String get themeSystemHint => 'Следовать настройке тёмной темы телефона';

  @override
  String get themeLight => 'Светлая';

  @override
  String get themeLightHint => 'Всегда использовать светлую тему';

  @override
  String get themeDark => 'Тёмная';

  @override
  String get themeDarkHint => 'Всегда использовать тёмную тему';

  @override
  String get languageSection => 'Язык';

  @override
  String get languageSystem => 'Язык устройства';

  @override
  String get errorSaveLanguage =>
      'Не удалось сохранить язык. Повторите попытку.';

  @override
  String get background => 'Фоновая работа';

  @override
  String get dailyRefresh => 'Ежедневное обновление и напоминания';

  @override
  String get dailyRefreshHint =>
      'Раз в день, если есть сеть и батарея не разряжена: обновляет популярные фильмы и напоминает о списке «Буду смотреть».';

  @override
  String get runNow => 'Запустить сейчас';

  @override
  String get runNowHint => 'Начать фоновое обновление немедленно';

  @override
  String get androidOnly =>
      'Ежедневное обновление и напоминания доступны на Android.';

  @override
  String get about => 'О приложении';

  @override
  String get tmdbLogo => 'Логотип The Movie Database';

  @override
  String get tmdbNotice =>
      'Этот продукт использует API TMDB, но не одобрен и не сертифицирован TMDB.';

  @override
  String get notificationsOff =>
      'Уведомления отключены, поэтому напоминаний не будет. Фильмы всё равно обновляются ежедневно.';

  @override
  String get refreshStarted => 'Обновление запущено в фоне.';

  @override
  String get reminderChannel => 'Напоминания «Буду смотреть»';

  @override
  String get reminderChannelHint =>
      'Ежедневное напоминание о фильмах, которые вы хотите посмотреть';

  @override
  String reminderTitle(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Вас ждут $count фильма',
      many: 'Вас ждут $count фильмов',
      few: 'Вас ждут $count фильма',
      one: 'Вас ждёт $count фильм',
    );
    return '$_temp0';
  }

  @override
  String reminderMore(String titles, int count) {
    return '$titles и ещё $count';
  }
}
