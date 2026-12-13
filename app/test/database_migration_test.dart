import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:view_tracker/data/local/app_database.dart';
import 'package:view_tracker/data/models/library_status.dart';

import 'generated_migrations/schema.dart';
import 'generated_migrations/schema_v1.dart' as v1;

void main() {
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  test('Upgrading from v1 produces exactly the v2 schema', () async {
    final connection = await verifier.startAt(1);
    final db = AppDatabase(connection);
    addTearDown(db.close);

    await verifier.migrateAndValidate(db, 2);
  });

  test('Upgrading from v1 keeps the saved library', () async {
    final schema = await verifier.schemaAt(1);
    final oldDb = v1.DatabaseAtV1(schema.newConnection());
    await oldDb.customStatement(
      "INSERT INTO movies (id, title, overview, genre_json, fetched_at) "
      "VALUES (42, 'Saved movie', '', '[]', 0)",
    );
    await oldDb.customStatement(
      'INSERT INTO library_entries (movie_id, status, favorite, updated_at) '
      "VALUES (42, 'watched', 0, 0)",
    );
    await oldDb.close();

    final db = AppDatabase(schema.newConnection());
    addTearDown(db.close);

    final entries = await db.select(db.libraryEntries).get();
    expect(entries.single.movieId, 42);
    expect(entries.single.status, LibraryStatus.watched);
    expect((await db.select(db.movies).get()).single.title, 'Saved movie');
    expect(await db.select(db.feedItems).get(), isEmpty);
  });
}
