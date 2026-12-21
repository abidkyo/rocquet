import 'package:flutter_test/flutter_test.dart';
import 'package:rocquet/domain/models/match.dart';
import 'package:rocquet/features/match/match_notifier.dart';
import 'package:rocquet/features/match/match_persistence.dart';

import '../../helpers/factories.dart';
import '../../helpers/fake_repositories.dart';

void main() {
  late MatchNotifier notifier;
  late FakeMatchRepository repository;
  late int changes;
  late List<String> errors;
  late MatchPersistence persistence;

  void create() {
    notifier = MatchNotifier(makeMatch());
    repository = FakeMatchRepository();
    changes = 0;
    errors = [];
    persistence = MatchPersistence(
      notifier: notifier,
      repository: repository,
      onChanged: () => changes++,
      onError: errors.add,
      retryDelay: Duration.zero,
    );
  }

  setUp(() async {
    create();
    await Future<void>.delayed(Duration.zero);
  });

  tearDown(() async {
    await persistence.dispose();
    notifier.dispose();
  });

  test('saves the created match on open', () async {
    await persistence.dispose();

    expect(repository.saves, hasLength(1));
    expect(repository.saves.single.status, MatchStatus.created);
    expect(repository.saves.single.startedAt, isNull);
    expect(repository.deletes, isEmpty);
    expect(changes, 1);
  });

  test('saves when play starts', () async {
    notifier.selectStartingSide(0);
    await persistence.dispose();

    expect(repository.saves, hasLength(2));
    expect(repository.saves.last.status, MatchStatus.playing);
    expect(changes, 2);
  });

  test('coalesces rapid changes into the final state', () async {
    notifier
      ..selectStartingSide(0)
      ..scoreRack(0)
      ..scoreRack(0);
    await persistence.dispose();

    expect(repository.saves, hasLength(2));
    expect(repository.saves.last.sides.first.score, 2);
    expect(changes, 2);
  });

  test('saves a finished match', () async {
    notifier.selectStartingSide(0);
    for (var i = 0; i < 10; i++) {
      notifier.scoreRack(0);
    }
    await persistence.dispose();

    expect(repository.saves.last.status, MatchStatus.finished);
    expect(changes, 2);
  });

  test('keeps the created match when the start is undone', () async {
    notifier
      ..selectStartingSide(0)
      ..undo();
    await persistence.dispose();

    expect(repository.deletes, isEmpty);
    expect(repository.saves, hasLength(2));
    expect(repository.saves.last.status, MatchStatus.created);
    expect(repository.saves.last.startedAt, isNull);
    expect(changes, 2);
  });

  test('discard deletes instead of saving queued changes', () async {
    notifier.selectStartingSide(0);
    await persistence.discard();

    expect(repository.deletes, ['match-1']);
    expect(repository.saves, hasLength(1));
    expect(repository.saves.single.status, MatchStatus.created);
    expect(changes, 2);
  });

  test('discard blocks later saves', () async {
    notifier.selectStartingSide(0);
    await persistence.discard();

    notifier.scoreRack(0);
    await persistence.dispose();

    expect(repository.saves, hasLength(1));
    expect(repository.saves.single.status, MatchStatus.created);
    expect(repository.deletes, ['match-1']);
    expect(changes, 2);
  });

  test('retries a failed save before giving up', () async {
    repository.failSaves = 2;

    notifier.selectStartingSide(0);
    await persistence.dispose();

    expect(repository.saves, hasLength(2));
    expect(repository.saves.last.status, MatchStatus.playing);
    expect(errors, isEmpty);
    expect(changes, 2);
  });

  test('reports a save failure after all attempts', () async {
    repository.failSaves = 3;

    notifier.selectStartingSide(0);
    await persistence.dispose();

    expect(repository.saves, hasLength(1));
    expect(repository.saves.single.status, MatchStatus.created);
    expect(errors, ['Could not save match progress.']);
    expect(changes, 1);
  });

  test('reports a discard failure', () async {
    repository.failDeletes = 3;

    notifier.selectStartingSide(0);
    await persistence.discard();

    expect(repository.deletes, isEmpty);
    expect(errors, ['Could not discard match.']);
    expect(changes, 1);
  });
}
