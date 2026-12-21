import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rocquet/data/local/app_database.dart';

void main() {
  test('migrates version 1 matches to a nullable start time', () async {
    final database = AppDatabase(
      NativeDatabase.memory(
        setup: (db) {
          db
            ..execute('''
              CREATE TABLE players (
                id TEXT NOT NULL,
                name TEXT NOT NULL,
                player_json TEXT NOT NULL,
                created_at INTEGER NOT NULL,
                PRIMARY KEY (id)
              )
            ''')
            ..execute('''
              CREATE TABLE matches (
                id TEXT NOT NULL,
                status TEXT NOT NULL,
                started_at INTEGER NOT NULL,
                ended_at INTEGER,
                match_json TEXT NOT NULL,
                created_at INTEGER NOT NULL,
                PRIMARY KEY (id)
              )
            ''')
            ..execute('''
              INSERT INTO matches (
                id, status, started_at, match_json, created_at
              ) VALUES ('old', 'playing', 0, '{}', 0)
            ''')
            ..execute('PRAGMA user_version = 1');
        },
      ),
    );
    addTearDown(database.close);

    final oldRows = await database.select(database.matches).get();

    expect(oldRows, hasLength(1));
    expect(oldRows.single.id, 'old');
    expect(oldRows.single.startedAt, isNotNull);

    await database
        .into(database.matches)
        .insert(
          MatchesCompanion.insert(
            id: 'created',
            status: 'created',
            matchJson: '{}',
            createdAt: DateTime.utc(2026),
          ),
        );
    final rows = await database.select(database.matches).get();

    expect(rows, hasLength(2));
    expect(
      rows.singleWhere((row) => row.id == 'created').startedAt,
      isNull,
    );
  });
}
