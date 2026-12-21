import 'dart:convert';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:rocquet/data/local/app_database.dart';
import 'package:rocquet/data/local/match_codec.dart';
import 'package:rocquet/data/repositories/match_repository.dart';
import 'package:rocquet/domain/models/match.dart';

import '../../helpers/factories.dart';

// ---------------------------------------------------------------------------

final DateTime _base = DateTime(2026);

Match _playingMatch(
  String id, {
  DateTime? startedAt,
  int score = 0,
  DateTime? pausedAt,
  int totalPausedSeconds = 0,
}) {
  return makeMatch(
    sides: [
      makeSide('0', score: score),
      makeSide('1'),
    ],
  ).copyWith(
    id: id,
    status: MatchStatus.playing,
    startedAt: startedAt ?? _base,
    pausedAt: pausedAt,
    totalPausedSeconds: totalPausedSeconds,
    currentSideIndex: 0,
  );
}

Match _finishedMatch(String id, DateTime endedAt) {
  return makeMatch(
    sides: [makeSide('0', score: 10), makeSide('1', score: 5)],
  ).copyWith(
    id: id,
    status: MatchStatus.finished,
    startedAt: endedAt.subtract(const Duration(hours: 1)),
    endedAt: endedAt,
    winnerIndex: 0,
  );
}

// ---------------------------------------------------------------------------

void main() {
  late AppDatabase database;
  late MatchRepository repository;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
    repository = MatchRepository(database);
  });

  tearDown(() async {
    await database.close();
  });

  group('load', () {
    test('loads no matches from an empty database', () async {
      await repository.load();

      expect(repository.getOngoing(), isEmpty);
      expect(repository.getFinished(), isEmpty);
    });

    test('skips malformed and unsupported rows', () async {
      final valid = _playingMatch('valid');
      await repository.save(valid);
      await database
          .into(database.matches)
          .insert(
            MatchesCompanion.insert(
              id: 'bad-json',
              status: MatchStatus.playing.name,
              startedAt: Value(_base),
              matchJson: 'not json',
              createdAt: DateTime.utc(2026),
            ),
          );
      await database
          .into(database.matches)
          .insert(
            MatchesCompanion.insert(
              id: 'bad-version',
              status: MatchStatus.playing.name,
              startedAt: Value(_base),
              matchJson: jsonEncode(<String, Object?>{
                'version': 2,
                'match': {},
              }),
              createdAt: DateTime.utc(2026),
            ),
          );

      final reloaded = MatchRepository(database);
      await reloaded.load();

      expect(reloaded.getOngoing(), [valid]);
    });
  });

  group('save', () {
    test('stores and reloads a created match', () async {
      final match = makeMatch();
      await repository.save(match);

      final rows = await database.select(database.matches).get();

      expect(rows.single.status, MatchStatus.created.name);
      expect(rows.single.startedAt, isNull);
      expect(rows.single.endedAt, isNull);
      expect(repository.getOngoing(), [match]);
      expect(repository.getFinished(), isEmpty);

      final reloaded = MatchRepository(database);
      await reloaded.load();

      expect(reloaded.getOngoing(), [match]);
    });

    test('updates a playing match back to created', () async {
      final match = _playingMatch('playing');
      await repository.save(match);
      final created = match.copyWith(
        status: MatchStatus.created,
        startedAt: null,
        endedAt: null,
        pausedAt: null,
        currentSideIndex: null,
      );

      await repository.save(created);
      final row = await database.select(database.matches).getSingle();

      expect(row.status, MatchStatus.created.name);
      expect(row.startedAt, isNull);
      expect(row.endedAt, isNull);
      expect(repository.getOngoing(), [created]);
    });

    test('stores and reloads a playing match', () async {
      final match = _playingMatch('playing', score: 3);

      await repository.save(match);
      final reloaded = MatchRepository(database);
      await reloaded.load();

      expect(reloaded.getOngoing(), [match]);
      expect(reloaded.getFinished(), isEmpty);
    });

    test('stores and reloads a finished match', () async {
      final match = _finishedMatch(
        'finished',
        _base.add(const Duration(days: 1)),
      );

      await repository.save(match);
      final reloaded = MatchRepository(database);
      await reloaded.load();

      expect(reloaded.getFinished(), [match]);
      expect(reloaded.getOngoing(), isEmpty);
    });

    test('stores UTC JSON and matching column instants', () async {
      final match = _finishedMatch(
        'finished',
        _base.add(const Duration(days: 1)),
      );

      await repository.save(match);
      final row = await database.select(database.matches).getSingle();
      final decoded = MatchCodec.decode(row.matchJson);

      expect(decoded.startedAt!.isUtc, isTrue);
      expect(decoded.endedAt!.isUtc, isTrue);
      expect(row.startedAt!.isAtSameMomentAs(match.startedAt!), isTrue);
      expect(row.endedAt!.isAtSameMomentAs(match.endedAt!), isTrue);
    });

    test('loads pause fields with local timestamps', () async {
      final match = _playingMatch(
        'paused',
        pausedAt: _base.add(const Duration(minutes: 5)),
        totalPausedSeconds: 60,
      );

      await repository.save(match);
      final reloaded = MatchRepository(database);
      await reloaded.load();

      final loaded = reloaded.getOngoing().single;
      expect(loaded.totalPausedSeconds, 60);
      expect(loaded.pausedAt!.isUtc, isFalse);
      expect(loaded.pausedAt!.isAtSameMomentAs(match.pausedAt!), isTrue);
    });

    test('loads timestamps as local', () async {
      final match = _playingMatch('playing');

      await repository.save(match);
      final reloaded = MatchRepository(database);
      await reloaded.load();

      final loaded = reloaded.getOngoing().single;
      expect(loaded.startedAt!.isUtc, isFalse);
      expect(loaded.startedAt!.isAtSameMomentAs(match.startedAt!), isTrue);
    });

    test('updates an existing match and preserves createdAt', () async {
      final match = _playingMatch('playing');
      await repository.save(match);
      final first = await database.select(database.matches).getSingle();

      final updated = match.copyWith(
        sides: [makeSide('0', score: 7), makeSide('1')],
      );
      await repository.save(updated);
      final second = await database.select(database.matches).getSingle();

      expect(second.createdAt, first.createdAt);
      expect(repository.getOngoing().single.sides.first.score, 7);
    });
  });

  group('queries', () {
    test('returns ongoing matches newest first', () async {
      await repository.save(_playingMatch('old', startedAt: _base));
      await repository.save(
        _playingMatch('new', startedAt: _base.add(const Duration(days: 2))),
      );
      await repository.save(
        _playingMatch('middle', startedAt: _base.add(const Duration(days: 1))),
      );
      await repository.save(_finishedMatch('finished', _base));
      await repository.save(makeMatch().copyWith(id: 'created'));

      expect(
        repository.getOngoing().map((match) => match.id),
        ['new', 'middle', 'old', 'created'],
      );
    });

    test('returns finished matches newest first', () async {
      await repository.save(_finishedMatch('old', _base));
      await repository.save(
        _finishedMatch('new', _base.add(const Duration(days: 2))),
      );
      await repository.save(
        _finishedMatch('middle', _base.add(const Duration(days: 1))),
      );

      expect(
        repository.getFinished().map((match) => match.id),
        ['new', 'middle', 'old'],
      );
    });

    test('getFinished limits after sorting', () async {
      await repository.save(_finishedMatch('old', _base));
      await repository.save(
        _finishedMatch('new', _base.add(const Duration(days: 1))),
      );

      expect(
        repository.getFinished(limit: 1).map((match) => match.id),
        ['new'],
      );
    });

    test('getFinished with a zero limit is empty', () async {
      await repository.save(_finishedMatch('finished', _base));

      expect(repository.getFinished(limit: 0), isEmpty);
    });

    test('getFinished rejects a negative limit', () async {
      expect(
        () => repository.getFinished(limit: -1),
        throwsAssertionError,
      );
    });
  });

  group('delete', () {
    test('removes a match', () async {
      final match = _playingMatch('playing');
      await repository.save(match);

      await repository.delete(match.id);

      expect(repository.getOngoing(), isEmpty);
      final reloaded = MatchRepository(database);
      await reloaded.load();
      expect(reloaded.getOngoing(), isEmpty);
    });

    test('ignores an unknown id', () async {
      await repository.delete('missing');

      expect(repository.getOngoing(), isEmpty);
    });
  });
}
