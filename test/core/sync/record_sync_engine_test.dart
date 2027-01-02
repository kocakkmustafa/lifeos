// L2-132: records between phones of one account, over the engine and real
// database files. What two versions become is the pure rules' matter
// (record_conflicts_test.dart); here it is about what the engine keeps for
// them: nothing typed is lost, whatever is cut, late or set back.
// Invented data.
import 'dart:convert';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/sync/sync_error_code.dart';
import 'package:lifeos/domain/write_gate/record_version.dart';

import '../../support/record_phones_fixture.dart';
import '../../support/sync_devices_fixture.dart' show SyncMemoryServer;

const _id = '0a000000-0000-4000-8000-000000000001';
const _id2 = '0b000000-0000-4000-8000-000000000002';
const _day = 86400000;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  TestWidgetsFlutterBinding.ensureInitialized();
  late RecordPhones home;
  late RecordPhone a, b;

  setUp(() async {
    home = RecordPhones();
    await home.start();
    a = home.phone('phone-a');
    b = home.phone('phone-b');
  });
  tearDown(() => home.stop());

  Map<String, Object?> goal(num amount, {String title = 'Trip'}) => {
    'title': title,
    'targetAmount': 9000,
    'currentAmount': amount,
    'currency': 'TRY',
  };

  test('a record goes to the other phone, is changed, deleted and brought '
      'back there', () async {
    await a.add(_id, 'task', {'title': 'water the fern', 'done': false});
    await a.sync();
    expect((await a.line(_id))!.unsent, isFalse);
    await b.sync();
    expect(await b.payload(_id), {'title': 'water the fern', 'done': false});
    expect(await b.shown(), await a.shown());

    await b.edit(_id, {'title': 'water the fern twice'});
    await home.settle();
    expect((await a.payload(_id))['title'], 'water the fern twice');

    await a.delete(_id);
    await home.settle();
    expect(await b.has(_id), isFalse);

    await b.restore(_id);
    await home.settle();
    expect(await a.shown(), await b.shown());
    expect(await a.has(_id), isTrue);
    expect(home.kept, isEmpty, reason: 'nobody was in the way');
  });

  for (final form in ['task', 'finance_goal']) {
    test('$form: brought back on two phones offline, the text written later '
        'counts, whoever comes online first', () async {
      Map<String, Object?> named(String title) =>
          form == 'task' ? {'title': title} : goal(1, title: title);
      await a.add(_id, form, named('one'));
      await home.settle();
      await a.delete(_id);
      await home.settle();
      home.now += 3600000;
      await a.restore(_id);
      await a.edit(_id, {'title': 'earlier'});
      home.now += 3600000;
      await b.restore(_id);
      await b.edit(_id, {'title': 'later'});
      await b.sync();
      home.now += 3600000;
      await home.settle();
      for (final p in [a, b]) {
        expect((await p.payload(_id))['title'], 'later', reason: p.name);
      }
    });
  }

  test('no word and no amount of a record leaves the phone readable', () async {
    await a.add(_id, 'task', {'title': 'plantation'});
    await a.add(_id2, 'finance_goal', goal(713579, title: 'sailing'));
    await home.settle();
    await b.edit(_id2, {'currentAmount': 724680});
    await home.settle();
    // Three letters turn up by chance in sealed text, a word of its own not.
    final currency = RegExp('(?<![A-Za-z0-9+/_-])TRY(?![A-Za-z0-9+/_=-])');
    final plain = jsonEncode(goal(1));
    expect(plain, contains(currency));
    expect(jsonEncode({'sealed': plain}), contains(currency));
    for (final r in home.server.requests) {
      final said = '${r.url} ${r.body}';
      for (final word in ['plantation', 'sailing', '713579', '724680']) {
        expect(said, isNot(contains(word)));
      }
      expect(said, isNot(contains(currency)));
    }
    expect(home.server.rows, hasLength(2));
  });

  test('two amounts stay side by side, two texts give one and keep the '
      'other', () async {
    await a.add(_id, 'finance_goal', goal(100));
    await a.add(_id2, 'task', {'title': 'start'});
    await home.settle();
    await a.edit(_id, {'currentAmount': 150});
    await b.edit(_id, {'currentAmount': 180});
    await a.edit(_id2, {'title': 'from a'});
    home.now += 5000;
    await b.edit(_id2, {'title': 'from b'});
    await home.settle();
    for (final p in [a, b]) {
      final line = (await p.line(_id))!;
      expect(line.open, isTrue);
      expect((await p.payload(_id))['currentAmount'], 100, reason: 'the base');
      expect(line.state, allOf(contains('150'), contains('180')));
      expect((await p.payload(_id2))['title'], 'from b');
    }
    expect(jsonEncode(home.kept), contains('from a'));

    // A later amount of the person settles it everywhere.
    await b.edit(_id, {'currentAmount': 200});
    await home.settle();
    expect((await a.payload(_id))['currentAmount'], 200);
    expect((await a.line(_id))!.open, isFalse);
  });

  group('a clock that is wrong', () {
    for (final wrong in [2 * _day, -2 * _day]) {
      final way = wrong > 0 ? 'ahead' : 'behind';
      test('two days $way: what was seen is settled by who wrote last, not by '
          'the time', () async {
        b.clock = wrong;
        await a.add(_id, 'task', {'title': 'one'});
        await home.settle();
        for (final (p, title) in [(b, 'two'), (a, 'three'), (b, 'four')]) {
          await p.edit(_id, {'title': title});
          await home.settle();
          for (final q in [a, b]) {
            expect((await q.payload(_id))['title'], title, reason: q.name);
          }
        }
        await a.delete(_id);
        await home.settle();
        expect(await b.has(_id), isFalse);
        await b.restore(_id);
        await home.settle();
        expect(await a.has(_id), isTrue);
        expect(home.kept, isEmpty);
      });

      test('two days $way: a change neither saw is kept', () async {
        b.clock = wrong;
        await a.add(_id, 'task', {'title': 'one'});
        await home.settle();
        await a.edit(_id, {'title': 'from a'});
        await b.edit(_id, {'title': 'from b'});
        await home.settle();
        expect(await a.shown(), await b.shown());
        final shown = '${(await a.payload(_id))['title']}';
        final other = shown == 'from a' ? 'from b' : 'from a';
        expect(jsonEncode(home.kept), contains(other));
      });
    }
  });

  group('cut', () {
    test(
      'at every request in turn, before and after the server had it',
      () async {
        for (final how in Cut.values) {
          for (var at = 0; at < 7; at++) {
            final id = '0c0000${how.index}$at-0000-4000-8000-000000000003';
            await a.add(id, 'finance_goal', goal(10, title: 'g$at'));
            await a.add(id.replaceFirst('0c', '0d'), 'task', {
              'title': 't ${how.name} $at',
            });
            await home.settle();
            await b.edit(id, {'currentAmount': 20});
            await b.delete(id.replaceFirst('0c', '0d'));
            await a.edit(id, {'targetAmount': 8000, 'currentAmount': 10});
            await b.sync();
            var n = 0;
            home.server.cut = (r) => n++ == at ? how : null;
            await a.trySync();
            expect(
              [
                for (final l in await a.lines())
                  if (!l.unsent &&
                      l.seen &&
                      l.state.contains('living') &&
                      !home.server.rows.containsKey(l.id))
                    l.id,
              ],
              isEmpty,
              reason: 'nothing counts as sent that the server does not have',
            );
            // A further change before the phone hears what became of the first.
            home.server.cut = null;
            await a.edit(id, {'title': 'g$at again'});
            await home.settle();
            expect(await a.shown(), await b.shown(), reason: '$how $at');
            expect((await a.payload(id))['title'], 'g$at again');
          }
        }
        expect(home.server.rows, hasLength(28));
      },
    );

    test(
      'an own change whose answer was lost is no rival of the next',
      () async {
        await a.add(_id, 'finance_goal', goal(10));
        await home.settle();
        await a.edit(_id, {'currentAmount': 20});
        home.server.cut = (r) => r.method == 'PATCH' ? Cut.answer : null;
        expect(await a.trySync(), isFalse);
        expect((await a.line(_id))!.unsent, isTrue);
        expect((await a.line(_id))!.sent, isNotNull);
        await a.edit(_id, {'currentAmount': 30});
        await home.settle();
        expect((await b.payload(_id))['currentAmount'], 30);
        expect((await b.line(_id))!.open, isFalse, reason: 'nothing to ask');
        expect(home.kept, isEmpty);
      },
    );
  });

  group('a phone that was set back', () {
    test('does not claim to have seen what it has forgotten', () async {
      await a.add(_id, 'finance_goal', goal(10));
      await home.settle();
      final old = await a.copy();
      final name = await a.writesAs();
      await a.edit(_id, {'currentAmount': 20});
      await home.settle();

      await a.goBackTo(old);
      expect((await a.payload(_id))['currentAmount'], 10);
      home.now -= 30000; // and its clock stands before that change
      await a.edit(_id, {'currentAmount': 70});
      home.now += 30000;
      await home.settle();
      expect(await a.writesAs(), isNot(name));
      for (final p in [a, b]) {
        expect(
          (await p.line(_id))!.state,
          allOf(contains('20'), contains('70')),
          reason: 'both stay, the person decides',
        );
        expect((await p.line(_id))!.open, isTrue);
      }
    });

    test(
      'a database copied to another phone writes under its own name',
      () async {
        await a.add(_id, 'finance_goal', goal(10));
        await a.sync();
        final file = await a.copy();
        await b.goBackTo(file);
        await b.edit(_id, {'currentAmount': 20});
        await a.edit(_id, {'currentAmount': 30});
        await home.settle();
        expect(await a.writesAs(), isNot(await b.writesAs()));
        expect((await a.line(_id))!.open, isTrue);
        expect(
          canonicalText(jsonDecode((await a.line(_id))!.state)),
          canonicalText(jsonDecode((await b.line(_id))!.state)),
        );
      },
    );

    test('a file restored during a run: the run stops, the next one reads what '
        'the file lacks', () async {
      await a.add(_id, 'task', {'title': 'one'});
      await home.settle();
      final old = await a.copy();
      await b.edit(_id, {'title': 'two'});
      await b.add(_id2, 'task', {'title': 'new there'});
      await b.sync();
      home.now += 5000;
      await a.edit(_id, {'title': 'mine'});
      // The connection ends right after the request that stores the change.
      home.server.cut = (r) => r.method == 'PATCH' ? Cut.answer : null;
      expect(await a.trySync(), isFalse);
      await a.goBackTo(old);
      await home.settle();
      expect(await a.shown(), await b.shown());
      expect(await a.has(_id2), isTrue);
      final all = jsonEncode([await a.shown(), home.kept]);
      expect(all, allOf(contains('two'), contains('mine')));
    });
  });

  group('the same thing under two ids', () {
    test('the same old record copied on two phones becomes one', () async {
      const source = 'drift/finance_goals/["g1"]';
      await a.add(_id, 'finance_goal', goal(10), source: source);
      await b.add(_id2, 'finance_goal', goal(10), source: source);
      await home.settle();
      expect(await a.shown(), await b.shown());
      expect((await a.shown()).keys, [_id]);
      expect(home.kept, isEmpty);
      // Deleted on one of them, it does not come back from the other.
      await b.delete(_id);
      await home.settle();
      expect(await a.shown(), isEmpty);
    });

    test('one deleted and one changed the copy: the change stands', () async {
      const source = 'drift/finance_goals/["g1"]';
      await a.add(_id2, 'finance_goal', goal(10), source: source);
      await a.delete(_id2);
      await b.add(_id, 'finance_goal', goal(25), source: source);
      await home.settle();
      expect(await a.shown(), await b.shown());
      expect((await a.shown()).keys, [_id]);
    });

    test('a budget of one kind on two phones is one, and a change made to the '
        'id that went goes with it', () async {
      home.forms = {'finance_budget'};
      Map<String, Object?> budget(num limit) => {
        'category': 'food',
        'monthlyLimit': limit,
        'currency': 'TRY',
      };
      await a.add(_id, 'finance_budget', budget(500));
      await b.add(_id2, 'finance_budget', budget(500));
      await b.sync();
      await a.sync();
      expect((await a.shown()).keys, [_id]);
      // The other phone has not heard of it and changes its own.
      await b.edit(_id2, {'monthlyLimit': 650});
      await home.settle();
      expect(await a.shown(), await b.shown());
      expect((await a.shown()).keys, [_id]);
      expect((await a.payload(_id))['monthlyLimit'], 650);
    });
  });

  group('a later look at everything', () {
    test('a row the server lost is sent again, a deleted one is not', () async {
      await a.add(_id, 'task', {'title': 'one'});
      await a.add(_id2, 'task', {'title': 'two'});
      await home.settle();
      await a.delete(_id2);
      await a.sync();
      home.server.rows.clear();
      await a.sync(manual: false);
      expect(home.server.rows, isEmpty, reason: 'not asked for yet');
      home.now += 8 * _day;
      await a.sync(manual: false);
      expect(home.server.rows.keys, [_id]);
    });

    test('a phone that was away for long does not bring back what may have '
        'been deleted', () async {
      await a.add(_id, 'task', {'title': 'one'});
      await home.settle();
      home.server.rows.clear();
      home.now += 40 * _day;
      await a.sync();
      expect(home.server.rows, isEmpty);
      expect(await a.has(_id), isTrue);
      // A change of the person is meant.
      await a.edit(_id, {'title': 'still here'});
      await a.sync();
      expect(home.server.rows.keys, [_id]);
    });

    test(
      'nothing is asked twice: a run without news reads no content',
      () async {
        for (var i = 0; i < 5; i++) {
          await a.add('0e00000$i-0000-4000-8000-000000000003', 'task', {
            'title': 't$i',
          });
        }
        await home.settle();
        await b.sync(manual: false);
        home.server.requests.clear();
        await b.sync(manual: false);
        expect(home.server.requests, hasLength(1), reason: 'one empty page');
      },
    );
  });

  group('a record of a newer app, or one nobody can read', () {
    test(
      'stays on the server as it is and nothing is written over it',
      () async {
        await a.add(_id, 'task', {'title': 'one'});
        await home.settle();
        final row = home.server.rows[_id]!;
        home.server.memory.put({...row, 'schema_version': 3});
        final there = jsonEncode(home.server.rows);
        await a.edit(_id, {'title': 'mine'});
        final result = await a.sync();
        expect(result.waitsForUpdate, isTrue);
        expect(result.errorCode, isNull, reason: 'no fault');
        expect(jsonEncode(home.server.rows), there);
        expect((await a.payload(_id))['title'], 'mine');
        expect((await a.sync(manual: false)).waitsForUpdate, isTrue);
      },
    );

    test('a row that cannot be opened is read again until it can', () async {
      await a.add(_id, 'task', {'title': 'one'});
      await a.add(_id2, 'task', {'title': 'two'});
      await a.sync();
      final row = home.server.rows[_id]!;
      home.server.rows[_id] = {...row, 'nonce_b64': 'AAAAAAAAAAAAAAAA'};
      final result = await b.sync(manual: false);
      expect(result.errorCode, kSyncErrCrypto);
      expect(await b.has(_id2), isTrue, reason: 'the others arrive');
      home.server.rows[_id] = row;
      expect((await b.sync(manual: false)).errorCode, isNull);
      expect(await b.has(_id), isTrue);
    });
  });

  group('forms that take no part', () {
    test('are neither read nor sent, and come when they do', () async {
      await a.add(_id, 'finance_goal', goal(10));
      await a.add(_id2, 'task', {'title': 'one'});
      home.forms = {'task'};
      await a.sync();
      expect(home.server.rows.keys, [_id2]);
      home.forms = {'task', 'finance_goal'};
      await a.sync();
      expect(home.server.rows, hasLength(2));
      home.forms = {'task'};
      await b.sync();
      expect((await b.shown()).keys, [_id2]);
      home.forms = {'task', 'finance_goal'};
      await b.sync(manual: false);
      expect(await b.shown(), await a.shown());
    });

    test('a family that went back to its old table is no deletion', () async {
      await a.add(_id, 'finance_goal', goal(10));
      await home.settle();
      await a.db.customStatement('DELETE FROM records');
      home.forms = {'task'};
      await a.sync();
      expect(home.server.rows[_id]!['deleted_at'], isNull);
    });
  });

  group('refused by the server', () {
    test('one record waits, the others go, and it is tried again', () async {
      await a.add(_id, 'task', {'title': 'x' * 4000});
      await a.add(_id2, 'task', {'title': 'small'});
      home.server.memory.maxLength = 3000;
      final result = await a.sync();
      expect(result.errorCode, kSyncErrRecordTooLarge);
      expect(home.server.rows.keys, [_id2]);
      expect((await a.line(_id))!.unsent, isTrue);
      home.server.requests.clear();
      await a.sync(manual: false);
      expect(
        home.server.requests.where((r) => r.method == 'POST'),
        isEmpty,
        reason: 'not every minute',
      );
      await a.edit(_id, {'title': 'shorter'});
      expect((await a.sync(manual: false)).errorCode, isNull);
      expect(home.server.rows, hasLength(2));
    });
  });

  group('the time of a change', () {
    test('is when it was written, not when the phone came online', () async {
      for (final form in ['task', 'finance_goal']) {
        final id = form == 'task' ? _id : _id2;
        await a.add(id, form, form == 'task' ? {'title': 'one'} : goal(1));
        await home.settle();
        home.now += 3600000;
        await a.edit(id, {'title': 'earlier'});
        home.now += 3600000;
        await b.edit(id, {'title': 'later'});
        await b.sync();
        home.now += 3600000;
        await a.sync();
        await home.settle();
        expect((await a.payload(id))['title'], 'later', reason: form);
        expect((await b.payload(id))['title'], 'later', reason: form);
      }
    });

    test('of a clock that was ahead for a while says nothing', () async {
      await a.add(_id, 'task', {'title': 'one'});
      await home.settle();
      a.clock = 5 * _day;
      await a.edit(_id, {'title': 'from a'});
      a.clock = 0;
      await a.sync();
      home.now += 60000;
      await b.sync();
      await b.edit(_id, {'title': 'from b'});
      await home.settle();
      expect((await a.payload(_id))['title'], 'from b');
    });
  });

  group('a row the server lost and stored again begins with its first '
      'version', () {
    test('and its new content reaches a phone that knew the old one', () async {
      await a.add(_id, 'finance_goal', goal(1));
      await home.settle();
      home.server.rows.clear();
      await a.edit(_id, {'currentAmount': 2});
      await a.sync(manual: false);
      expect(home.server.rows[_id]!['revision'], 1);
      await b.sync(manual: false);
      expect((await b.payload(_id))['currentAmount'], 2);
      await home.settle();
      expect((await b.line(_id))!.open, isFalse);
    });

    test('also when it was a deletion and the record came back', () async {
      await a.add(
        _id,
        'finance_goal',
        goal(10),
        source: 'drift/finance_goals/["g1"]',
      );
      await a.delete(_id);
      await home.settle();
      home.server.rows.clear();
      await a.restore(_id);
      await a.sync(manual: false);
      await home.settle();
      expect(await a.has(_id), isTrue);
      expect(await b.has(_id), isTrue);
    });

    test('and is not written over by who has not seen it', () async {
      await a.add(_id, 'finance_goal', goal(1));
      await home.settle();
      await b.edit(_id, {'title': 'from b'});
      // Between what b reads and what it sends, a stores the row anew.
      var done = false;
      home.server.cut = (r) {
        if (r.method == 'PATCH' && !done) {
          done = true;
          final row = home.server.rows.remove(_id)!;
          home.server.memory.put(row);
          home.server.rows[_id]!['revision'] = row['revision'];
        }
        return null;
      };
      final before = home.server.rows[_id]!['ciphertext_b64'];
      await b.engine().run();
      expect(done, isTrue);
      expect(home.server.rows[_id]!['ciphertext_b64'], isNot(before));
      home.server.cut = null;
      await home.settle();
      expect((await a.payload(_id))['title'], 'from b');
      expect(
        home.server.requests
            .where((r) => r.method == 'PATCH')
            .every((r) => r.url.queryParameters.containsKey('change_seq')),
        isTrue,
      );
    });
  });

  group('erased for good', () {
    test('the app ended right after the mark: the server is told with the next '
        'run', () async {
      await a.add(_id, 'task', {'title': 'one'});
      await home.settle();
      await HiveService.writePermanentErasures({_id: 'record'});
      await a.sync();
      expect(await a.row(_id), isNull);
      expect(home.server.rows, isEmpty);
      expect(await a.line(_id), isNull);
    });

    Future<void> erase(RecordPhone p, String id) async {
      final ids = await p.engine().erase(id);
      expect(ids, contains(id));
    }

    test('everywhere: record, base, both values of an open choice and every '
        'kept version', () async {
      await a.add(_id, 'finance_goal', goal(100, title: 'secret trip'));
      await home.settle();
      await a.edit(_id, {'currentAmount': 150});
      await b.edit(_id, {'currentAmount': 180});
      await home.settle();
      await a.edit(_id, {'currentAmount': 190, 'title': 'secret trip 2'});
      await b.edit(_id, {'currentAmount': 195, 'title': 'secret trip 3'});
      await home.settle();
      await erase(a, _id);
      expect(await a.row(_id), isNull);
      await home.settle();
      expect(home.server.rows, isEmpty);
      for (final p in [a, b]) {
        expect(await p.row(_id), isNull, reason: p.name);
        expect(await p.line(_id), isNull, reason: p.name);
        expect(
          await p.db.select(p.db.recordSyncNames).get(),
          isEmpty,
          reason: p.name,
        );
      }
      expect(jsonEncode(home.kept), isNot(contains('secret')));
    });

    test(
      'offline: it is gone here at once and there with the next run',
      () async {
        await a.add(_id, 'task', {'title': 'one'});
        await home.settle();
        await erase(a, _id);
        expect((await a.line(_id))!.state, '{}');
        home.server.cut = (r) => Cut.request;
        expect(await a.trySync(), isFalse);
        expect(home.server.rows, hasLength(1));
        await home.settle();
        expect(home.server.rows, isEmpty);
        expect(await a.line(_id), isNull);
        expect(HiveService.isPermanentlyErased(_id), isTrue);
      },
    );
  });

  test(
    'a row of another account ends the run and nothing of it is taken',
    () async {
      await a.add(_id, 'task', {'title': 'one'});
      await a.sync();
      home.server.memory.answer = (r) async => r.method == 'GET'
          ? SyncMemoryServer.reply(r, [
              {...home.server.rows[_id]!, 'user_id': 'somebody-else'},
            ])
          : null;
      await expectLater(b.sync(), throwsException);
      expect(await b.rows(), isEmpty);
    },
  );

  test(
    'the local part of a record is kept on its phone and never sent',
    () async {
      home.forms = {'health_document'};
      await a.add(_id, 'health_document', {
        'title': 'x-ray',
        'encryptedFilePath': '/a/private/path',
      });
      await home.settle();
      expect(await b.payload(_id), {'title': 'x-ray'});
      await b.edit(_id, {'title': 'x-ray 2'});
      await home.settle();
      expect(await a.payload(_id), {
        'title': 'x-ray 2',
        'encryptedFilePath': '/a/private/path',
      });
      expect(
        home.server.requests.any((r) => r.body.contains('private')),
        isFalse,
      );
    },
  );
}
