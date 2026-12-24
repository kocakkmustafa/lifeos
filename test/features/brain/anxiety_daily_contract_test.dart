import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/features/brain/brain_providers.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/brain_store.dart';
import 'package:lifeos/features/brain/data/drift_brain_repository.dart';
import 'package:lifeos/features/brain/data/drift_semantic_index.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/mood_brain_controller.dart';

// Real production controller/session/SQLite, synthetic owner, default no-model
// path. The only override supplies storage owned and closed by this fixture.
String _key(DateTime day) =>
    '${day.year}-${day.month.toString().padLeft(2, '0')}-'
    '${day.day.toString().padLeft(2, '0')}';

class _Fixture {
  _Fixture(this.db, this.repo, this.store, this.container);
  final BrainDatabase db;
  final DriftBrainRepository repo;
  final BrainStore store;
  final ProviderContainer container;

  static _Fixture open() {
    final db = BrainDatabase(NativeDatabase.memory());
    final repo = DriftBrainRepository(db);
    final store = BrainStore(
      repository: repo,
      index: DriftSemanticIndex(db),
      erase: db.eraseAll,
      // Cells are seeded raw (unstamped): a single-account device after upgrade.
      legacyClaimant: (_) => 'acct:synthetic-anxiety-contract-owner',
    );
    final container = ProviderContainer(
      overrides: [brainStoreProvider.overrideWithValue(store)],
    );
    return _Fixture(db, repo, store, container);
  }

  MoodBrainController get controller =>
      container.read(moodBrainControllerProvider);

  Future<void> close() async {
    container.dispose();
    try {
      await store.close().timeout(const Duration(seconds: 8));
    } finally {
      await db.close().timeout(const Duration(seconds: 8));
    }
  }
}

Future<void> _withFixture(Future<void> Function(_Fixture) body) async {
  ScopeService.setCurrentUserId('synthetic-anxiety-contract-owner');
  final fixture = _Fixture.open();
  try {
    await body(fixture);
  } finally {
    try {
      await fixture.close();
    } finally {
      ScopeService.setCurrentUserId(null);
    }
  }
}

Cell _measurement(
  String id,
  DateTime instant,
  Object? value, {
  DateTime? recordedAt,
  LifeDomain domain = LifeDomain.health,
}) => Cell(
  id: id,
  family: CellFamily.measurement,
  domain: domain,
  kind: 'anxiety',
  label: 'synthetic raw anxiety',
  occurredAt: instant,
  recordedAt: recordedAt ?? instant,
  provenance: Provenance.userStated,
  data: {'value': value},
);

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final day = DateTime(2026, 10, 5);

  test(
    'legacy/untouched check-in creates no anxiety or fabricated default',
    () => _withFixture((f) async {
      await f.controller.submit(MoodEntry(mood: 4, energy: 3, date: day));
      expect(await f.repo.cellCount(), 2);
      expect(await f.repo.cellById('anxiety:${_key(day)}'), isNull);
      expect((await f.controller.entryFor(day))!.anxiety, isNull);
      expect((await f.controller.history()).single.anxiety, isNull);
    }),
  );

  for (final value in [1, 10]) {
    test(
      'raw boundary $value persists and reads unchanged on 1..10 scale',
      () => _withFixture((f) async {
        final instant = DateTime(day.year, day.month, day.day, 15, 42);
        await f.controller.submit(
          MoodEntry(
            mood: 4,
            energy: 3,
            anxiety: value,
            date: instant,
            note: 'synthetic journal',
            gratitude: 'synthetic gratitude',
          ),
        );
        final cell = (await f.repo.cellById('anxiety:${_key(day)}'))!;
        expect(cell.family, CellFamily.measurement);
        expect(cell.domain, LifeDomain.health);
        expect(cell.kind, 'anxiety');
        expect(cell.provenance, Provenance.userStated);
        expect(cell.confidence, 1);
        expect(cell.data['value'], value);
        expect(cell.data['value'], isA<int>());
        expect(cell.data['source'], 'mood_checkin');
        expect(cell.occurredAt.isAtSameMomentAs(instant), isTrue);
        expect(
          (await f.repo.cellById('energy:${_key(day)}'))!.data['value'],
          3,
        );
        expect(
          (await f.repo.cellById('mood:${_key(day)}'))!.data['note'],
          'synthetic journal',
        );
        expect((await f.controller.entryFor(day))!.anxiety, value);
        expect((await f.controller.history()).single.anxiety, value);
        expect(await f.repo.cellCount(), 3);
      }),
    );
  }

  test(
    'invalid submitted range is rejected before any old cell is changed',
    () => _withFixture((f) async {
      for (final invalid in [-1, 0, 11, 100]) {
        await expectLater(
          f.controller.submit(
            MoodEntry(mood: 1, energy: 1, anxiety: invalid, date: day),
          ),
          throwsArgumentError,
        );
        expect(await f.repo.cellCount(), 0);
      }
      await f.controller.submit(
        MoodEntry(
          mood: 4,
          energy: 3,
          anxiety: 7,
          date: day,
          note: 'synthetic kept',
        ),
      );
      final old = await f.repo.queryCells();
      await expectLater(
        f.controller.submit(
          MoodEntry(
            mood: 1,
            energy: 1,
            anxiety: 0,
            date: day,
            note: 'must not replace',
          ),
        ),
        throwsArgumentError,
      );
      final current = await f.repo.queryCells();
      expect(current.map((c) => c.id), old.map((c) => c.id));
      for (var i = 0; i < old.length; i++) {
        expect(current[i].data, old[i].data);
        expect(current[i].recordedAt, old[i].recordedAt);
      }
    }),
  );

  test(
    'null and quick/import mood writes preserve an existing raw anxiety',
    () => _withFixture((f) async {
      await f.controller.submit(
        MoodEntry(
          mood: 4,
          energy: 3,
          anxiety: 10,
          date: day,
          note: 'synthetic kept note',
          gratitude: 'synthetic kept gratitude',
        ),
      );
      final old = (await f.repo.cellById('anxiety:${_key(day)}'))!;
      await f.controller.submit(MoodEntry(mood: 3, energy: 4, date: day));
      await f.controller.submitMoodOnly(
        5,
        day,
        note: 'synthetic imported note',
      );
      final current = (await f.repo.cellById('anxiety:${_key(day)}'))!;
      expect(current.data, old.data);
      expect(current.occurredAt, old.occurredAt);
      expect(current.recordedAt, old.recordedAt);
      final entry = (await f.controller.entryFor(day))!;
      expect(entry.anxiety, 10);
      expect(entry.mood, 5);
      expect(entry.energy, 4);
      expect(entry.note, 'synthetic imported note');
      expect(entry.gratitude, 'synthetic kept gratitude');
      expect(await f.repo.cellCount(), 3);
    }),
  );

  test(
    'correction upserts one daily ID and updates today/history raw value',
    () => _withFixture((f) async {
      await f.controller.submit(
        MoodEntry(
          mood: 4,
          energy: 3,
          anxiety: 10,
          date: DateTime(day.year, day.month, day.day, 10),
        ),
      );
      await f.controller.submit(
        MoodEntry(
          mood: 4,
          energy: 3,
          anxiety: 1,
          date: DateTime(day.year, day.month, day.day, 11),
        ),
      );
      expect(await f.repo.cellCount(), 3);
      expect(
        (await f.repo.queryCells(kind: 'anxiety')).single.id,
        'anxiety:${_key(day)}',
      );
      expect((await f.controller.entryFor(day))!.anxiety, 1);
      expect((await f.controller.history()).single.anxiety, 1);
    }),
  );

  test(
    'invalid persisted values are absent instead of clamped/defaulted',
    () => _withFixture((f) async {
      await f.controller.submitMoodOnly(4, day);
      for (final raw in <Object?>[null, '5', 0, 11, -1, 3.5]) {
        await f.repo.upsertCell(_measurement('anxiety:${_key(day)}', day, raw));
        expect(
          (await f.controller.entryFor(day))!.anxiety,
          isNull,
          reason: 'Invalid persisted value: $raw',
        );
        expect((await f.controller.history()).single.anxiety, isNull);
      }
      await f.repo.upsertCell(_measurement('anxiety:${_key(day)}', day, 7.0));
      expect((await f.controller.entryFor(day))!.anxiety, 7);
    }),
  );

  test(
    'distinct same-local-day IDs select latest instant, not recorded order',
    () => _withFixture((f) async {
      await f.controller.submitMoodOnly(4, day);
      final early = DateTime(day.year, day.month, day.day, 0, 10);
      final late = DateTime(day.year, day.month, day.day, 23, 50);
      // Distinct IDs: no same-ID overwrite can satisfy the latest read rule.
      await f.repo.upsertCell(
        _measurement('synthetic-late', late.toUtc(), 9, recordedAt: early),
      );
      await f.repo.upsertCell(
        _measurement(
          'synthetic-early',
          early.toUtc(),
          2,
          recordedAt: DateTime(day.year, day.month, day.day + 1, 12),
        ),
      );
      expect((await f.repo.queryCells(kind: 'anxiety')).length, 2);
      expect((await f.controller.entryFor(day))!.anxiety, 9);
      final history = await f.controller.history();
      expect(history.single.anxiety, 9);
      expect(history.single.date.isUtc, isFalse);
      expect(_key(history.single.date), _key(day));
    }),
  );

  test(
    'newer invalid observation does not revive an older valid value',
    () => _withFixture((f) async {
      await f.controller.submitMoodOnly(4, day);
      await f.repo.upsertCell(_measurement('synthetic-old', day, 6));
      await f.repo.upsertCell(
        _measurement(
          'synthetic-new',
          DateTime(day.year, day.month, day.day, 12),
          11,
        ),
      );
      expect((await f.controller.entryFor(day))!.anxiety, isNull);
      expect((await f.controller.history()).single.anxiety, isNull);
    }),
  );

  test(
    'equal instants use recorded time then stable ID for deterministic reads',
    () => _withFixture((f) async {
      final newer = DateTime(day.year, day.month, day.day, 1);
      await f.repo.upsertCell(_measurement('synthetic-z', day, 9));
      await f.repo.upsertCell(
        _measurement('synthetic-b', day, 5, recordedAt: newer),
      );
      await f.repo.upsertCell(
        _measurement('synthetic-a', day, 2, recordedAt: newer),
      );
      expect((await f.controller.entryFor(day))!.anxiety, 5);
      expect((await f.controller.history()).single.anxiety, 5);
    }),
  );

  test(
    'UTC representation writes anxiety under its current-device local day',
    () => _withFixture((f) async {
      final local = DateTime(day.year, day.month, day.day, 0, 5);
      await f.controller.submit(
        MoodEntry(mood: 4, energy: 3, anxiety: 6, date: local.toUtc()),
      );
      final cell = (await f.repo.cellById('anxiety:${_key(day)}'))!;
      expect(cell.occurredAt.isAtSameMomentAs(local), isTrue);
      expect((await f.controller.entryFor(day))!.anxiety, 6);
      // Existing mood/energy retain the caller's calendar components. This
      // new metric does not revise that already accepted writer contract.
      expect(await f.repo.cellById('mood:${_key(local.toUtc())}'), isNotNull);
      expect(await f.repo.cellById('energy:${_key(local.toUtc())}'), isNotNull);
    }),
  );

  for (final transition in [
    DateTime(2026, 3, 8),
    DateTime(2026, 11, 1),
    DateTime(2026, 3, 29),
    DateTime(2026, 10, 25),
  ]) {
    test(
      'calendar range excludes next midnight on ${_key(transition)}',
      () => _withFixture((f) async {
        final start = DateTime(
          transition.year,
          transition.month,
          transition.day,
        );
        final end = DateTime(
          transition.year,
          transition.month,
          transition.day,
          23,
          59,
          59,
          999,
        );
        final next = DateTime(
          transition.year,
          transition.month,
          transition.day + 1,
        );
        await f.repo.upsertCell(
          _measurement('synthetic-start', start.toUtc(), 2),
        );
        await f.repo.upsertCell(_measurement('synthetic-end', end.toUtc(), 10));
        await f.repo.upsertCell(
          _measurement('synthetic-next', next.toUtc(), 1),
        );
        expect((await f.controller.entryFor(start))!.anxiety, 10);
        expect((await f.controller.entryFor(next))!.anxiety, 1);
        final history = await f.controller.history();
        expect(history.map((e) => _key(e.date)), [_key(next), _key(start)]);
        expect(history.map((e) => e.anxiety), [1, 10]);
      }),
    );
  }

  test(
    'anxiety-only history has no invented mood; adjacent days stay separate',
    () => _withFixture((f) async {
      final previous = DateTime(day.year, day.month, day.day - 1, 23, 59);
      final today = DateTime(day.year, day.month, day.day, 0, 1);
      final next = DateTime(day.year, day.month, day.day + 1);
      await f.repo.upsertCell(
        _measurement('synthetic-previous', previous.toUtc(), 2),
      );
      await f.repo.upsertCell(
        _measurement('synthetic-today', today.toUtc(), 8),
      );
      await f.repo.upsertCell(
        _measurement('synthetic-invalid-next', next.toUtc(), 0),
      );
      await f.repo.upsertCell(
        _measurement(
          'synthetic-foreign-domain',
          DateTime(day.year, day.month, day.day, 23),
          10,
          domain: LifeDomain.finance,
        ),
      );
      final current = (await f.controller.entryFor(day))!;
      expect(current.anxiety, 8);
      expect(current.mood, 0);
      expect(current.energy, 0);
      expect(await f.controller.entryFor(next), isNull);
      final history = await f.controller.history();
      expect(history.map((e) => e.anxiety), [8, 2]);
      expect(history.every((e) => e.mood == 0 && e.energy == 0), isTrue);
      expect(history.map((e) => _key(e.date)), [_key(day), _key(previous)]);
    }),
  );

  test(
    'privacy erase removes anxiety and revokes captured old controller',
    () => _withFixture((f) async {
      final captured = f.controller;
      final session = f.container.read(brainSessionProvider);
      await captured.submit(
        MoodEntry(mood: 4, energy: 3, anxiety: 8, date: day),
      );
      await f.container.read(brainSessionProvider.notifier).erase();
      expect(session.isCurrent, isFalse);
      expect(await f.repo.cellCount(), 0);
      await expectLater(
        captured.submit(MoodEntry(mood: 4, energy: 3, anxiety: 9, date: day)),
        throwsA(isA<BrainOperationCancelled>()),
      );
      expect(await f.repo.cellCount(), 0);
      expect(await f.controller.entryFor(day), isNull);
      expect(await f.controller.history(), isEmpty);
      await f.controller.submit(
        MoodEntry(mood: 3, energy: 2, anxiety: 1, date: day),
      );
      expect((await f.controller.entryFor(day))!.anxiety, 1);
      expect(await f.repo.cellCount(), 3);
    }),
  );
}
