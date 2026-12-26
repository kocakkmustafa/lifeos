// L2-092: the search index over the record store. While an area is off
// nothing of it comes out: no id, no word, no count; turning it off removes
// its documents, turning it on builds them again. Owner separation, account
// switch, erasure and restore each throw the old index away first.
import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' hide isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/search/search_fold.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:sqlite3/sqlite3.dart' as sql;

const _h = SearchSensitive.health;
const _f = SearchSensitive.finance;
const _all = SearchSensitive.all;
const _a = 'acct:a';
const _b = 'acct:b';

late AppDatabase db;
late SearchIndex index;

Future<void> put(
  String id,
  String kind,
  Map<String, Object?> payload, {
  String owner = _a,
  int version = 2,
  int revision = 1,
  int recordedAt = 1,
  bool deleted = false,
}) => db
    .into(db.records)
    .insertOnConflictUpdate(
      RecordsCompanion.insert(
        id: id,
        ownerRef: Value(owner),
        sourceRef: 'new/$id',
        kind: kind,
        kindVersion: version,
        occurredAt: 0,
        recordedAt: recordedAt,
        localDay: '2026-12-20',
        utcOffsetMinutes: 180,
        source: 'test',
        revision: Value(revision),
        deleted: Value(deleted),
        payload: jsonEncode(payload),
      ),
    );

Future<List<String>> find(
  String text, {
  String owner = _a,
  int areas = _all,
  SearchTextMode mode = SearchTextMode.free,
}) => index.search(
  SearchQuery(text: text, mode: mode),
  owner: owner,
  enabledMask: areas,
);

Future<void> seed() async {
  await put('pharmacy', 'movement', {
    'amountMinor': 4500,
    'currency': 'TRY',
    'direction': 'out',
    'category': 'Eczane',
    'note': 'Işıkgöl için ilaç',
  });
  await put('pressure', 'measurement', {
    'metric': 'tansiyon',
    'unit': 'mmHg',
    'value': 120,
  });
  await put('physics', 'event', {'title': 'Fizik dersi', 'courseId': 'c1'});
  await put('visit', 'event', {'title': 'Işıkgöl ile kahve'});
}

/// [word], in any spelling, appears in no document of [index] right now.
void expectNoWord(String word) {
  for (final body in index.debugBodies()) {
    expect(searchFold(body), isNot(contains(searchFold(word))));
  }
}

void main() {
  setUp(() async {
    BackupLifecycle.debugResetForTesting();
    db = AppDatabase.forTesting(NativeDatabase.memory());
    index = SearchIndex(DatabaseSearchRecordSource(db));
    await seed();
  });

  tearDown(() async {
    index.dispose();
    await db.close();
  });

  group('areas', () {
    test('with every area on each record is found by its words', () async {
      expect(await find('eczane'), ['pharmacy']);
      expect(await find('ilaç'), ['pharmacy']);
      expect(await find('tansiyon 120'), ['pressure']);
      expect(await find('fizik'), ['physics']);
      expect(await find('kahve'), ['visit']);
    });

    test('a hit carries its parts, found and opened', () async {
      final found = await index.find(
        const SearchQuery(text: 'tansiyon'),
        owner: _a,
        enabledMask: _all,
      );
      const parts = [
        (field: 'metric', value: 'tansiyon'),
        (field: 'unit', value: 'mmHg'),
        (field: 'value', value: '120'),
      ];
      expect(found.single.parts, parts);
      final opened = await index.open(
        'pressure',
        owner: _a,
        enabledMask: _all,
      );
      expect(opened!.parts, parts);
    });

    test('Işıkgöl is found with ışıkgöl, ISIKGOL and isikgol', () async {
      for (final q in ['ışıkgöl', 'IŞIKGÖL', 'isikgol', 'ISIKGOL', 'Işıkgöl']) {
        expect((await find(q))..sort(), ['pharmacy', 'visit'], reason: q);
      }
      expect(await find('ış', mode: SearchTextMode.prefix), hasLength(2));
    });

    test('an area that is off gives no id, no word and no count', () async {
      expect(await find('eczane', areas: _h), isEmpty);
      // Nothing of a hidden record is held: no document to count, no word
      // to suggest or show.
      expect(index.debugDocumentCount, 2);
      expectNoWord('eczane');
      expectNoWord('ilaç');
      expectNoWord('ışıkgöl');
      expect(await find('tansiyon', areas: _f), isEmpty);
      // The money record is in its own area, without its typed words.
      expect(index.debugDocumentCount, 2);
      expectNoWord('tansiyon');
      expectNoWord('eczane');
      expectNoWord('ilaç');
      expectNoWord('ışıkgöl');
      expect(await find('fizik', areas: _f), ['physics']);
    });

    test('the default (nothing answered, mask 0) shows only what is in no '
        'sensitive area', () async {
      expect(await find('eczane', areas: 0), isEmpty);
      expect(await find('tansiyon', areas: 0), isEmpty);
      expect(await find('ışıkgöl', areas: 0), isEmpty);
      expect(await find('fizik', areas: 0), ['physics']);
      expect(index.debugBodies(), ['Fizik dersi']);
    });

    test('free text and unclear records need every area', () async {
      expect(await find('ilaç', areas: _f), isEmpty);
      // The category is a name the person typed: free text too. The money
      // record itself is found in its own area by what was chosen, without
      // the name.
      expect(await find('eczane', areas: _f), isEmpty);
      expect(await find('try', areas: _f), ['pharmacy']);
      expectNoWord('ışıkgöl');
      // A movement with only chosen values and numbers is finance alone.
      await put('salary', 'movement', {
        'amount': 1200,
        'currency': 'EUR',
        'direction': 'in',
      });
      expect(await find('eur 1200', areas: _f), ['salary']);
      expectNoWord('eczane');
      expect(await find('kahve', areas: _h | _f), isEmpty);
      expectNoWord('ilaç');
      expectNoWord('kahve');
    });

    test(
      'turning an area off removes its documents, on builds them again',
      () async {
        expect(await find('eczane'), ['pharmacy']);
        expect(index.debugDocumentCount, 4);
        expect(await find('fizik', areas: _h), ['physics']);
        expect(index.debugDocumentCount, 2);
        expectNoWord('eczane');
        expectNoWord('ilaç');
        expect(await find('eczane'), ['pharmacy']);
        expect(index.debugDocumentCount, 4);
      },
    );

    test('a document of an off area that slipped in still does not come '
        'out: every plan excludes the off bits', () async {
      late sql.Database held;
      final guarded = SearchIndex(
        DatabaseSearchRecordSource(db),
        open: () => held = sql.sqlite3.openInMemory(),
      );
      addTearDown(guarded.dispose);
      final query = const SearchQuery(text: 'fizik');
      expect(await guarded.search(query, owner: _a, enabledMask: _h), [
        'physics',
      ]);
      held.execute(
        "INSERT INTO search_docs (ref, kind, sensitive, owner, day, body, "
        "folded) VALUES ('leak', 'movement', $_f, '$_a', 20261220, "
        "'fizik', 'fizik')",
      );
      expect(await guarded.search(query, owner: _a, enabledMask: _h), [
        'physics',
      ]);
      expect(
        await guarded.search(query, owner: _a, enabledMask: _h | _f),
        isNot(contains('leak')),
        reason: 'a change of the areas rebuilds from the records',
      );
    });
  });

  group('owners', () {
    setUp(() async {
      await put('b-run', 'event', {
        'title': 'Fizik sınavı',
        'courseId': 'c2',
      }, owner: _b);
      await put('unclaimed', 'event', {
        'title': 'Fizik eski',
        'courseId': 'c3',
      }, owner: '');
    });

    test('an owner finds only their own records', () async {
      expect(await find('fizik'), ['physics']);
      expect(await find('fizik', owner: _b), ['b-run']);
      expect(await find('eczane', owner: _b), isEmpty);
    });

    test(
      'the index holds one owner only; the other owner has no document',
      () async {
        await find('fizik');
        expectNoWord('sınavı');
        await find('fizik', owner: _b);
        expect(index.debugBodies(), ['Fizik sınavı']);
        expectNoWord('eczane');
      },
    );

    test('an unclaimed record is never found', () async {
      expect(await find('eski'), isEmpty);
      expect(await find('eski', owner: _b), isEmpty);
    });

    test('an empty owner is refused before anything is read', () async {
      // An error of the plan comes in the Future, never as a throw.
      final result = find('fizik', owner: '');
      await expectLater(result, throwsA(isA<SearchPlanException>()));
      await expectLater(
        index.search(
          const SearchQuery(text: '"'),
          owner: _a,
          enabledMask: _all,
        ),
        throwsA(isA<SearchPlanException>()),
      );
    });

    test(
      'an account switch throws the old owner\'s index away first',
      () async {
        await find('eczane');
        expect(index.debugDocumentCount, 4);
        final revision = BackupLifecycle.revision;
        // The scope change is what raises the revision; an empty wipe raises
        // it the same way and drains like a switch.
        addTearDown(() => ScopeService.setCurrentUserId(null));
        ScopeService.setCurrentUserId('someone-else');
        expect(BackupLifecycle.revision, greaterThan(revision));
        // Dropped at once, not only at the next search.
        expect(index.debugKey, isNull);
        expect(index.debugDocumentCount, 0);
        expect(await find('eczane', owner: _b), isEmpty);
        expect(index.debugBodies(), ['Fizik sınavı']);
        // The same owner after a switch is read again, not taken from before.
        ScopeService.setCurrentUserId(null);
        expect(index.debugKey, isNull);
        expect(await find('eczane'), ['pharmacy']);
      },
    );
  });

  group('changes of the records', () {
    test('a deleted record leaves the index', () async {
      expect(await find('tansiyon'), ['pressure']);
      await put(
        'pressure',
        'measurement',
        {'metric': 'tansiyon', 'unit': 'mmHg', 'value': 120},
        revision: 2,
        deleted: true,
      );
      expect(await find('tansiyon'), isEmpty);
      expectNoWord('tansiyon');
    });

    test('a changed record is found by its new words only', () async {
      expect(await find('fizik'), ['physics']);
      await put('physics', 'event', {
        'title': 'Kimya dersi',
        'courseId': 'c1',
      }, revision: 2);
      expect(await find('fizik'), isEmpty);
      expect(await find('kimya'), ['physics']);
    });

    test('a record removed for good leaves the index', () async {
      expect(await find('fizik'), ['physics']);
      await (db.delete(db.records)..where((r) => r.id.equals('physics'))).go();
      expect(await find('fizik'), isEmpty);
    });

    test('a payload changed in place with the same revision and time is '
        'seen', () async {
      expect(await find('fizik'), ['physics']);
      await db.customStatement(
        "UPDATE records SET payload = ? WHERE id = 'physics'",
        [
          jsonEncode({'title': 'Kimya dersi', 'courseId': 'c1'}),
        ],
      );
      expect(await find('fizik'), isEmpty);
      expect(await find('kimya'), ['physics']);
    });

    test('a hard delete plus an insert of an older row is seen', () async {
      expect(await find('fizik'), ['physics']);
      await (db.delete(db.records)..where((r) => r.id.equals('physics'))).go();
      await put('older', 'event', {
        'title': 'Tarih dersi',
        'courseId': 'c2',
      }, recordedAt: 0);
      expect(await find('fizik'), isEmpty);
      expect(await find('tarih'), ['older']);
    });

    test('every write drift reports on the records raises the stamp', () async {
      final source = DatabaseSearchRecordSource(db);
      addTearDown(source.close);
      final before = await source.stampOf(_a);
      await db.customUpdate(
        'UPDATE records SET recorded_at = recorded_at WHERE 0',
        updates: {db.records},
      );
      await pumpEventQueue();
      expect(await source.stampOf(_a), isNot(before));
    });
  });

  group('erasure and restore', () {
    test('deleting the account drops the index before the files go', () async {
      PrivateDataResources.register(index);
      addTearDown(() => PrivateDataResources.unregister(index));
      expect(await find('eczane'), ['pharmacy']);
      await PrivateDataResources.closeAll();
      expect(index.debugDocumentCount, 0);
      expect(index.debugKey, isNull);
      await db.delete(db.records).go();
      expect(await find('eczane'), isEmpty);
      expect(await find('fizik', areas: 0), isEmpty);
    });

    test('a search while the device is being wiped returns nothing', () async {
      expect(await find('eczane'), ['pharmacy']);
      final gate = Completer<void>();
      final wipe = BackupLifecycle.wipe(() => gate.future);
      expect(await find('eczane'), isEmpty);
      expect(index.debugDocumentCount, 0);
      gate.complete();
      await wipe;
    });

    test('a restore from a backup is read from the restored records', () async {
      PrivateDataResources.register(index);
      addTearDown(() => PrivateDataResources.unregister(index));
      expect(await find('fizik'), ['physics']);
      // A restore closes and invalidates every private resource, then the
      // records are those of the backup.
      await PrivateDataResources.closeAll();
      await db.delete(db.records).go();
      await put('restored', 'event', {'title': 'Tarih', 'courseId': 'c9'});
      PrivateDataResources.invalidateAll();
      await PrivateDataResources.reopenAll();
      expect(await find('fizik'), isEmpty);
      expect(await find('tarih'), ['restored']);
      expectNoWord('eczane');
    });

    test('a restore that keeps the same count and revisions is still seen '
        'through the invalidation', () async {
      expect(await find('fizik'), ['physics']);
      index.invalidatePrivateState();
      expect(index.debugKey, isNull);
      expect(index.debugDocumentCount, 0);
    });

    test('a search that started before a drop returns nothing', () async {
      final source = _SlowSource(DatabaseSearchRecordSource(db));
      final slow = SearchIndex(source);
      addTearDown(slow.dispose);
      final pending = slow.search(
        const SearchQuery(text: 'eczane'),
        owner: _a,
        enabledMask: _all,
      );
      await source.reading.future;
      slow.drop();
      source.release.complete();
      expect(await pending, isEmpty);
      expect(slow.debugDocumentCount, 0);
    });

    test(
      'a failed build leaves no index behind and the next search works',
      () async {
        final broken = SearchIndex(_ThrowingOnceSource(db));
        addTearDown(broken.dispose);
        Future<List<String>> look() => broken.search(
          const SearchQuery(text: 'eczane'),
          owner: _a,
          enabledMask: _all,
        );
        await expectLater(look(), throwsA(isA<SearchIndexFailure>()));
        expect(broken.debugKey, isNull);
        expect(broken.debugDocumentCount, 0);
        expect(await look(), ['pharmacy']);
      },
    );

    test('a failed build closes what it opened and says nothing of the '
        'records', () async {
      final opened = <sql.Database>[];
      final failing = SearchIndex(
        DatabaseSearchRecordSource(db),
        open: () {
          final d = sql.sqlite3.openInMemory();
          if (opened.isEmpty) d.execute('PRAGMA query_only = ON');
          opened.add(d);
          return d;
        },
      );
      addTearDown(failing.dispose);
      Future<List<String>> look() => failing.search(
        const SearchQuery(text: 'eczane'),
        owner: _a,
        enabledMask: _all,
      );
      final error = await look().then<Object?>(
        (_) => null,
        onError: (Object e) => e,
      );
      expect(error, isA<SearchIndexFailure>());
      expect('$error', isNot(contains('Eczane')));
      expect(() => opened.first.execute('SELECT 1'), throwsA(anything));
      expect(failing.debugKey, isNull);
      expect(await look(), ['pharmacy']);
    });

    test('a search queued behind another is of the past after an account '
        'switch', () async {
      final source = _SlowSource(DatabaseSearchRecordSource(db));
      final slow = SearchIndex(source);
      addTearDown(slow.dispose);
      addTearDown(() => ScopeService.setCurrentUserId(null));
      Future<List<String>> look() => slow.search(
        const SearchQuery(text: 'eczane'),
        owner: _a,
        enabledMask: _all,
      );
      final first = look();
      await source.reading.future;
      final queued = look();
      ScopeService.setCurrentUserId('someone-else');
      source.release.complete();
      expect(await first, isEmpty);
      expect(await queued, isEmpty);
      expect(slow.debugKey, isNull);
      expect(slow.debugDocumentCount, 0);
    });

    test('a disposed index answers nothing and builds nothing', () async {
      final gone = SearchIndex(DatabaseSearchRecordSource(db));
      gone.dispose();
      expect(
        await gone.search(
          const SearchQuery(text: 'eczane'),
          owner: _a,
          enabledMask: _all,
        ),
        isEmpty,
      );
      expect(gone.debugKey, isNull);
    });

    test('only the active owner is answered', () async {
      var active = _b;
      final guarded = SearchIndex(
        DatabaseSearchRecordSource(db),
        activeOwner: () => active,
      );
      addTearDown(guarded.dispose);
      const q = SearchQuery(text: 'eczane');
      expect(await guarded.search(q, owner: _a, enabledMask: _all), isEmpty);
      expect(guarded.debugKey, isNull);
      active = _a;
      expect(await guarded.search(q, owner: _a, enabledMask: _all), [
        'pharmacy',
      ]);
    });

    test('the stored areas win over the asked ones, also for a queued '
        'search', () async {
      var stored = _all;
      final guarded = SearchIndex(
        DatabaseSearchRecordSource(db),
        storedAreas: () async => stored,
      );
      addTearDown(guarded.dispose);
      const q = SearchQuery(text: 'tansiyon');
      expect(await guarded.search(q, owner: _a, enabledMask: _all), [
        'pressure',
      ]);
      // Turned off straight in storage, the caller still asks for all.
      stored = _f;
      expect(await guarded.search(q, owner: _a, enabledMask: _all), isEmpty);
      expect(guarded.debugBodies().join(' '), isNot(contains('tansiyon')));
    });

    test('a source closed in between gives nothing, not an error', () async {
      final source = _SlowSource(DatabaseSearchRecordSource(db), fail: true);
      final slow = SearchIndex(source);
      addTearDown(slow.dispose);
      final pending = slow.search(
        const SearchQuery(text: 'eczane'),
        owner: _a,
        enabledMask: _all,
      );
      await source.reading.future;
      slow.drop();
      source.release.complete();
      expect(await pending, isEmpty);
    });

    for (final slowStamp in [true, false]) {
      final step = slowStamp ? 'the stamp' : 'the records';
      test(
        'an account switch while $step is read: nothing comes out',
        () async {
          final source = _SlowSource(
            DatabaseSearchRecordSource(db),
            slowStamp: slowStamp,
          );
          final slow = SearchIndex(source);
          addTearDown(slow.dispose);
          addTearDown(() => ScopeService.setCurrentUserId(null));
          final pending = slow.search(
            const SearchQuery(text: 'eczane'),
            owner: _a,
            enabledMask: _all,
          );
          await source.reading.future;
          ScopeService.setCurrentUserId('someone-else');
          source.release.complete();
          expect(await pending, isEmpty);
          expect(slow.debugDocumentCount, 0);
          expect(slow.debugKey, isNull);
        },
      );

      test('a wipe while $step is read: nothing comes out', () async {
        final source = _SlowSource(
          DatabaseSearchRecordSource(db),
          slowStamp: slowStamp,
        );
        final slow = SearchIndex(source);
        addTearDown(slow.dispose);
        final pending = slow.search(
          const SearchQuery(text: 'eczane'),
          owner: _a,
          enabledMask: _all,
        );
        await source.reading.future;
        final gate = Completer<void>();
        final wipe = BackupLifecycle.wipe(() => gate.future);
        source.release.complete();
        expect(await pending, isEmpty);
        expect(slow.debugDocumentCount, 0);
        gate.complete();
        await wipe;
      });
    }

    test(
      'a drop while the stamp is read: that search returns nothing',
      () async {
        final source = _SlowSource(
          DatabaseSearchRecordSource(db),
          slowStamp: true,
        );
        final slow = SearchIndex(source);
        addTearDown(slow.dispose);
        final pending = slow.search(
          const SearchQuery(text: 'eczane'),
          owner: _a,
          enabledMask: _all,
        );
        await source.reading.future;
        slow.drop();
        source.release.complete();
        expect(await pending, isEmpty);
        expect(slow.debugDocumentCount, 0);
      },
    );

    test(
      'a change of the data lifetime rebuilds also for the same owner',
      () async {
        final source = _CountingSource(db);
        final counted = SearchIndex(source);
        addTearDown(counted.dispose);
        Future<List<String>> look() => counted.search(
          const SearchQuery(text: 'fizik'),
          owner: _a,
          enabledMask: _all,
        );
        await look();
        await look();
        expect(source.reads, 1, reason: 'nothing changed, nothing rebuilt');
        await BackupLifecycle.wipe(() async {});
        await look();
        expect(source.reads, 2);
        // An account switch there and back between two searches: same owner
        // string, but what was read before belongs to another lifetime.
        addTearDown(() => ScopeService.setCurrentUserId(null));
        ScopeService.setCurrentUserId('someone-else');
        ScopeService.setCurrentUserId(null);
        await look();
        expect(source.reads, 3);
      },
    );
  });

  test('records of another owner handed to the index are left out', () async {
    await put('b-only', 'event', {
      'title': 'Fizik B',
      'courseId': 'c2',
    }, owner: _b);
    final source = _CountingSource(db);
    final leaky = SearchIndex(source);
    addTearDown(leaky.dispose);
    expect(
      await leaky.search(
        const SearchQuery(text: 'fizik'),
        owner: _a,
        enabledMask: _all,
      ),
      ['physics'],
    );
    expect(leaky.debugBodies(), isNot(contains('Fizik B')));
  });
}

class _SlowSource implements SearchRecordSource {
  _SlowSource(this._inner, {this.slowStamp = false, this.fail = false});
  final SearchRecordSource _inner;
  final bool slowStamp;

  /// Throws after the hold, like a database closed in between.
  final bool fail;
  final reading = Completer<void>();
  final release = Completer<void>();

  Future<void> _hold() async {
    reading.complete();
    await release.future;
  }

  @override
  Future<List<RecordRow>> recordsOf(String owner) async {
    if (!slowStamp) await _hold();
    if (fail) throw StateError('closed');
    return _inner.recordsOf(owner);
  }

  @override
  Future<String> stampOf(String owner) async {
    if (slowStamp) await _hold();
    return _inner.stampOf(owner);
  }
}

/// Counts the builds, and hands out every owner's records when asked for
/// one: the index must still keep only the asked owner's.
class _CountingSource implements SearchRecordSource {
  _CountingSource(this._db) : _stamps = DatabaseSearchRecordSource(_db);
  final AppDatabase _db;
  final DatabaseSearchRecordSource _stamps;
  int reads = 0;

  @override
  Future<List<RecordRow>> recordsOf(String owner) {
    reads++;
    return _db.select(_db.records).get();
  }

  @override
  Future<String> stampOf(String owner) => _stamps.stampOf(owner);
}

/// Fails the first read of the records, then reads them.
class _ThrowingOnceSource implements SearchRecordSource {
  _ThrowingOnceSource(AppDatabase db) : _inner = DatabaseSearchRecordSource(db);
  final DatabaseSearchRecordSource _inner;
  var _failed = false;

  @override
  Future<List<RecordRow>> recordsOf(String owner) {
    if (_failed) return _inner.recordsOf(owner);
    _failed = true;
    return Future.error(StateError('read failed'));
  }

  @override
  Future<String> stampOf(String owner) => _inner.stampOf(owner);
}
