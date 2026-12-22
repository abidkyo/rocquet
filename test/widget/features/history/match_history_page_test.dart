import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';
import 'package:rocquet/data/repositories/match_repository.dart';
import 'package:rocquet/domain/models/match.dart';
import 'package:rocquet/features/history/match_history_page.dart';
import 'package:rocquet/features/match/match_list_notifier.dart';
import 'package:rocquet/shared/widgets/match_card.dart';

import '../../../unit/helpers/factories.dart';
import '../../../unit/helpers/fake_repositories.dart';

// ---------------------------------------------------------------------------

final DateTime _base = DateTime(2026);

Match _playingMatch() {
  return makeMatch().copyWith(
    id: 'playing',
    status: MatchStatus.playing,
    startedAt: _base,
    currentSideIndex: 0,
  );
}

Match _finishedMatch(int index) {
  return makeMatch().copyWith(
    id: 'finished-$index',
    status: MatchStatus.finished,
    sides: [makeSide('0', score: 10), makeSide('1', score: 5)],
    startedAt: _base.add(Duration(days: index)),
    endedAt: _base.add(Duration(days: index, hours: 1)),
    winnerIndex: 0,
  );
}

Widget _host(MatchRepository repository, {ValueChanged<Match>? onTap}) {
  return MultiProvider(
    providers: [
      Provider<MatchRepository>.value(value: repository),
      ChangeNotifierProvider<MatchListNotifier>(
        create: (ctx) => MatchListNotifier(ctx.read<MatchRepository>()),
      ),
    ],
    child: MaterialApp(
      home: Scaffold(
        body: MatchHistoryPage(
          onOpenMatch: onTap ?? (_) {},
        ),
      ),
    ),
  );
}

// ---------------------------------------------------------------------------

void main() {
  testWidgets('lists only finished matches', (tester) async {
    await tester.pumpWidget(
      _host(
        FakeMatchRepository(
          matches: [_playingMatch(), _finishedMatch(0), _finishedMatch(1)],
        ),
      ),
    );

    expect(find.text('Match History'), findsOneWidget);
    expect(find.byType(MatchCard), findsNWidgets(2));
    expect(find.text('No finished matches'), findsNothing);
  });

  testWidgets('tapping a card fires on tap', (tester) async {
    final calls = <Match>[];
    final match = _finishedMatch(0);

    await tester.pumpWidget(
      _host(
        FakeMatchRepository(matches: [match]),
        onTap: calls.add,
      ),
    );

    await tester.tap(find.byType(MatchCard));
    await tester.pump();

    expect(calls, [match]);
  });

  testWidgets('updates when matches change', (tester) async {
    final repository = FakeMatchRepository();
    await tester.pumpWidget(_host(repository));

    expect(find.byType(MatchCard), findsNothing);

    await repository.save(_finishedMatch(0));
    tester
        .element(find.byType(MatchHistoryPage))
        .read<MatchListNotifier>()
        .refresh();
    await tester.pump();

    expect(find.byType(MatchCard), findsOneWidget);
  });

  testWidgets('shows an empty state without finished matches', (
    tester,
  ) async {
    await tester.pumpWidget(
      _host(FakeMatchRepository(matches: [_playingMatch()])),
    );

    expect(find.text('No finished matches'), findsOneWidget);
    expect(find.byType(MatchCard), findsNothing);
  });
}
