import 'dart:convert';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rocquet/data/local/app_database.dart';
import 'package:rocquet/data/repositories/player_repository.dart';
import 'package:rocquet/domain/models/player.dart';

void main() {
  late AppDatabase database;
  late PlayerRepository repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = PlayerRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  test('loads no players from an empty database', () async {
    await repository.load();

    expect(await repository.getAll(), isEmpty);
  });

  test('adds and reloads a player', () async {
    final player = await repository.add(_player('Joshua Filler'));

    expect(player.name, 'Joshua Filler');
    expect(await repository.getAll(), [player]);

    final reloaded = PlayerRepository(database);
    await reloaded.load();

    expect(await reloaded.getAll(), [player]);
  });

  test('reuses an existing name case-insensitively', () async {
    final first = await repository.add(_player('Joshua Filler', id: 'first'));
    final second = await repository.add(_player('joshua filler', id: 'second'));

    expect(second.id, first.id);
    expect(await repository.getAll(), hasLength(1));
  });

  test('sorts players by name', () async {
    await repository.add(_player('Zed', id: 'zed'));
    await repository.add(_player('alice', id: 'alice'));
    await repository.add(_player('Bob', id: 'bob'));

    expect(
      (await repository.getAll()).map((player) => player.name),
      ['alice', 'Bob', 'Zed'],
    );

    final reloaded = PlayerRepository(database);
    await reloaded.load();

    expect(
      (await reloaded.getAll()).map((player) => player.name),
      ['alice', 'Bob', 'Zed'],
    );
  });

  test('deletes a player', () async {
    final player = await repository.add(_player('Joshua Filler'));

    await repository.delete(player.id);

    expect(await repository.getAll(), isEmpty);
  });

  test('skips malformed and unsupported rows', () async {
    final valid = await repository.add(_player('Valid', id: 'valid'));
    await database
        .into(database.players)
        .insert(
          PlayersCompanion.insert(
            id: 'bad-json',
            name: 'Bad',
            playerJson: 'not json',
            createdAt: DateTime.utc(2026),
          ),
        );
    await database
        .into(database.players)
        .insert(
          PlayersCompanion.insert(
            id: 'bad-version',
            name: 'Unsupported',
            playerJson: jsonEncode(<String, Object?>{
              'version': 2,
              'player': {},
            }),
            createdAt: DateTime.utc(2026),
          ),
        );

    final reloaded = PlayerRepository(database);
    await reloaded.load();

    expect(await reloaded.getAll(), [valid]);
  });
}

Player _player(String name, {String id = 'p1'}) => Player(id: id, name: name);
