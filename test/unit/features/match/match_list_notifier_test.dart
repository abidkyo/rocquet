import 'package:flutter_test/flutter_test.dart';
import 'package:rocquet/domain/models/match.dart';
import 'package:rocquet/features/match/match_list_notifier.dart';

import '../../helpers/factories.dart';
import '../../helpers/fake_repositories.dart';

void main() {
  Match playingMatch() => makeMatch().copyWith(
    id: 'playing',
    status: MatchStatus.playing,
    startedAt: DateTime(2026),
    currentSideIndex: 0,
  );

  Match finishedMatch() => makeMatch().copyWith(
    id: 'finished',
    status: MatchStatus.finished,
    startedAt: DateTime(2026),
    endedAt: DateTime(2026, 1, 2),
    winnerIndex: 0,
  );

  Match createdMatch() => makeMatch().copyWith(id: 'created');

  test('delegates unfinished and finished queries', () {
    final playing = playingMatch();
    final created = createdMatch();
    final finished = finishedMatch();
    final notifier = MatchListNotifier(
      FakeMatchRepository(matches: [playing, created, finished]),
    );
    addTearDown(notifier.dispose);

    expect(notifier.getPlaying(), [playing, created]);
    expect(notifier.getFinished(), [finished]);
    expect(notifier.getFinished(limit: 0), isEmpty);
  });

  test('refresh notifies listeners', () {
    final notifier = MatchListNotifier(FakeMatchRepository());
    addTearDown(notifier.dispose);
    var notifyCount = 0;
    notifier
      ..addListener(() => notifyCount++)
      ..refresh();

    expect(notifyCount, 1);
  });
}
