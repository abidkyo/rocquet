import 'package:clock/clock.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:rocquet/domain/enums/match_mode.dart';
import 'package:rocquet/domain/models/match.dart';
import 'package:rocquet/shared/widgets/match_card.dart';

import '../../unit/helpers/factories.dart';

// ---------------------------------------------------------------------------

final DateTime _now = DateTime(2026, 11, 9);

Widget _host(
  Match match, {
  VoidCallback? onTap,
  double width = 360,
}) {
  return MaterialApp(
    home: Scaffold(
      body: Center(
        child: SizedBox(
          width: width,
          child: MatchCard(match: match, onTap: onTap),
        ),
      ),
    ),
  );
}

Match _playingMatch() {
  return makeMatch().copyWith(
    status: MatchStatus.playing,
    sides: [makeSide('0', score: 6), makeSide('1', score: 4)],
    startedAt: _now,
    currentSideIndex: 0,
  );
}

Match _finishedMatch({DateTime? endedAt}) {
  final end = endedAt ?? _now;

  return makeMatch().copyWith(
    status: MatchStatus.finished,
    sides: [makeSide('0', score: 10), makeSide('1', score: 7)],
    startedAt: end.subtract(const Duration(hours: 2)),
    endedAt: end,
    currentSideIndex: 0,
    winnerIndex: 0,
  );
}

Match _threePlayerMatch() {
  return Match.create(
    id: 'three-player',
    config: makeConfig(matchMode: MatchMode.threePlayer),
    sides: [makeSide('a'), makeSide('b'), makeSide('c')],
  ).copyWith(
    status: MatchStatus.finished,
    sides: [
      makeSide('a', score: 3),
      makeSide('b', score: 2),
      makeSide('c', score: 1),
    ],
    startedAt: _now.subtract(const Duration(hours: 2)),
    endedAt: _now,
    winnerIndex: 0,
  );
}

Icon _circle(WidgetTester tester) {
  return tester.widgetList<Icon>(find.byIcon(Icons.circle)).first;
}

Element _context(WidgetTester tester) {
  return tester.element(find.byType(MatchCard));
}

// ---------------------------------------------------------------------------

void main() {
  group('rendering', () {
    testWidgets('renders format and date', (
      tester,
    ) async {
      await withClock(Clock.fixed(_now), () async {
        await tester.pumpWidget(_host(_playingMatch()));
      });

      expect(find.text('8 Ball · Singles'), findsOneWidget);
      expect(find.text('Today'), findsOneWidget);
    });

    testWidgets('renders every side for singles', (tester) async {
      await tester.pumpWidget(_host(_playingMatch()));

      expect(find.text('Player-0'), findsOneWidget);
      expect(find.text('Player-1'), findsOneWidget);
      expect(find.text('6'), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
    });

    testWidgets('renders every side for three players', (tester) async {
      await tester.pumpWidget(_host(_threePlayerMatch()));

      expect(find.text('Player-a'), findsOneWidget);
      expect(find.text('Player-b'), findsOneWidget);
      expect(find.text('Player-c'), findsOneWidget);
      expect(find.text('3'), findsOneWidget);
      expect(find.text('2'), findsOneWidget);
      expect(find.text('1'), findsOneWidget);
    });
  });

  group('playing', () {
    testWidgets('shows the continue button', (
      tester,
    ) async {
      await tester.pumpWidget(_host(_playingMatch()));

      expect(find.byType(FilledButton), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);
    });

    testWidgets('shows the circle icon with primary color', (tester) async {
      await tester.pumpWidget(_host(_playingMatch()));

      final color = _circle(tester).color!;
      final ctx = _context(tester);

      expect(color, Theme.of(ctx).colorScheme.primary);
    });
  });

  group('finished', () {
    testWidgets('shows the winner icon', (tester) async {
      await tester.pumpWidget(_host(_finishedMatch()));

      expect(find.byIcon(Icons.emoji_events), findsOneWidget);
      expect(find.text('Continue'), findsNothing);
      expect(find.byIcon(Icons.circle), findsNothing);
    });

    testWidgets('winner icon has a state label', (tester) async {
      final handle = tester.ensureSemantics();

      await tester.pumpWidget(_host(_finishedMatch()));

      expect(
        tester.getSemantics(find.byIcon(Icons.emoji_events)).label,
        contains('Winner'),
      );

      handle.dispose();
    });
  });

  group('created', () {
    testWidgets('shows not started and continue button', (tester) async {
      await tester.pumpWidget(_host(makeMatch()));

      expect(find.text('Not started'), findsOneWidget);
      expect(find.byType(FilledButton), findsOneWidget);
      expect(find.text('Continue'), findsOneWidget);
    });

    testWidgets('show circle icon with onSurfaceVariant color', (tester) async {
      await tester.pumpWidget(_host(makeMatch()));

      final color = _circle(tester).color!;
      final ctx = _context(tester);

      expect(color, Theme.of(ctx).colorScheme.onSurfaceVariant);
    });
  });

  group('interactions', () {
    testWidgets('tap on card fires onTap', (tester) async {
      var calls = 0;
      await tester.pumpWidget(_host(_finishedMatch(), onTap: () => calls++));

      await tester.tap(find.byType(MatchCard));
      await tester.pump();

      expect(calls, 1);
    });

    testWidgets('continue action fires onTap', (tester) async {
      var calls = 0;
      await tester.pumpWidget(_host(_playingMatch(), onTap: () => calls++));

      await tester.tap(find.text('Continue'));
      await tester.pump();

      expect(calls, 1);
    });
  });

  group('dates', () {
    testWidgets('formats relative and absolute dates', (tester) async {
      await withClock(Clock.fixed(_now), () async {
        await tester.pumpWidget(_host(_finishedMatch(endedAt: _now)));
        expect(find.text('Today'), findsOneWidget);

        await tester.pumpWidget(
          _host(
            _finishedMatch(
              endedAt: _now.subtract(const Duration(days: 1)),
            ),
          ),
        );
        expect(find.text('Yesterday'), findsOneWidget);

        await tester.pumpWidget(
          _host(
            _finishedMatch(
              endedAt: _now.subtract(const Duration(days: 3)),
            ),
          ),
        );
        expect(find.text('3 days ago'), findsOneWidget);

        await tester.pumpWidget(
          _host(
            _finishedMatch(
              endedAt: _now.subtract(const Duration(days: 10)),
            ),
          ),
        );
        expect(find.text('30 Oct 2026'), findsOneWidget);
      });
    });
  });

  group('alignment', () {
    testWidgets('scores and date share the card right edge', (tester) async {
      await withClock(Clock.fixed(_now), () async {
        await tester.pumpWidget(_host(_finishedMatch()));
      });

      final dateRight = tester.getTopRight(find.text('Today')).dx;
      final tenRight = tester.getTopRight(find.text('10')).dx;
      final sevenRight = tester.getTopRight(find.text('7')).dx;

      expect(tenRight, moreOrLessEquals(sevenRight));
      expect(tenRight, moreOrLessEquals(dateRight));
    });
  });

  group('dynamic type', () {
    testWidgets('card does not overflow at 2x text scale', (tester) async {
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(
        tester.platformDispatcher.clearTextScaleFactorTestValue,
      );

      await tester.pumpWidget(
        _host(_threePlayerMatch(), width: 320),
      );

      expect(tester.takeException(), isNull);
    });
  });
}
