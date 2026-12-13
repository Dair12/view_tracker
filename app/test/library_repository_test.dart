import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:view_tracker/data/local/app_database.dart';
import 'package:view_tracker/data/models/library_status.dart';
import 'package:view_tracker/data/models/movie.dart';
import 'package:view_tracker/data/models/movie_detail.dart';
import 'package:view_tracker/data/repository/drift_library_repository.dart';
import 'package:view_tracker/data/repository/library_repository.dart';

void main() {
  late AppDatabase db;
  late DriftLibraryRepository repository;

  const summary = Movie(
    id: 42,
    title: 'Example Movie',
    overview: 'Catalog synopsis',
    posterPath: '/poster.jpg',
    releaseDate: '2025-04-24',
    voteAverage: 7.5,
  );
  final detail = MovieDetail.fromJson({
    'id': 42,
    'title': 'Example Movie',
    'overview': 'Full synopsis',
    'runtime': 111,
    'vote_average': 7.5,
    'genres': [
      {'id': 18, 'name': 'Drama'},
    ],
  });

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repository = DriftLibraryRepository(db);
  });

  tearDown(() => db.close());

  Future<LibraryEntryRow> entry() => (db.select(
    db.libraryEntries,
  )..where((e) => e.movieId.equals(42))).getSingle();
  Future<MovieRow> movie() =>
      (db.select(db.movies)..where((m) => m.id.equals(42))).getSingle();

  test('saveMovie stores the movie and its status', () async {
    await repository.saveMovie(detail, LibraryStatus.planToWatch);

    final saved = await movie();
    expect(saved.title, 'Example Movie');
    expect(saved.runtime, 111);
    expect(saved.genreJson, '[{"id":18,"name":"Drama"}]');
    expect((await entry()).status, LibraryStatus.planToWatch);
  });

  test(
    'saveEntry creates, edits and clears optional personal fields',
    () async {
      expect(await repository.getEntry(summary.id), isNull);
      await repository.saveEntry(
        detail,
        LibraryStatus.watched,
        favorite: true,
        personalRating: 9,
        note: 'Watch again',
      );

      final saved = (await repository.getEntry(summary.id))!;
      expect(saved.movie.title, summary.title);
      expect(saved.status, LibraryStatus.watched);
      expect(saved.favorite, isTrue);
      expect(saved.personalRating, 9);
      expect(saved.note, 'Watch again');

      await repository.saveEntry(
        saved.movie,
        LibraryStatus.planToWatch,
        favorite: false,
      );
      final edited = (await repository.watchLibrary().first).single;
      expect(edited.status, LibraryStatus.planToWatch);
      expect(edited.favorite, isFalse);
      expect(edited.personalRating, isNull);
      expect(edited.note, isNull);
      expect((await movie()).runtime, 111);
    },
  );

  test('An invalid edit leaves the saved entry intact', () async {
    await repository.saveMovie(summary, LibraryStatus.watched);

    for (final (rating, note) in [(11, null), (7, 'x' * 501)]) {
      await expectLater(
        repository.saveEntry(
          summary,
          LibraryStatus.dropped,
          favorite: true,
          personalRating: rating,
          note: note,
        ),
        throwsA(isA<LibraryRepositoryException>()),
      );
    }

    final saved = (await repository.getEntry(summary.id))!;
    expect(saved.status, LibraryStatus.watched);
    expect(saved.favorite, isFalse);
    expect(saved.personalRating, isNull);
    expect(saved.note, isNull);
  });

  test('status is stored as the documented text value', () async {
    await repository.saveMovie(summary, LibraryStatus.planToWatch);

    final row = await db
        .customSelect('SELECT status FROM library_entries')
        .getSingle();
    expect(row.read<String>('status'), 'plan_to_watch');
  });

  test('saving again changes the status but keeps personal fields', () async {
    await repository.saveMovie(summary, LibraryStatus.planToWatch);
    await (db.update(
      db.libraryEntries,
    )..where((e) => e.movieId.equals(42))).write(
      const LibraryEntriesCompanion(
        favorite: Value(true),
        personalRating: Value(9),
        note: Value('Loved it'),
      ),
    );

    await repository.saveMovie(summary, LibraryStatus.watched);

    final row = await entry();
    expect(row.status, LibraryStatus.watched);
    expect(row.favorite, isTrue);
    expect(row.personalRating, 9);
    expect(row.note, 'Loved it');
  });

  test('a summary does not erase details saved earlier', () async {
    await repository.saveMovie(detail, LibraryStatus.watched);
    await repository.saveMovie(summary, LibraryStatus.dropped);

    final saved = await movie();
    expect(saved.runtime, 111);
    expect(saved.genreJson, contains('Drama'));
    expect(saved.overview, 'Catalog synopsis');
  });

  test('removeEntry deletes the entry and keeps the cached movie', () async {
    await repository.saveMovie(summary, LibraryStatus.watched);
    await repository.removeEntry(42);

    expect(await db.select(db.libraryEntries).get(), isEmpty);
    expect(await db.select(db.movies).get(), hasLength(1));
  });

  test('database rejects a personal rating outside 1-10', () async {
    await repository.saveMovie(summary, LibraryStatus.watched);

    final update =
        (db.update(db.libraryEntries)..where((e) => e.movieId.equals(42)))
            .write(const LibraryEntriesCompanion(personalRating: Value(11)));
    await expectLater(update, throwsA(isA<SqliteException>()));
  });

  test('watchStatus emits every change', () async {
    final statuses = repository.watchStatus(42);
    final expectation = expectLater(
      statuses,
      emitsInOrder([
        null,
        LibraryStatus.planToWatch,
        LibraryStatus.watched,
        null,
      ]),
    );

    await pumpEventQueue();
    await repository.saveMovie(summary, LibraryStatus.planToWatch);
    await pumpEventQueue();
    await repository.saveMovie(summary, LibraryStatus.watched);
    await pumpEventQueue();
    await repository.removeEntry(42);

    await expectation;
  });

  group('watchLibrary', () {
    Movie movieWith(int id, String title) => Movie(
      id: id,
      title: title,
      overview: '',
      posterPath: null,
      releaseDate: null,
      voteAverage: 6.0,
    );

    Future<void> setUpdatedAt(int movieId, DateTime time) =>
        (db.update(db.libraryEntries)..where((e) => e.movieId.equals(movieId)))
            .write(LibraryEntriesCompanion(updatedAt: Value(time)));

    test('joins entries with movie metadata, newest first', () async {
      await repository.saveMovie(summary, LibraryStatus.watched);
      await repository.saveMovie(
        movieWith(7, 'Older Movie'),
        LibraryStatus.planToWatch,
      );
      await setUpdatedAt(42, DateTime(2026, 3, 2));
      await setUpdatedAt(7, DateTime(2026, 3, 1));

      final items = await repository.watchLibrary().first;

      expect(items.map((i) => i.movie.id), [42, 7]);
      final first = items.first;
      expect(first.movie.title, 'Example Movie');
      expect(first.movie.posterPath, '/poster.jpg');
      expect(first.movie.voteAverage, 7.5);
      expect(first.status, LibraryStatus.watched);
      expect(first.favorite, isFalse);
      expect(first.updatedAt, DateTime(2026, 3, 2));
    });

    test('filters by status', () async {
      await repository.saveMovie(summary, LibraryStatus.watched);
      await repository.saveMovie(movieWith(7, 'Later'), LibraryStatus.dropped);

      final dropped = await repository
          .watchLibrary(status: LibraryStatus.dropped)
          .first;
      final planned = await repository
          .watchLibrary(status: LibraryStatus.planToWatch)
          .first;

      expect(dropped.map((i) => i.movie.id), [7]);
      expect(planned, isEmpty);
    });

    test('a missing TMDB rating becomes 0', () async {
      await repository.saveMovie(summary, LibraryStatus.watched);
      await (db.update(db.movies)..where((m) => m.id.equals(42))).write(
        const MoviesCompanion(voteAverage: Value(null)),
      );

      final items = await repository.watchLibrary().first;
      expect(items.single.movie.voteAverage, 0.0);
    });

    test('emits after save, status change and removal', () async {
      final watched = repository.watchLibrary(status: LibraryStatus.watched);
      final expectation = expectLater(
        watched.map((items) => items.map((i) => i.movie.id).toList()),
        emitsInOrder([
          isEmpty,
          [42],
          isEmpty, // Moved to Dropped.
          [42],
          isEmpty, // Removed; the cached movie row stays.
        ]),
      );

      await pumpEventQueue();
      await repository.saveMovie(summary, LibraryStatus.watched);
      await pumpEventQueue();
      await repository.saveMovie(summary, LibraryStatus.dropped);
      await pumpEventQueue();
      await repository.saveMovie(summary, LibraryStatus.watched);
      await pumpEventQueue();
      await repository.removeEntry(42);

      await expectation;
      expect(await db.select(db.movies).get(), hasLength(1));
    });
  });
}
