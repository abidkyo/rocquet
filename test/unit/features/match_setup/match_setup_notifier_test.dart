import 'package:flutter_test/flutter_test.dart';
import 'package:rocquet/core/constants/match_limits.dart';
import 'package:rocquet/domain/enums/break_format.dart';
import 'package:rocquet/domain/enums/game_type.dart';
import 'package:rocquet/domain/enums/match_mode.dart';
import 'package:rocquet/domain/models/match.dart';
import 'package:rocquet/domain/models/match_side.dart';
import 'package:rocquet/features/match_setup/match_setup_notifier.dart';

import '../../helpers/factories.dart';

void main() {
  late MatchSetupNotifier notifier;

  setUp(() {
    notifier = MatchSetupNotifier();
  });

  tearDown(() {
    notifier.dispose();
  });

  group('initial state', () {
    test('has default settings', () {
      expect(notifier.gameType, GameType.eightBall);
      expect(notifier.breakFormat, BreakFormat.winnerBreak);
      expect(notifier.raceTo, 5);
      expect(notifier.innings, 25);
    });

    test('defaults to singles', () {
      expect(notifier.mode, MatchMode.singles);
      expect(notifier.players.length, 2);
      expect(notifier.players[0].length, 1);
      expect(notifier.players[1].length, 1);
    });

    test('players grid matches mode shape (singles)', () {
      expect(notifier.players.length, 2);
      expect(notifier.players[0].length, 1);
      expect(notifier.players[1].length, 1);
      expect(notifier.players.expand((s) => s).every((p) => p == null), isTrue);
    });

    test('players grid matches mode shape (doubles)', () {
      notifier.mode = MatchMode.doubles;
      expect(notifier.players.length, 2);
      expect(notifier.players[0].length, 2);
      expect(notifier.players[1].length, 2);
    });

    test('players grid matches mode shape (threePlayer)', () {
      notifier.mode = MatchMode.threePlayer;
      expect(notifier.players.length, 3);
      expect(notifier.players[0].length, 1);
      expect(notifier.players[1].length, 1);
      expect(notifier.players[2].length, 1);
    });
  });

  group('initial state from match', () {
    test('copies settings and players from the match', () {
      final match = makeMatch(
        config: makeConfig(
          matchMode: MatchMode.doubles,
          gameType: GameType.straightPool,
          raceTo: 42,
          inningsLimit: 30,
        ),
        sides: [
          MatchSide(players: [makePlayer('p1'), makePlayer('p2')]),
          MatchSide(players: [makePlayer('p3'), makePlayer('p4')]),
        ],
      );

      final fromMatch = MatchSetupNotifier(match: match);
      addTearDown(fromMatch.dispose);

      expect(fromMatch.mode, MatchMode.doubles);
      expect(fromMatch.gameType, GameType.straightPool);
      expect(fromMatch.breakFormat, BreakFormat.alternateBreak);
      expect(fromMatch.raceTo, 42);
      expect(fromMatch.innings, 30);
      expect(fromMatch.players.length, 2);
      expect(fromMatch.players[0].map((p) => p?.id), ['p1', 'p2']);
      expect(fromMatch.players[1].map((p) => p?.id), ['p3', 'p4']);
      expect(fromMatch.validatePlayers(), isNull);
    });

    test('builds a new match with the prefilled setup', () {
      final match = makeMatch(
        config: makeConfig(
          matchMode: MatchMode.doubles,
          gameType: GameType.straightPool,
          raceTo: 42,
          inningsLimit: 30,
        ),
        sides: [
          MatchSide(players: [makePlayer('p1'), makePlayer('p2')]),
          MatchSide(players: [makePlayer('p3'), makePlayer('p4')]),
        ],
      );

      final fromMatch = MatchSetupNotifier(match: match);
      addTearDown(fromMatch.dispose);
      final built = fromMatch.buildMatch();

      expect(built.id, isNot(match.id));
      expect(built.config, match.config);
      expect(
        built.sides.map((side) => side.players).toList(),
        match.sides.map((side) => side.players).toList(),
      );
    });
  });

  group('setters', () {
    test('gameType updates and notifies', () {
      var notified = false;
      notifier
        ..addListener(() => notified = true)
        ..gameType = GameType.nineBall;

      expect(notifier.gameType, GameType.nineBall);
      expect(notified, isTrue);
    });

    test('gameType with same value does not notify', () {
      var notified = false;
      notifier
        ..addListener(() => notified = true)
        ..gameType = GameType.eightBall;

      expect(notified, isFalse);
    });

    test('gameType straightPool notifies once when forcing breakFormat', () {
      var notifyCount = 0;
      notifier
        ..breakFormat = BreakFormat.winnerBreak
        ..addListener(() => notifyCount++)
        ..gameType = GameType.straightPool;

      expect(notifyCount, 1);
    });

    test('gameType straightPool forces alternateBreak', () {
      notifier
        ..breakFormat = BreakFormat.winnerBreak
        ..gameType = GameType.straightPool;

      expect(notifier.gameType, GameType.straightPool);
      expect(notifier.breakFormat, BreakFormat.alternateBreak);
    });

    test(
      'switching away from straightPool leaves breakFormat as alternate',
      () {
        notifier
          ..gameType = GameType.straightPool
          ..gameType = GameType.eightBall;

        expect(notifier.breakFormat, BreakFormat.alternateBreak);
      },
    );

    test('breakFormat updates and notifies', () {
      var notified = false;
      notifier
        ..addListener(() => notified = true)
        ..breakFormat = BreakFormat.alternateBreak;

      expect(notifier.breakFormat, BreakFormat.alternateBreak);
      expect(notified, isTrue);
    });

    test('raceTo updates and notifies', () {
      var notified = false;
      notifier
        ..addListener(() => notified = true)
        ..raceTo = 7;

      expect(notifier.raceTo, 7);
      expect(notified, isTrue);
    });

    test('raceTo clamps to minimum', () {
      notifier.raceTo = MatchLimits.minRaceTo - 1;
      expect(notifier.raceTo, MatchLimits.minRaceTo);
    });

    test('raceTo clamps to maximum', () {
      notifier.raceTo = MatchLimits.maxRaceTo + 1;
      expect(notifier.raceTo, MatchLimits.maxRaceTo);
    });

    test('raceTo with same value does not notify', () {
      var notified = false;
      notifier
        ..addListener(() => notified = true)
        ..raceTo = 5;

      expect(notified, isFalse);
    });

    test('gameType straightPool sets raceTo to 75', () {
      notifier
        ..raceTo = 20
        ..gameType = GameType.straightPool;

      expect(notifier.raceTo, 75);
    });

    test('switching back to straightPool resets raceTo to 75 again', () {
      notifier
        ..gameType = GameType.straightPool
        ..raceTo = 100
        ..gameType = GameType.eightBall
        ..gameType = GameType.straightPool;

      expect(notifier.raceTo, 75);
    });

    test('switching away from straightPool resets raceTo to 5', () {
      notifier
        ..gameType = GameType.straightPool
        ..gameType = GameType.eightBall;

      expect(notifier.raceTo, 5);
    });

    test('switching between non-straightPool games preserves raceTo', () {
      notifier
        ..raceTo = 7
        ..gameType = GameType.nineBall
        ..gameType = GameType.tenBall;

      expect(notifier.raceTo, 7);
    });

    test('innings updates and notifies', () {
      var notified = false;
      notifier
        ..addListener(() => notified = true)
        ..innings = 50;

      expect(notifier.innings, 50);
      expect(notified, isTrue);
    });

    test('innings clamps to minimum', () {
      notifier.innings = MatchLimits.minInnings - 1;
      expect(notifier.innings, MatchLimits.minInnings);
    });

    test('innings clamps to maximum', () {
      notifier.innings = MatchLimits.maxInnings + 1;
      expect(notifier.innings, MatchLimits.maxInnings);
    });

    test('innings with same value does not notify', () {
      var notified = false;
      notifier
        ..addListener(() => notified = true)
        ..innings = 25;

      expect(notified, isFalse);
    });

    test('innings persists across gameType switches', () {
      notifier
        ..innings = 75
        ..gameType = GameType.straightPool
        ..gameType = GameType.eightBall;

      expect(notifier.innings, 75);
    });
  });

  group('mode', () {
    test('updates and notifies', () {
      var notified = false;
      notifier
        ..addListener(() => notified = true)
        ..mode = MatchMode.doubles;

      expect(notifier.mode, MatchMode.doubles);
      expect(notifier.players.length, 2);
      expect(notifier.players[0].length, 2);
      expect(notifier.players[1].length, 2);
      expect(notified, isTrue);
    });

    test('same mode does not notify', () {
      var notified = false;
      notifier
        ..addListener(() => notified = true)
        ..mode = MatchMode.singles;

      expect(notified, isFalse);
    });

    test('growing to doubles preserves existing players', () {
      notifier
        ..mode = MatchMode.doubles
        ..setPlayer(0, 0, makePlayer('p1'))
        ..setPlayer(1, 0, makePlayer('p2'));

      expect(notifier.players[0][0]?.id, 'p1');
      expect(notifier.players[1][0]?.id, 'p2');
      expect(notifier.players[0][1], isNull);
      expect(notifier.players[1][1], isNull);
    });

    test('threePlayer to doubles keeps overlapping slots', () {
      notifier
        ..mode = MatchMode.threePlayer
        ..setPlayer(0, 0, makePlayer('p1'))
        ..setPlayer(1, 0, makePlayer('p2'))
        ..setPlayer(2, 0, makePlayer('p3'))
        ..mode = MatchMode.doubles;

      expect(notifier.players[0][0]?.id, 'p1');
      expect(notifier.players[1][0]?.id, 'p2');
      expect(notifier.players[0][1], isNull);
      expect(notifier.players[1][1], isNull);
    });

    test('shrinking to singles drops removed players', () {
      notifier
        ..mode = MatchMode.threePlayer
        ..setPlayer(0, 0, makePlayer('p1'))
        ..setPlayer(1, 0, makePlayer('p2'))
        ..setPlayer(2, 0, makePlayer('p3'))
        ..mode = MatchMode.singles;

      expect(notifier.players.length, 2);
      expect(notifier.players[0][0]?.id, 'p1');
      expect(notifier.players[1][0]?.id, 'p2');
    });

    test('doubles to singles drops second slots', () {
      notifier
        ..mode = MatchMode.doubles
        ..setPlayer(0, 1, makePlayer('p1'))
        ..setPlayer(1, 1, makePlayer('p2'))
        ..mode = MatchMode.singles;

      expect(notifier.players[0][0], isNull);
      expect(notifier.players[1][0], isNull);
    });

    test('buildMatch uses the selected mode and grid', () {
      notifier
        ..mode = MatchMode.doubles
        ..setPlayer(0, 0, makePlayer('p1'))
        ..setPlayer(0, 1, makePlayer('p2'))
        ..setPlayer(1, 0, makePlayer('p3'))
        ..setPlayer(1, 1, makePlayer('p4'));

      final m = notifier.buildMatch();

      expect(m.config.matchMode, MatchMode.doubles);
      expect(m.sides.length, 2);
      expect(m.sides.every((s) => s.players.length == 2), isTrue);
      expect(m.scores, [0, 0]);
    });
  });

  group('setPlayer', () {
    test('assigns the correct slot and notifies', () {
      var notified = false;
      notifier
        ..addListener(() => notified = true)
        ..setPlayer(1, 0, makePlayer('p1'));

      expect(notifier.players[1][0]?.id, 'p1');
      expect(notified, isTrue);
    });

    test('overwrites an existing player in the same slot', () {
      var notified = false;
      notifier
        ..setPlayer(0, 0, makePlayer('p1'))
        ..addListener(() => notified = true)
        ..setPlayer(0, 0, makePlayer('p2'));

      expect(notifier.players[0][0]?.id, 'p2');
      expect(notified, isTrue);
    });

    test('ignores out-of-range side index without notifying', () {
      var notified = false;
      notifier
        ..addListener(() => notified = true)
        ..setPlayer(5, 0, makePlayer('p1'));

      expect(notifier.players.expand((s) => s).every((p) => p == null), isTrue);
      expect(notified, isFalse);
    });

    test('ignores out-of-range slot index without notifying', () {
      var notified = false;
      notifier
        ..addListener(() => notified = true)
        ..setPlayer(0, 5, makePlayer('p1'));

      expect(notifier.players.expand((s) => s).every((p) => p == null), isTrue);
      expect(notified, isFalse);
    });
  });

  group('clearPlayer', () {
    test('clears the specified slot and notifies', () {
      var notified = false;
      notifier
        ..setPlayer(0, 0, makePlayer('p1'))
        ..addListener(() => notified = true)
        ..clearPlayer(0, 0);

      expect(notifier.players[0][0], isNull);
      expect(notified, isTrue);
    });

    test('ignores out-of-range indexes without notifying', () {
      var notified = false;
      notifier
        ..setPlayer(0, 0, makePlayer('p1'))
        ..addListener(() => notified = true)
        ..clearPlayer(9, 9);

      expect(notifier.players[0][0]?.id, 'p1');
      expect(notified, isFalse);
    });

    test('ignores out-of-range slot with a valid side index', () {
      var notified = false;
      notifier
        ..setPlayer(0, 0, makePlayer('p1'))
        ..addListener(() => notified = true)
        ..clearPlayer(0, 9);

      expect(notifier.players[0][0]?.id, 'p1');
      expect(notified, isFalse);
    });

    test('ignores out-of-range side with a valid slot index', () {
      var notified = false;
      notifier
        ..setPlayer(0, 0, makePlayer('p1'))
        ..addListener(() => notified = true)
        ..clearPlayer(9, 0);

      expect(notifier.players[0][0]?.id, 'p1');
      expect(notified, isFalse);
    });
  });

  group('validatePlayers', () {
    test('returns null when all slots are filled with distinct players', () {
      notifier
        ..setPlayer(0, 0, makePlayer('p1'))
        ..setPlayer(1, 0, makePlayer('p2'));

      expect(notifier.validatePlayers(), isNull);
    });

    test('valid doubles setup returns null', () {
      notifier
        ..mode = MatchMode.doubles
        ..setPlayer(0, 0, makePlayer('p1'))
        ..setPlayer(0, 1, makePlayer('p2'))
        ..setPlayer(1, 0, makePlayer('p3'))
        ..setPlayer(1, 1, makePlayer('p4'));

      expect(notifier.validatePlayers(), isNull);
    });

    test('returns incomplete message when a slot is empty', () {
      notifier.setPlayer(0, 0, makePlayer('p1'));

      expect(
        notifier.validatePlayers(),
        'Players incomplete, please fill all player slots.',
      );
    });

    test('returns duplicate message when the same player appears twice', () {
      notifier
        ..setPlayer(0, 0, makePlayer('p1'))
        ..setPlayer(1, 0, makePlayer('p1'));

      expect(
        notifier.validatePlayers(),
        'Duplicate players detected, please pick different players.',
      );
    });

    test('detects duplicates in doubles mode', () {
      notifier
        ..mode = MatchMode.doubles
        ..setPlayer(0, 0, makePlayer('p1'))
        ..setPlayer(0, 1, makePlayer('p2'))
        ..setPlayer(1, 0, makePlayer('p1'))
        ..setPlayer(1, 1, makePlayer('p3'));

      expect(
        notifier.validatePlayers(),
        'Duplicate players detected, please pick different players.',
      );
    });

    test('detects duplicates in threePlayer mode', () {
      notifier
        ..mode = MatchMode.threePlayer
        ..setPlayer(0, 0, makePlayer('p1'))
        ..setPlayer(1, 0, makePlayer('p2'))
        ..setPlayer(2, 0, makePlayer('p1'));

      expect(
        notifier.validatePlayers(),
        'Duplicate players detected, please pick different players.',
      );
    });

    test('incomplete takes priority over duplicate', () {
      notifier
        ..mode = MatchMode.doubles
        ..setPlayer(0, 0, makePlayer('p1'))
        ..setPlayer(0, 1, makePlayer('p1')) // duplicate within side 0
        ..setPlayer(1, 0, makePlayer('p2'));
      // side 1 slot 1 left empty

      expect(
        notifier.validatePlayers(),
        'Players incomplete, please fill all player slots.',
      );
    });
  });

  group('buildMatch', () {
    test('throws StateError when validation fails', () {
      notifier.setPlayer(0, 0, makePlayer('p1'));

      expect(notifier.buildMatch, throwsStateError);
    });

    test('throws StateError on duplicate players', () {
      notifier
        ..setPlayer(0, 0, makePlayer('p1'))
        ..setPlayer(1, 0, makePlayer('p1'));

      expect(notifier.buildMatch, throwsStateError);
    });

    test(
      'produces a Match with status created and no breaker, times, or winner',
      () {
        notifier
          ..setPlayer(0, 0, makePlayer('p1'))
          ..setPlayer(1, 0, makePlayer('p2'));

        final m = notifier.buildMatch();

        expect(m.status, MatchStatus.created);
        expect(m.startedAt, isNull);
        expect(m.currentSideIndex, isNull);
        expect(m.winnerIndex, isNull);
      },
    );

    test('produces a Match with a unique id in each call', () {
      notifier
        ..setPlayer(0, 0, makePlayer('p1'))
        ..setPlayer(1, 0, makePlayer('p2'));

      final a = notifier.buildMatch();
      final b = notifier.buildMatch();

      expect(a.id == b.id, isFalse);
    });

    test('produces a Match with the right config', () {
      notifier
        ..gameType = GameType.eightBall
        ..breakFormat = BreakFormat.winnerBreak
        ..raceTo = 7
        ..setPlayer(0, 0, makePlayer('p1'))
        ..setPlayer(1, 0, makePlayer('p2'));

      final m = notifier.buildMatch();

      expect(m.config.matchMode, MatchMode.singles);
      expect(m.config.gameType, GameType.eightBall);
      expect(m.config.inningsLimit, 0);
      expect(m.config.raceTo, 7);
      expect(m.config.breakFormat, BreakFormat.winnerBreak);
    });

    test('produces a nine ball config with zero innings', () {
      notifier
        ..gameType = GameType.nineBall
        ..breakFormat = BreakFormat.alternateBreak
        ..raceTo = 7
        ..setPlayer(0, 0, makePlayer('p1'))
        ..setPlayer(1, 0, makePlayer('p2'));

      final m = notifier.buildMatch();

      expect(m.config.matchMode, MatchMode.singles);
      expect(m.config.gameType, GameType.nineBall);
      expect(m.config.inningsLimit, 0);
      expect(m.config.raceTo, 7);
      expect(m.config.breakFormat, BreakFormat.alternateBreak);
    });

    test('produces a straight pool config with innings set', () {
      notifier
        ..gameType = GameType.straightPool
        ..innings = 50
        ..raceTo = 100
        ..setPlayer(0, 0, makePlayer('p1'))
        ..setPlayer(1, 0, makePlayer('p2'));

      final m = notifier.buildMatch();

      expect(m.config.matchMode, MatchMode.singles);
      expect(m.config.gameType, GameType.straightPool);
      expect(m.config.inningsLimit, 50);
      expect(m.config.raceTo, 100);
      expect(m.config.breakFormat, BreakFormat.alternateBreak);
    });

    test('produces two sides for singles', () {
      notifier
        ..setPlayer(0, 0, makePlayer('p1'))
        ..setPlayer(1, 0, makePlayer('p2'));

      final m = notifier.buildMatch();

      expect(m.sides.length, 2);
      expect(m.sides.every((s) => s.players.length == 1), isTrue);
    });

    test('produces two sides of two players in slot order', () {
      notifier
        ..mode = MatchMode.doubles
        ..setPlayer(0, 0, makePlayer('p1'))
        ..setPlayer(0, 1, makePlayer('p2'))
        ..setPlayer(1, 0, makePlayer('p3'))
        ..setPlayer(1, 1, makePlayer('p4'));

      final m = notifier.buildMatch();

      expect(m.sides.length, 2);
      expect(m.sides.every((s) => s.players.length == 2), isTrue);
      expect(m.sides[0].players.map((p) => p.id), ['p1', 'p2']);
      expect(m.sides[1].players.map((p) => p.id), ['p3', 'p4']);
    });

    test('produces three sides for threePlayer mode', () {
      notifier
        ..mode = MatchMode.threePlayer
        ..setPlayer(0, 0, makePlayer('p1'))
        ..setPlayer(1, 0, makePlayer('p2'))
        ..setPlayer(2, 0, makePlayer('p3'));

      final m = notifier.buildMatch();

      expect(m.sides.length, 3);
      expect(m.sides.every((s) => s.players.length == 1), isTrue);
    });

    test('scores start at zero for singles', () {
      notifier
        ..setPlayer(0, 0, makePlayer('p1'))
        ..setPlayer(1, 0, makePlayer('p2'));

      final m = notifier.buildMatch();

      expect(m.scores, [0, 0]);
    });

    test('scores start at zero for doubles', () {
      notifier
        ..setPlayer(0, 0, makePlayer('p1'))
        ..setPlayer(0, 1, makePlayer('p2'))
        ..setPlayer(1, 0, makePlayer('p3'))
        ..setPlayer(1, 1, makePlayer('p4'));

      final m = notifier.buildMatch();

      expect(m.scores, [0, 0]);
    });

    test('scores start at zero for three players', () {
      notifier
        ..mode = MatchMode.threePlayer
        ..setPlayer(0, 0, makePlayer('p1'))
        ..setPlayer(1, 0, makePlayer('p2'))
        ..setPlayer(2, 0, makePlayer('p3'));

      final m = notifier.buildMatch();

      expect(m.scores, [0, 0, 0]);
    });
  });
}

// ---------------------------------------------------------------------------

extension on Match {
  List<int> get scores => sides.map((s) => s.score).toList();
}
