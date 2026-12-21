// dart format width=80
import 'package:drift/drift.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rocquet/data/local/app_database.dart';

import 'generated/schema.dart';
import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  group('simple database migrations', () {
    // These simple tests verify all possible schema updates with a simple (no
    // data) migration. This is a quick way to ensure that written database
    // migrations properly alter the schema.
    const versions = GeneratedHelper.versions;
    for (final (i, fromVersion) in versions.indexed) {
      group('from $fromVersion', () {
        for (final toVersion in versions.skip(i + 1)) {
          test('to $toVersion', () async {
            final schema = await verifier.schemaAt(fromVersion);
            final db = AppDatabase(schema.newConnection());
            await verifier.migrateAndValidate(db, toVersion);
            await db.close();
          });
        }
      });
    }
  });

  test('migration from v1 to v2 does not corrupt data', () async {
    const oldPlayersData = <v1.PlayersData>[
      v1.PlayersData(
        id: 'player-1',
        name: 'Alice',
        playerJson: '{"id":"player-1","name":"Alice"}',
        createdAt: 1767225600,
      ),
    ];
    const expectedNewPlayersData = <v2.PlayersData>[
      v2.PlayersData(
        id: 'player-1',
        name: 'Alice',
        playerJson: '{"id":"player-1","name":"Alice"}',
        createdAt: 1767225600,
      ),
    ];

    const oldMatchesData = <v1.MatchesData>[
      v1.MatchesData(
        id: 'playing-match',
        status: 'playing',
        startedAt: 1767225600,
        matchJson: '{"version":1,"match":{}}',
        createdAt: 1767225600,
      ),
      v1.MatchesData(
        id: 'finished-match',
        status: 'finished',
        startedAt: 1767225600,
        endedAt: 1767229200,
        matchJson: '{"version":1,"match":{}}',
        createdAt: 1767225600,
      ),
    ];
    const expectedNewMatchesData = <v2.MatchesData>[
      v2.MatchesData(
        id: 'playing-match',
        status: 'playing',
        startedAt: 1767225600,
        matchJson: '{"version":1,"match":{}}',
        createdAt: 1767225600,
      ),
      v2.MatchesData(
        id: 'finished-match',
        status: 'finished',
        startedAt: 1767225600,
        endedAt: 1767229200,
        matchJson: '{"version":1,"match":{}}',
        createdAt: 1767225600,
      ),
    ];

    await verifier.testWithDataIntegrity(
      oldVersion: 1,
      newVersion: 2,
      createOld: v1.DatabaseAtV1.new,
      createNew: v2.DatabaseAtV2.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch
          ..insertAll(oldDb.players, oldPlayersData)
          ..insertAll(oldDb.matches, oldMatchesData);
      },
      validateItems: (newDb) async {
        expect(expectedNewPlayersData, await newDb.select(newDb.players).get());
        expect(expectedNewMatchesData, await newDb.select(newDb.matches).get());
      },
    );
  });
}
