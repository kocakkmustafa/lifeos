// L2-230: Dart and Rust give one answer to every shared example.
//
// WRITE_RECORD_SYNC=1 flutter test <this file>   writes the files again. The
// calls stand below, the answers are those of the Dart rules; what each answer
// has to be stands in record_conflicts_test.dart and record_seal_test.dart.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/registry/kind_registry.dart';
import 'package:lifeos/domain/write_gate/record_conflicts.dart';
import 'package:lifeos/domain/write_gate/record_version.dart';

import 'record_examples.dart';
import 'record_phones.dart';

const _folder = 'test/fixtures/record_sync';
const _now = kStartMs + 9000;

final List<String> _localFields = [...kLocalFields]..sort();

/// A writer's name.
String _name(int n) => '$n'.padLeft(16, '0');

RecordVersion _entry(
  Object amount, {
  String note = 'coffee',
  int at = 0,
  String by = 'phone-0',
  String id = 'r-1',
  Json more = const {},
}) => version(
  'finance_entry',
  {'amount': amount, 'currency': 'TRY', 'note': note, ...more},
  id: id,
  at: kStartMs + at,
  by: by,
);

RecordVersion _day(Json p, {int at = 0, String by = 'phone-0', String? id}) =>
    version('health_day', p, at: kStartMs + at, by: by, id: id ?? 'r-1');

RecordVersion _choice(String key, Object value, int at) =>
    RecordVersion.fromMap({
      ...version('memory_fact', {}, at: kStartMs + at).toMap(),
      'form': 'choice',
      'kind': 'setting',
      'kindVersion': 1,
      'naturalKey': '${key.length}:$key;',
      'payload': {'key': key, 'value': value},
    });

/// What a side does not say itself was written over [base] and what was
/// [sent] ([over]).
Json _decide(
  RecordState? base,
  Object? local,
  Object? remote, {
  bool unsent = true,
  bool moved = true,
  List<RecordState> sent = const [],
}) {
  final before = [base];
  for (final s in sent) {
    before.add(over([...before], s));
  }
  Object? side(Object? s) => s is RecordState ? stateJson(over(before, s)) : s;
  return {
    'call': 'decide',
    'base': stateJson(base),
    if (sent.isNotEmpty) 'sent': [for (final s in before.skip(1)) stateJson(s)],
    'local': side(local),
    'remote': side(remote),
    'unsent': unsent,
    'moved': moved,
    'now': _now,
    'device': 'phone-1',
  };
}

RecordVersion _written(List<RecordState?> before, RecordVersion v) =>
    over(before, v) as RecordVersion;

RecordVersion _after(Json call) =>
    stateOf((answer(call)! as Json)['result'])! as RecordVersion;

Json _twins(RecordState a, RecordState b) => {
  'call': 'twins',
  'a': stateJson(a),
  'b': stateJson(b),
  'now': _now,
  'device': 'phone-1',
};

DeletedRecord _gone(RecordVersion v, {int at = 10, String by = 'phone-0'}) =>
    deletionOf(v, nowMs: kStartMs + at, deviceId: by);

Map<String, Json> _decisions() {
  final base = _entry(100.0);
  final a = _entry(120.0, at: 1);
  final b = _entry(150.0, at: 2, by: 'phone-1');
  final c = _entry(130.0, at: 3, by: 'phone-2');
  final note = _entry(100.0, note: 'tea', at: 5, by: 'phone-1');
  final two = _after(_decide(base, a, b));
  final three = _after(_decide(base, c, two));
  RecordVersion chosen(RecordVersion v, int side, int now, String by) =>
      RecordVersion.fromMap(
        answer({
              'call': 'choose',
              'record': v.toMap(),
              'part': kWholeRecord,
              'side': side,
              'now': kStartMs + now,
              'device': by,
            })!
            as Json,
      );
  var five = a;
  for (var i = 1; i < 5; i++) {
    five = _after(_decide(base, _entry(120.0 + i, at: i, by: 'p$i'), five));
  }

  final dayBase = _day({'waterMl': 1000, 'protein': 50, 'sleepHours': 7.5});
  final dayA = _day({'waterMl': 1200, 'protein': 60, 'sleepHours': 7.5}, at: 1);
  final dayB = _day(
    {'waterMl': 1500, 'protein': 80, 'sleepHours': 7.5, 'notes': 'long'},
    at: 2,
    by: 'phone-1',
  );
  final dayTwo = _after(_decide(dayBase, dayA, dayB));

  RecordVersion text(String s, int at, [Json more = const {}]) =>
      version('journal_entry', {'content': s, ...more}, at: kStartMs + at);
  RecordVersion fact(Json p, int at, [String id = 'r-1']) =>
      version('memory_fact', p, at: kStartMs + at, id: id);
  RecordVersion run(Object? days, int at) => version('programme_run', {
    'completedDaysJson': days,
    'title': 'run $at',
  }, at: kStartMs + at);
  RecordVersion line(String id, String s, {int at = 0}) => version(
    'gratitude_line',
    {'text': s, 'line': 1},
    id: id,
    at: kStartMs + at,
    source: 'hive/gratitude/1',
  );
  RecordVersion pay(String id, Object amount, int at) => _entry(
    amount,
    id: id,
    at: at,
    more: {'subscriptionId': 's', 'dueDay': '2026-09-15'},
  );
  RecordVersion tick(String id, int value, {int at = 0}) => version(
    'routine_day',
    {'routineId': 'routine-old', 'value': value},
    id: id,
    at: kStartMs + at,
  );
  final merged = const DeletedRecord(
    id: 'r-1',
    deletedAt: kStartMs + 20,
    deviceId: 'phone-0',
    mergedInto: 'r-0',
    unknown: {'later': 1},
  );
  const erased = ErasedRecord('r-1');
  RecordVersion doc(String title, int at, {String id = 'r-1', String? file}) =>
      version(
        'health_document',
        {'title': title, 'encryptedFilePath': ?file},
        id: id,
        at: kStartMs + at,
        source: 'hive/doc/1',
      );
  final own = doc('scan', 0, file: 'files/a');
  final goneDoc = _gone(own);
  final openPay = _after(
    _decide(
      base,
      _entry(120.0, at: 1, more: {'encryptedFilePath': 'files/a'}),
      b,
    ),
  );
  DeletedRecord became(String id, String into) => DeletedRecord(
    id: id,
    deletedAt: kStartMs + 30,
    deviceId: 'phone-2',
    mergedInto: into,
  );
  // The same words, brought back or changed by a person: other writings.
  RecordVersion again(RecordVersion v, int at, {String by = 'phone-0'}) =>
      restoredVersion(
        _gone(v, at: at),
        v,
        RecordStamp(nowMs: kStartMs + at + 1, deviceId: by),
      );
  RecordVersion edited(RecordVersion v, Json change, int at, String by) =>
      editedVersion(
        v,
        v.copyWith(payload: {...v.payload, ...change}),
        RecordStamp(nowMs: kStartMs + at, deviceId: by),
      );
  RecordVersion sheet(int water, String notes, int at) =>
      _day({'waterMl': water, 'notes': notes}, at: at);
  var manyTexts = text('t 0', 0);
  for (var i = 1; i < 22; i++) {
    manyTexts = _after(_decide(null, manyTexts, text('t $i', i)));
  }
  // Its own last writing is later than the clock and than the record.
  final ahead = editedVersion(
    base,
    a,
    const RecordStamp(nowMs: _now + 100000, deviceId: 'phone-2'),
  ).copyWith(updatedAt: kStartMs);
  final back = again(base, 20);
  final backThen = _written([_gone(base)], a);
  final backText = again(text('a', 0), 20);
  final joinedTwo = decideTwins(
    line('g-1', 'a'),
    line('g-2', 'b', at: 1),
    const RecordStamp(nowMs: _now, deviceId: 'phone-1'),
  );
  // Two beginnings that became one record, and what the one of them alone is.
  final aOver = _written([base], a);
  final backFromA = restoredVersion(
    _gone(aOver, at: 20),
    base,
    const RecordStamp(nowMs: kStartMs + 21, deviceId: 'phone-0'),
  );
  final twoTexts = _after(
    _decide(null, text('a', 1), text('b', 2).copyWith(deviceId: 'phone-1')),
  );
  final twoSheets = _after(
    _decide(
      null,
      _day({'waterMl': 500, 'protein': 20}, at: 1),
      _day({'waterMl': 700, 'notes': 'late'}, at: 2, by: 'phone-1'),
    ),
  );
  final twoAmounts = _after(_decide(null, a, b));
  RecordVersion habit(String after, int at) => version('habit', {
    'title': 'walk $at',
    'stackedAfter': after,
  }, at: kStartMs + at);
  final twoHabits = _after(
    _decide(null, habit('habit-a', 1), habit('habit-old', 2)),
  );
  final a2 = edited(a, {'amount': 121.0}, 12, 'phone-0');
  final a3 = edited(a2, {'amount': 122.0}, 13, 'phone-0');
  final emoji = {'content': '\u{1F600} b', 'z': 1, '\uFB01': 2, '\u{1F600}': 3};

  return {
    // Who changed.
    'nothing anywhere': _decide(null, null, null, unsent: false),
    'new on the server': _decide(null, null, a, unsent: false),
    'new here': _decide(null, a, null),
    'sent and unchanged': _decide(null, a, a, unsent: false, moved: false),
    'the server is newer': _decide(null, a, b, unsent: false),
    'the server moved to an earlier time': _decide(
      null,
      b,
      base,
      unsent: false,
    ),
    'changed here only': _decide(base, a, base, moved: false),
    'changed here, clock behind': _decide(
      _entry(100.0, at: 99999),
      a,
      _entry(100.0, at: 99999),
      moved: false,
    ),
    'changed here, the row was written again unchanged': _decide(
      base,
      a,
      edited(base, {'amount': 100}, 7, 'phone-2'),
    ),
    'the same change on both': _decide(base, a, _entry(120, at: 9, by: 'q')),
    'a row that cannot be read': _decide(base, a, kUnreadable),
    'the own record cannot be read': _decide(base, kUnreadable, a),
    // Values.
    'two amounts': _decide(base, a, b),
    'two amounts, asked by the other phone': _decide(base, b, a),
    'a third amount': _decide(base, c, two),
    'a sixth amount': _decide(base, _entry(199.0, at: 6), five),
    'amount here, note there': _decide(base, a, note),
    'note here, amount there': _decide(base, note, a),
    'two notes, one amount': _decide(
      base,
      note,
      _entry(100.0, note: 'cocoa', at: 6),
    ),
    'equal amounts, two notes': _decide(
      base,
      _entry(120, note: 'x', at: 6),
      _entry(120.0, note: 'y', at: 6),
    ),
    'an amount and a currency': _decide(
      base,
      a,
      _entry(100.0, at: 2, more: {'currency': 'EUR'}),
    ),
    'two amounts without a base': _decide(null, a, b),
    'the common amount typed again': _decide(
      base,
      _entry(100.0, note: 'again', at: 3),
      _entry(170.0, at: 4),
    ),
    'both chose differently': _decide(
      two,
      chosen(two, 0, 10, 'phone-0'),
      chosen(two, 1, 11, 'phone-1'),
    ),
    'both chose the same': _decide(
      two,
      chosen(two, 0, 10, 'phone-0'),
      chosen(two, 0, 11, 'phone-1'),
    ),
    'chosen here, a third amount there': _decide(
      two,
      chosen(two, 1, 10, 'phone-0'),
      three,
    ),
    'a third amount here, chosen there': _decide(
      two,
      three,
      chosen(two, 1, 10, 'phone-0'),
    ),
    'a choice that is open, the other note there': _decide(base, note, two),
    'a day moved and an amount changed': _decide(
      base,
      version(
        'finance_entry',
        base.payload,
        at: kStartMs + 3,
        localDay: '2026-09-14',
      ),
      a,
    ),
    'a choice of rules': _decide(
      _choice('finance_rules', [1], 0),
      _choice('finance_rules', [1, 2], 1),
      _choice('finance_rules', [1, 3], 2),
    ),
    'a choice of units': _decide(
      _choice('units', 'km', 0),
      _choice('units', 'mi', 1),
      _choice('units', 'm', 2),
    ),
    // Parts.
    'two values of a day sheet': _decide(dayBase, dayA, dayB),
    'one value on each side': _decide(
      dayBase,
      _day({'waterMl': 1200, 'protein': 50, 'sleepHours': 7.5}, at: 1),
      _day({'waterMl': 1000, 'protein': 80, 'sleepHours': 8}, at: 2),
    ),
    'a value taken away': _decide(
      dayBase,
      _day({'waterMl': 1000, 'protein': 50}, at: 1),
      _day({'waterMl': 1500, 'protein': 50, 'sleepHours': 7.5}, at: 2),
    ),
    'one part chosen on each side': _decide(
      dayTwo,
      chooseJson(dayTwo, 'waterMl', 0, 'phone-0'),
      chooseJson(dayTwo, 'protein', 1, 'phone-1'),
    ),
    'one part chosen on both sides': _decide(
      dayTwo,
      chooseJson(dayTwo, 'waterMl', 0, 'phone-0'),
      chooseJson(dayTwo, 'waterMl', 1, 'phone-1'),
    ),
    'a sheet without a base': _decide(
      null,
      _day({'waterMl': 0, 'protein': 5, 'workoutCompleted': false}, at: 1),
      _day({'waterMl': 900, 'protein': 0.0, 'carbs': 3}, at: 2),
    ),
    // Sets.
    'days added and taken away': _decide(
      run('[1,2,3]', 0),
      run('[1,2,3,10]', 1),
      run('[2,3,4,"x"]', 2),
    ),
    'days without a base': _decide(null, run('[1]', 1), run('[2]', 2)),
    'all days taken away': _decide(run('[1]', 0), run('[]', 1), run(null, 2)),
    'days that are no list': _decide(
      run('[1]', 0),
      run('{}', 1),
      run('[2]', 2),
    ),
    // Texts and values nobody typed.
    'two texts': _decide(text('a', 0), text('b', 1), text('c', 2)),
    'two texts, one time': _decide(text('a', 0), text('b', 5), text('c', 5)),
    'two texts, one time, one says more': _decide(
      text('a', 0),
      text('b', 5, {'moodTag': 'calm'}),
      text('c', 5),
    ),
    'a text nobody touched there': _decide(
      text('a', 0),
      text('b', 1),
      text('a', 99),
    ),
    'texts beyond the basic plane': _decide(
      text('a', 0),
      version('journal_entry', emoji, at: kStartMs + 5),
      version('journal_entry', {
        ...emoji,
        'content': '\uFFFD b',
      }, at: kStartMs + 5),
    ),
    'a portfolio day': _decide(
      null,
      version('portfolio_day', {'totalValue': 1.0}, at: kStartMs + 1),
      version('portfolio_day', {'totalValue': 2.0}, at: kStartMs + 2),
    ),
    'a fact marked as not true': _decide(
      fact({'text': 'tea'}, 0),
      fact({'text': 'tea', 'rejectionMarker': true}, 1),
      fact({'text': 'green tea'}, 2),
    ),
    'a form without a rule': _decide(
      null,
      RecordVersion.fromMap({...text('a', 1).toMap(), 'form': 'later_form'}),
      RecordVersion.fromMap({...text('b', 2).toMap(), 'form': 'later_form'}),
    ),
    // Deletion and erase.
    'deleted there, changed here': _decide(base, a, _gone(base)),
    'deleted there, unchanged here': _decide(base, base, _gone(base)),
    'deleted here, changed there': _decide(base, _gone(base), a),
    'deleted here, unchanged there': _decide(
      base,
      _gone(base),
      _entry(100, at: 50),
    ),
    'deleted on both': _decide(base, _gone(base), _gone(base, at: 70)),
    'brought back here': _decide(_gone(base), a, _gone(base, at: 11)),
    'brought back there': _decide(_gone(base), _gone(base, at: 11), a),
    'merged there, changed here': _decide(base, a, merged),
    'merged there, unchanged here': _decide(base, base, merged),
    'merged here, changed there': _decide(base, merged, a),
    'merged here, deleted there': _decide(base, merged, _gone(base)),
    // What a person who saw it deleted, and what a person brought back.
    'deleted here, brought back there': _decide(base, _gone(base), back),
    'deleted there, brought back here': _decide(base, back, _gone(base)),
    'brought back here, that deleted there too': _decide(
      _gone(base),
      back,
      _gone(back, at: 40),
    ),
    'brought back there, that deleted here too': _decide(
      _gone(base),
      _gone(back, at: 40),
      back.copyWith(updatedAt: kStartMs + 60),
    ),
    'two deletions, each of another writing': _decide(
      base,
      _gone(a, at: 30),
      _gone(b, at: 31, by: 'phone-1'),
    ),
    'joined on both, one knows a deletion': _decide(
      base,
      merged.copyWith(gone: {'x': 1, 'a': 0}),
      merged.copyWith(gone: {'b': 0}, deletedAt: kStartMs + 50),
    ),
    'joined there, brought back here': _decide(base, back, merged),
    'joined there, brought back here, that known as deleted': _decide(
      base,
      back,
      merged.copyWith(gone: writingsOf(back)),
    ),
    'joined here, brought back there': _decide(base, merged, back),
    'joined here after a lost answer, brought back there': _decide(
      base,
      merged,
      back,
      sent: [a],
    ),
    'joined, brought back without an answer, joined again': _decide(
      merged,
      merged.copyWith(deletedAt: kStartMs + 40),
      b,
      sent: [back],
    ),
    'joined there after a lost answer, taken back here': _decide(
      base,
      edited(a, base.payload, 30, 'phone-0'),
      merged,
      sent: [a],
    ),
    'brought back here, another amount there': _decide(base, back, b),
    'brought back there, another amount here': _decide(base, b, back),
    'brought back on both': _decide(base, back, again(base, 30, by: 'phone-1')),
    'brought back on both, changed there': _decide(
      base,
      back,
      edited(again(base, 30, by: 'phone-1'), {'amount': 120.0}, 31, 'phone-1'),
    ),
    'deleted after a join without an answer, the row is that join': _decide(
      base,
      _gone(back),
      _gone(base).copyWith(mergedInto: 'r-0'),
      sent: [_gone(base).copyWith(mergedInto: 'r-0')],
    ),
    'deleted here, part of another record there with more of it': _decide(
      _gone(base),
      _gone(back),
      _gone(base).copyWith(mergedInto: 'r-0', over: writingsOf(b)),
    ),
    'brought back here, a deletion that ended an edit there': _decide(
      _gone(base),
      back,
      _gone(base).copyWith(over: writingsOf(b)),
    ),
    'one of two amounts chosen here, both brought back there': _decide(
      two,
      chosen(two, 1, 20, 'phone-2'),
      two.copyWith(
        writings: {_name(1): 0},
        over: writingsOf(two),
        open: {
          for (final e in two.open.entries)
            e.key: OpenChoice(
              base: e.value.base,
              sides: [
                for (final side in e.value.sides) {...side}..remove('writings'),
              ],
            ),
        },
      ),
    ),
    'an amount brought back here without a deletion, another there': _decide(
      base.copyWith(writings: {_name(1): 0}),
      base.copyWith(writings: {_name(2): 0}, over: {_name(1): 0}),
      b.copyWith(writings: {_name(3): b.updatedAt}, over: {_name(1): 0}),
    ),
    'a text brought back here without a deletion, another there': _decide(
      text('a', 0).copyWith(writings: {_name(1): 0}),
      text('a', 9).copyWith(writings: {_name(2): 0}, over: {_name(1): 0}),
      text(
        'b',
        5,
      ).copyWith(writings: {_name(3): kStartMs + 5}, over: {_name(1): 0}),
    ),
    'the text of a sheet brought back here, another text there': _decide(
      sheet(900, 'a', 0).copyWith(writings: {_name(1): 0, _name(2): 0}),
      sheet(1000, 'a', 20).copyWith(
        writings: {_name(3): 0},
        gone: {_name(1): 0},
        over: {_name(2): 0},
      ),
      sheet(1500, 'b', 30).copyWith(
        writings: {_name(4): kStartMs + 30},
        gone: {_name(1): 0},
        over: {_name(2): 0},
      ),
    ),
    'more texts put aside than there is room for': _decide(
      null,
      manyTexts,
      text('last', 50),
    ),
    'deleted here, that known there and written after it': _decide(
      base,
      _gone(base),
      a.copyWith(
        writings: {_name(5): a.updatedAt},
        gone: writingsOf(base),
        over: const {},
      ),
    ),
    'an amount on both, the same one, twice written': _decide(
      base,
      edited(base, {'amount': 120.0}, 5, 'phone-0'),
      edited(base, {'amount': 120.0}, 6, 'phone-1'),
    ),
    'brought back here, a second amount there': _decide(base, back, two),
    'a text brought back here, another there': _decide(
      text('a', 0),
      backText,
      text('b', 30),
    ),
    'a text brought back there, another here': _decide(
      text('a', 0),
      text('b', 30),
      backText,
    ),
    'all of two amounts deleted meanwhile': _decide(
      base,
      a.copyWith(gone: writingsOf(b)),
      b.copyWith(gone: writingsOf(a)),
    ),
    'a value of a sheet on each side, both written': _decide(
      dayBase,
      edited(dayBase, {'waterMl': 1200}, 5, 'phone-0'),
      edited(dayBase, {'protein': 80}, 6, 'phone-1'),
    ),
    'a sheet brought back here, changed there': _decide(
      dayBase,
      again(dayBase, 20),
      dayB,
    ),
    'days on each side, both written': _decide(
      run('[1]', 0),
      edited(run('[1]', 0), {'completedDaysJson': '[1,2]'}, 5, 'phone-0'),
      edited(run('[1]', 0), {'completedDaysJson': '[1,3]'}, 6, 'phone-1'),
    ),
    'two amounts, deleted and brought back after a lost answer': _decide(
      base,
      again(two, 20),
      b,
      sent: [_gone(two)],
    ),
    'erased there': _decide(base, two, erased),
    'erased here': _decide(null, erased, a, unsent: false),
    'erased here, unreadable there': _decide(null, erased, kUnreadable),
    // Sent, and no answer came.
    'taken back after a lost answer': _decide(
      base,
      _entry(100.0, at: 8),
      a,
      sent: [a],
    ),
    'taken back, somebody wrote after it': _decide(
      base,
      _entry(100.0, at: 8),
      b,
      sent: [a],
    ),
    'not taken back, somebody wrote after it': _decide(
      base,
      _entry(130.0, at: 8),
      b,
      sent: [a],
    ),
    'sent as it is, somebody wrote the first amount': _decide(
      base,
      a,
      _entry(100.0, at: 9, by: 'phone-2'),
      sent: [a],
    ),
    'a new record changed after a lost answer': _decide(null, b, a, sent: [a]),
    'a new record, somebody wrote after it': _decide(null, c, b, sent: [a]),
    'only the amount taken back': _decide(
      base,
      _entry(100.0, note: 'tea', at: 8),
      b,
      sent: [a],
    ),
    'only the note taken back': _decide(
      base,
      _entry(120.0, at: 8),
      b,
      sent: [_entry(120.0, note: 'tea', at: 1)],
    ),
    'deleted, no answer, undone': _decide(
      base,
      again(base, 11),
      _gone(base),
      sent: [_gone(base)],
    ),
    'deleted, no answer, undone, deleted by another': _decide(
      base,
      again(base, 11),
      _gone(base, at: 14, by: 'phone-2'),
      sent: [_gone(base)],
    ),
    'deleted, no answer, undone, merged by another': _decide(
      base,
      again(base, 11),
      merged,
      sent: [_gone(base)],
    ),
    'brought back, no answer, deleted again': _decide(
      _gone(base),
      _gone(backThen, at: 12),
      backThen,
      sent: [backThen],
    ),
    'a change that was deleted is sent again, brought back there': _decide(
      base,
      aOver,
      backFromA,
      sent: [aOver],
    ),
    'a deletion is sent again, brought back there': _decide(
      base,
      _gone(base),
      back,
      sent: [_gone(base)],
    ),
    'a join is sent again, brought back there': _decide(
      base,
      merged.copyWith(gone: writingsOf(base)),
      back,
      sent: [merged.copyWith(gone: writingsOf(base))],
    ),
    'two changes without an answer, the first is there': _decide(
      null,
      a3,
      a,
      sent: [a, a2],
    ),
    'two changes without an answer, somebody wrote after the second': _decide(
      null,
      a3,
      edited(a2, {'note': 'tea'}, 20, 'phone-2'),
      sent: [a, a2],
    ),
    // Two beginnings in one record.
    for (final (name, both, one) in [
      ('texts', twoTexts, text('b', 2).copyWith(deviceId: 'phone-1')),
      (
        'sheets',
        twoSheets,
        _day({'waterMl': 700, 'notes': 'late'}, at: 2, by: 'phone-1'),
      ),
      ('amounts', twoAmounts, b),
    ]) ...{
      'two $name, what stands is deleted by somebody who saw no other': _decide(
        one,
        both,
        _gone(one, by: 'phone-2'),
      ),
      'two $name, both are deleted': _decide(
        both,
        both,
        _gone(both, at: 9900, by: 'phone-2'),
      ),
      'two $name, asked there': _decide(one, _gone(one, at: 9900), both),
    },
    'one value of a sheet taken back': _decide(
      dayBase,
      _day({'waterMl': 1000, 'protein': 60, 'sleepHours': 7.5}, at: 8),
      _day({'waterMl': 1500, 'protein': 50, 'sleepHours': 7.5}, at: 9),
      sent: [dayA],
    ),
    'an open value of a sheet, no answer': _decide(
      dayBase,
      _day({'waterMl': 1000, 'protein': 50, 'sleepHours': 8}, at: 8),
      _day({'waterMl': 900, 'protein': 50, 'sleepHours': 7.5}, at: 9),
      sent: [dayTwo],
    ),
    'a day taken back': _decide(
      run('[1]', 0),
      run('[1]', 8),
      run('[1,2,3]', 9),
      sent: [run('[1,2]', 1)],
    ),
    'a text taken back': _decide(
      text('a', 0),
      text('a', 8),
      text('c', 9),
      sent: [text('b', 1)],
    ),
    'the last value nobody typed, no answer': _decide(
      null,
      version('portfolio_day', {'totalValue': 1.0}, at: kStartMs + 1),
      version('portfolio_day', {'totalValue': 2.0}, at: kStartMs + 2),
      sent: [
        version('portfolio_day', {'totalValue': 3.0}, at: kStartMs),
      ],
    ),
    // What stays on this phone.
    'a file here, the title changed there': _decide(
      null,
      own,
      doc('blood', 5),
      unsent: false,
    ),
    'a file on each phone': _decide(
      own,
      doc('mine', 3, file: 'files/a'),
      doc('blood', 5, file: 'files/b'),
    ),
    'a file only there': _decide(
      null,
      doc('scan', 0),
      doc('blood', 5, file: 'files/b'),
      unsent: false,
    ),
    'a new record with a file of another phone': _decide(
      null,
      null,
      doc('blood', 5, file: 'files/b'),
      unsent: false,
    ),
    'a file here, deleted there': _decide(
      null,
      own,
      _gone(doc('scan', 0)),
      unsent: false,
    ),
    'a file here, brought back there': _decide(
      null,
      goneDoc,
      doc('scan', 50),
      unsent: false,
    ),
    'a file here, two amounts': _decide(
      base,
      _entry(120.0, at: 1, more: {'encryptedFilePath': 'files/a'}),
      b,
    ),
    'a file here, a side is chosen': {
      'call': 'choose',
      'record': openPay.toMap(),
      'part': kWholeRecord,
      'side': 1,
      'now': _now + 5,
      'device': 'phone-0',
    },
    for (final (name, change) in [
      ('is not named', <String, Object?>{}),
      ('is taken away', <String, Object?>{'encryptedFilePath': null}),
      ('is another', <String, Object?>{'encryptedFilePath': 'files/c'}),
    ])
      'an edit in which the file $name': {
        'call': 'edit',
        'record': own.toMap(),
        'next': doc(
          'new',
          0,
        ).copyWith(payload: {'title': 'new', ...change}).toMap(),
        'settles': <String>[],
        'now': _now,
        'device': 'phone-0',
      },
    'a deleted document is brought back': {
      'call': 'restore',
      'was': stateJson(goneDoc),
      'record': doc('scan', 0).toMap(),
      'now': kStartMs,
      'device': 'phone-0',
    },
    'a version of another id is brought back at the end': {
      'call': 'restore',
      'was': stateJson(goneDoc),
      'record': doc('scan', 60, id: 'r-9').toMap(),
      'now': kStartMs,
      'device': 'phone-0',
    },
    'one document, the one with the file goes': _twins(
      doc('scan', 0, id: 'r-2', file: 'files/a'),
      doc('scan', 5),
    ),
    'one document, a file on both': _twins(
      doc('scan', 0, id: 'r-2', file: 'files/a'),
      doc('scan', 5, file: 'files/b'),
    ),
    'a document joined there, the file here': {
      'call': 'handOver',
      'from': stateJson(
        goneDoc.copyWith(
          mergedInto: 'r-0',
          deletedAt: kStartMs + 9,
          deviceId: 'phone-1',
        ),
      ),
      'to': doc('blood', 5, id: 'r-0').toMap(),
    },
    'a document joined there, another file here': {
      'call': 'handOver',
      'from': stateJson(
        goneDoc.copyWith(
          mergedInto: 'r-0',
          deletedAt: kStartMs + 9,
          deviceId: 'phone-1',
        ),
      ),
      'to': doc('blood', 5, id: 'r-0', file: 'files/b').toMap(),
    },
    for (final (name, held) in <(String, List<RecordState>)>[
      ('to a record', [doc('scan', 0, id: 'r-0')]),
      ('to a record with a file', [doc('b', 9, id: 'r-0', file: 'files/b')]),
      ('to a record that is not read yet', []),
      ('to a record that was deleted', [_gone(doc('scan', 0, id: 'r-0'))]),
      ('to a record that was erased', [const ErasedRecord('r-0')]),
      ('to a third record', [became('r-0', 'r-3'), doc('b', 9, id: 'r-3')]),
      ('to a third that is not read yet', [became('r-0', 'r-3')]),
      ('to a record of another form', [text('a', 1).copyWith(id: 'r-0')]),
      ('in a circle', [became('r-0', 'r-1')]),
      (
        'into a circle it is no part of',
        [
          became('r-0', 'R-5'), became('R-5', 'r-3'), became('r-3', 'r-4'), //
          became('r-4', 'R-5'),
        ],
      ),
    ])
      'a change is carried $name': {
        'call': 'carried',
        'carry': _written([
          own,
        ], doc('mine', 3, id: 'r-0', file: 'files/a')).toMap(),
        'from': stateJson(became('r-1', 'r-0')),
        'base': stateJson(own),
        'held': [
          for (final s in held) stateJson(over([own], s)),
        ],
        'now': _now,
        'device': 'phone-0',
      },
    'a deletion that was undone is carried': {
      'call': 'carried',
      'carry': doc('scan', 3, id: 'r-0').toMap(),
      'from': stateJson(became('r-1', 'r-0')),
      'base': null,
      'held': [stateJson(doc('b', 9, id: 'r-0'))],
      'now': _now,
      'device': 'phone-0',
    },
    for (final (name, held) in <(String, List<RecordState>)>[
      ('to the same', [doc('scan', 0, id: 'r-0')]),
      ('to another', [doc('b', 9, id: 'r-0')]),
      ('to its deletion', [_gone(doc('scan', 0, id: 'r-0'))]),
      ('to one not read yet', []),
    ])
      'a record that was brought back is carried $name': {
        'call': 'carried',
        'carry': again(own, 20).copyWith(id: 'r-0').toMap(),
        'from': stateJson(became('r-1', 'r-0')),
        'base': stateJson(own),
        'held': [
          for (final s in held) stateJson(over([own], s)),
        ],
        'now': _now,
        'device': 'phone-0',
      },
    'a circle that ends where it began': {
      'call': 'carried',
      'carry': doc('mine', 3, id: 'r-2').toMap(),
      'from': stateJson(became('r-1', 'r-2')),
      'base': null,
      'held': [stateJson(became('r-2', 'r-1'))],
      'now': _now,
      'device': 'phone-0',
    },
    'ids that differ in upper and lower case': _twins(
      doc('a', 0, id: 'r-a'),
      doc('b', 5, id: 'R-A'),
    ),
    'the same, asked the other way round': _twins(
      doc('b', 5, id: 'R-A'),
      doc('a', 0, id: 'r-a'),
    ),
    'a deleted document with a file, another content lives': _twins(
      goneDoc,
      doc('blood', 5, id: 'r-2'),
    ),
    'a deleted document with a file, another with its own lives': _twins(
      goneDoc,
      doc('blood', 5, id: 'r-2', file: 'files/b'),
    ),
    // Never.
    'another id': _decide(base, a, _entry(1, id: 'r-2')),
    'another form': _decide(base, a, text('a', 1)),
    'a base of another id': _decide(_entry(1, id: 'r-2'), a, b),
    // Two ids of one thing.
    'a payment on two phones': _twins(pay('x-1', 9.5, 1), pay('x-2', 9.5, 2)),
    'two amounts of one payment': _twins(
      pay('x-2', 9.5, 1),
      pay('X-1', 9.75, 2),
    ),
    'a day sheet on two phones': _twins(
      _day({'waterMl': 0, 'protein': 5, 'carbs': 7}, id: 'd-2'),
      _day({'waterMl': 900, 'protein': 8, 'carbs': 7}, id: 'd-1', by: 'q'),
    ),
    'a routine tick on two phones': _twins(tick('t-1', 1), tick('t-2', 2)),
    'one source, two texts': _twins(line('g-2', 'a', at: 3), line('g-1', 'b')),
    'deleted and living, the same content': _twins(
      _gone(line('g-1', 'a')),
      line('g-2', 'a', at: 99),
    ),
    'deleted and living, other content': _twins(
      line('g-0', 'b'),
      _gone(line('g-1', 'a')),
    ),
    'deleted and living, settled before': _twins(
      _gone(
        line('g-1', 'a'),
      ).copyWith(mergedInto: 'g-3', deletedAt: kStartMs, deviceId: 'q'),
      line('g-2', 'a'),
    ),
    'deleted and living, the same content brought back': _twins(
      _gone(line('g-1', 'a')),
      again(line('g-2', 'a'), 20),
    ),
    'joined, then one of the two deleted': _twins(
      joinedTwo.deletions.single.copyWith(gone: writingsOf(line('g-2', 'b'))),
      joinedTwo.record!,
    ),
    'joined, then both deleted': _twins(
      joinedTwo.record!,
      joinedTwo.deletions.single.copyWith(gone: writingsOf(joinedTwo.record!)),
    ),
    'deleted, and part of the living one': _twins(
      _gone(line('g-2', 'b')),
      joinedTwo.record!,
    ),
    'deleted, and part of the living one with a higher id': _twins(
      _gone(line('g-0', 'b')),
      joinedTwo.record!,
    ),
    'two living ones, one knows the other as deleted': _twins(
      line('g-1', 'a'),
      again(line('g-2', 'b'), 20).copyWith(gone: writingsOf(line('g-1', 'a'))),
    ),
    'two living ones, the lower knows the other as deleted': _twins(
      again(line('g-1', 'b'), 20).copyWith(gone: writingsOf(line('g-2', 'a'))),
      line('g-2', 'a'),
    ),
    'two living ones, each knows the other as deleted': _twins(
      line('g-1', 'a').copyWith(gone: writingsOf(line('g-2', 'b'))),
      line('g-2', 'b').copyWith(gone: writingsOf(line('g-1', 'a'))),
    ),
    'a new tick, joined, deleted under its other id': _twins(
      became('t-2', 't-1').copyWith(gone: writingsOf(tick('t-1', 1))),
      tick('t-1', 1),
    ),
    'deleted under an id that leads elsewhere': _twins(
      became('t-3', 't-2').copyWith(gone: writingsOf(tick('t-1', 1))),
      tick('t-1', 1),
    ),
    'two ids that lead on': _twins(
      became('t-2', 't-1').copyWith(gone: {'a': 0, 'c': 2}),
      became('t-3', 't-2').copyWith(gone: {'a': 1}),
    ),
    'a deleted tick and a new one': _twins(
      _gone(tick('t-1', 1)),
      tick('t-2', 1),
    ),
    'two equal purchases': _twins(_entry(45, id: 'c-1'), _entry(45, id: 'c-2')),
    'two facts of one key': _twins(
      fact({'text': 'a', 'derivedKey': 'k'}, 1, 'f-1'),
      fact({'text': 'b', 'derivedKey': 'k', 'rejectionMarker': true}, 0, 'f-2'),
    ),
    // What the person does.
    'the second amount is chosen': {
      'call': 'choose',
      'record': three.toMap(),
      'part': kWholeRecord,
      'side': 1,
      'now': kStartMs,
      'device': 'phone-2',
    },
    'one part is chosen': {
      'call': 'choose',
      'record': dayTwo.toMap(),
      'part': 'protein',
      'side': 0,
      'now': _now + 5,
      'device': 'phone-2',
    },
    'an edit does not forget what was deleted': {
      'call': 'edit',
      'record': back.toMap(),
      'next': a.toMap(),
      'settles': <String>[],
      'now': _now + 5,
      'device': 'phone-2',
    },
    'a device writes again with its clock set back': {
      'call': 'edit',
      'record': ahead.toMap(),
      'next': ahead
          .copyWith(payload: {...ahead.payload, 'amount': 140.0})
          .toMap(),
      'settles': <String>[],
      'now': _now + 5,
      'device': 'phone-2',
    },
    'brought back from a record that became part of another': {
      'call': 'restore',
      'was': stateJson(
        _gone(base).copyWith(mergedInto: 'r-0', over: writingsOf(b)),
      ),
      'record': a.toMap(),
      'now': _now + 5,
      'device': 'phone-2',
    },
    'brought back from a deletion that ended an edit': {
      'call': 'restore',
      'was': stateJson(_gone(base).copyWith(over: writingsOf(b))),
      'record': base.toMap(),
      'now': _now + 5,
      'device': 'phone-2',
    },
    'an open amount is written over': {
      'call': 'edit',
      'record': two.toMap(),
      'next': two.copyWith(payload: {...two.payload, 'amount': 140.0}).toMap(),
      'settles': <String>[],
      'now': _now + 5,
      'device': 'phone-2',
    },
    'one open part is written over, one is settled as it is': {
      'call': 'edit',
      'record': dayTwo.toMap(),
      'next': dayTwo.copyWith(payload: {...dayTwo.payload, 'carbs': 3}).toMap(),
      'settles': ['protein'],
      'now': _now + 5,
      'device': 'phone-2',
    },
    'a record of two writings is deleted': {
      'call': 'delete',
      'record': joinedTwo.record!.copyWith(gone: {'x': 1}).toMap(),
      'now': _now + 77,
      'device': 'phone-2',
    },
    'a record of an old source is deleted': {
      'call': 'delete',
      'record': line('g-1', 'a', at: 77).toMap(),
      'now': kStartMs,
      'device': 'phone-2',
    },
    'an open record is deleted': {
      'call': 'delete',
      'record': two.toMap(),
      'now': _now + 77,
      'device': 'phone-2',
    },
    'a tick follows its routine': {
      'call': 'follow',
      'record': tick('t-1', 1).toMap(),
      'ids': {'routine-old': 'routine-mid', 'routine-mid': 'routine-new'},
    },
    'an open payment follows its subscription': {
      'call': 'follow',
      'record':
          (answer(_twins(pay('x-1', 1, 1), pay('x-2', 2, 2)))!
              as Json)['record'],
      'ids': {'s': 'subscription-new'},
    },
    'what was put aside follows too': {
      'call': 'follow',
      'record': twoHabits.toMap(),
      'ids': {'habit-a': 'habit-new'},
    },
    'what was put aside is settled by the next change': {
      'call': 'edit',
      'record': twoTexts.toMap(),
      'next': twoTexts.copyWith(payload: {'content': 'c'}).toMap(),
      'settles': <String>[],
      'now': _now + 5,
      'device': 'phone-2',
    },
    'what was put aside is deleted with the record': {
      'call': 'delete',
      'record': twoTexts.toMap(),
      'now': _now + 5,
      'device': 'phone-2',
    },
    'nothing to follow': {
      'call': 'follow',
      'record': tick('t-1', 1).toMap(),
      'ids': {'other': 'x'},
    },
    'ids that became one': {
      'call': 'ids',
      'id': 'c',
      'mergedInto': {'a': 'b', 'b': 'c', 'x': 'y'},
    },
    'an id that went on': {
      'call': 'ids',
      'id': 'a',
      'mergedInto': {'a': 'b', 'b': 'c'},
    },
    for (final id in ['a', 'b', 'c', 'd'])
      'ids in a ring, asked for $id': {
        'call': 'ids',
        'id': id,
        'mergedInto': {'a': 'c', 'b': 'c', 'c': 'd', 'd': 'b'},
      },
    'a tick in a ring is moved once': {
      'call': 'follow',
      'record': tick('t-1', 1).toMap(),
      'ids': {'routine-old': 'routine-a', 'routine-a': 'routine-old'},
    },
    'a tick at the end of a ring stays': {
      'call': 'follow',
      'record': tick('t-1', 1).toMap(),
      'ids': {'routine-old': 'routine-z', 'routine-z': 'routine-old'},
    },
    // Content.
    'content of every type of value': {
      'call': 'content',
      'record': RecordVersion.fromMap({
        ...text('line\n"q" \\ / \u007f \u0001 \u2028 ğ', 1, {
          'whole': 5.0,
          'negative zero': -0.0,
          'big': 9007199254740993,
          'big double': 9007199254740992.0,
          'huge': 1e21,
          'almost huge': 1e20,
          'small': 0.000001,
          'tiny': 1.5e-7,
          'third': 1 / 3,
          'none': null,
          'nested': {
            'b': [1, 2.0, null, true, <String, Object?>{}],
            'a': {'none': null},
          },
          '\u{1F600}': 1,
          '\uFFFD': 2,
        }).toMap(),
        'later': {'x': 1.0},
        'laterNull': null,
      }).toMap(),
    },
    'content of an open record': {'call': 'content', 'record': two.toMap()},
    'content of a record with names of writings': {
      'call': 'content',
      'record': back.copyWith(gone: {'b': 1, 'a': 0}).toMap(),
    },
    'content of an open sheet': {'call': 'content', 'record': dayTwo.toMap()},
    'content of a record without a common value': {
      'call': 'content',
      'record':
          (answer(_twins(pay('x-1', 1, 1), pay('x-2', 2, 2)))!
              as Json)['record'],
    },
    // Natural keys.
    for (final (name, form, payload) in [
      ('of a day', 'health_day', <String, Object?>{}),
      ('of a budget', 'finance_budget', {'category': 'a|b', 'currency': 'TRY'}),
      ('with a part missing', 'finance_budget', {'category': 'food'}),
      (
        'of a bank row',
        'finance_entry',
        {
          'source': 'bank',
          'sourceRowKey': '\u{1F600}|1',
          'subscriptionId': 's',
          'dueDay': 'd',
        },
      ),
      ('of a payment', 'finance_entry', {'subscriptionId': 's', 'dueDay': 'd'}),
      ('of a purchase', 'finance_entry', {'amount': 5.0}),
      ('of a dose', 'medicine_dose', {'medicineId': 'm', 'scheduledTime': '8'}),
      (
        'of a dose by name',
        'medicine_dose',
        {'name': 'm', 'scheduledTime': '8'},
      ),
      ('of a reading', 'reading', {'metricKey': 'hr', 'timestamp': kStartMs}),
      ('of a line', 'gratitude_line', {'line': 2}),
      ('of a score', 'day_note', {'score': 4}),
      ('of a comment', 'day_note', {'note': 'x'}),
      ('of a choice', 'choice', {'key': 'units'}),
      ('of a form without one', 'thing', {'name': 'car'}),
    ])
      'natural key $name': {
        'call': 'naturalKey',
        'form': form,
        'localDay': '2026-09-13',
        'payload': payload,
      },
  };
}

RecordVersion chooseJson(RecordVersion v, String part, int side, String by) =>
    RecordVersion.fromMap(
      answer({
            'call': 'choose',
            'record': v.toMap(),
            'part': part,
            'side': side,
            'now': kStartMs + 10,
            'device': by,
          })!
          as Json,
    );

Map<String, Json> _seals() {
  final two = _after(
    _decide(_entry(100), _entry(120, at: 1), _entry(150, at: 2, by: 'phone-1')),
  );
  final sheet = _after(
    _decide(
      _day({'waterMl': 1000}),
      _day({'waterMl': 1200}, at: 1),
      _day({'waterMl': 1500, 'sleepHours': 7}, at: 2, by: 'phone-1'),
    ),
  );
  final document = version(
    'health_document',
    {'title': 'scan', 'encryptedFilePath': 'files/scan'},
    unknown: {'later': 5},
  );
  final gone = _gone(document);
  final beside = _after(
    _decide(
      null,
      _day({'waterMl': 500, 'protein': 20}, at: 1),
      _day({'waterMl': 700, 'notes': 'late'}, at: 2, by: 'phone-1'),
    ),
  );
  Json sealed(RecordState s) =>
      answer({'call': 'write', 'state': stateJson(s)})! as Json;
  Json read(
    Json sealed, {
    String type = 'record',
    Object? id,
    int? updatedAt,
    int? deletedAt,
    String? deviceId,
  }) => {
    'call': 'read',
    'recordType': type,
    'id': id ?? sealed['id'],
    'updatedAt': updatedAt ?? sealed['updatedAt'] ?? sealed['deletedAtEpochMs'],
    'deletedAt': deletedAt ?? sealed['deletedAtEpochMs'],
    'deviceId': deviceId ?? sealed['deviceId'],
    'sealed': sealed,
  };
  final entry = sealed(
    RecordVersion.fromMap({
      ..._entry(
        5,
        more: {
          'later': {'n': 1},
          'aiConfidence': null,
        },
      ).toMap(),
      'laterTop': [1, 2.5],
    }),
  );
  final open = sealed(two);
  final openSheet = sealed(sheet);
  final deleted = sealed(
    DeletedRecord(
      id: gone.id,
      deletedAt: gone.deletedAt,
      deviceId: gone.deviceId,
      sourceRef: 'hive/doc/1',
      gone: gone.gone,
      unknown: const {'later': 'x'},
    ),
  );
  final besides = sealed(beside);
  Json without(Json m, String key) => {...m}..remove(key);
  Json put(Json change) => {
    ...besides,
    'aside': [
      {...(besides['aside']! as List).single as Json, ...change},
    ],
  };
  Json side(Json m, Json change) {
    final copy = jsonDecode(jsonEncode(m)) as Json;
    (((copy['open']! as Json).values.first! as Json)['sides']! as List)[1]
        .addAll(change);
    return copy;
  }

  return {
    'write a number field given as a whole number': {
      'call': 'write',
      'state': stateJson(_entry(5, more: {'later': 5})),
    },
    'write an open amount': {'call': 'write', 'state': stateJson(two)},
    'write an open part': {'call': 'write', 'state': stateJson(sheet)},
    'write a document without its file': {
      'call': 'write',
      'state': stateJson(document),
    },
    'write a deletion': {'call': 'write', 'state': stateJson(gone)},
    'write a record with names of writings': {
      'call': 'write',
      'state': stateJson(
        document.copyWith(
          writings: {'b': 3, 'a': 0},
          gone: {'z': 1, 'é': 2, '\u{1F600}': 3},
        ),
      ),
    },
    'write a record with one put aside': {
      'call': 'write',
      'state': stateJson(beside),
    },
    'write a deletion that knows more': {
      'call': 'write',
      'state': stateJson(gone.copyWith(over: {'x': 7, 'a': 0})),
    },
    'read a record with one put aside': read(besides),
    'read one put aside with a path of another phone': read(
      put({
        'payload': {'waterMl': 5, 'encryptedFilePath': 'files/b'},
      }),
    ),
    'read one put aside on a day that is none': read(put({'localDay': 'x'})),
    'read one put aside of a newer app': read(put({'kindVersion': 9})),
    'read one put aside without a time': read(put({'updatedAt': null})),
    'read one put aside with an open part that the form does not have': read(
      put({
        'open': {
          'notes': {
            'base': null,
            'sides': [
              {'value': 1, 'updatedAt': 1, 'deviceId': 'a'},
              {'value': 2, 'updatedAt': 1, 'deviceId': 'a'},
            ],
          },
        },
      }),
    ),
    'read what was put aside as no list': read({...besides, 'aside': 5}),
    'read what was put aside as a list of numbers': read({
      ...besides,
      'aside': [5],
    }),
    'read a side with a broken name': read(
      side(open, {
        'writings': ['a'],
      }),
    ),
    'read a deletion that knows more': read({
      ...deleted,
      'over': {'x': 7},
    }, type: 'tombstone'),
    'read a deletion with a broken number': read({
      ...deleted,
      'over': {'x': 7.5},
    }, type: 'tombstone'),
    'read a record with fields nobody knows': read(entry),
    'read an open amount': read(open),
    'read an open part': read(openSheet),
    'read a deletion': read(deleted, type: 'tombstone'),
    'read another id than the row has': read(entry, id: 'r-9'),
    'read another device than the row has': read(entry, deviceId: 'x'),
    'read another time than the row has': read(entry, updatedAt: 1),
    'read a record on a row marked as deleted': read(entry, deletedAt: 1),
    'read a record as a deletion': read({
      ...entry,
      'deletedAtEpochMs': kStartMs,
    }, type: 'tombstone'),
    'read a deletion of another type': read({
      ...deleted,
      'entityType': 'entry',
    }, type: 'tombstone'),
    'read a deletion with a broken tag': read({
      ...deleted,
      'gone': 5,
    }, type: 'tombstone'),
    'read a deletion with a broken name': read({
      ...deleted,
      'gone': {'a': '5'},
    }, type: 'tombstone'),
    'read a record with names of writings': read({
      ...entry,
      'writings': {'b': 2, 'a': 0},
      'gone': <String, int>{},
    }),
    'read a record with a broken name': read({
      ...entry,
      'writings': {'b': -5},
    }),
    'read a record with a broken list of names': read({...entry, 'gone': 'x'}),
    'read a deletion of another time': read(
      deleted,
      type: 'tombstone',
      deletedAt: 5,
    ),
    for (final name in ['form', 'payload', 'localDay', 'recordedAt'])
      'read without $name': read(without(entry, name)),
    'read a document with a path of another phone': read({
      ...sealed(document),
      'payload': {'title': 'scan', 'encryptedFilePath': 'files/b'},
    }),
    'read a form of a newer app': read({...entry, 'form': 'later_form'}),
    'read a kind version of a newer app': read({...entry, 'kindVersion': 9}),
    'read another kind than the form has': read({...entry, 'kind': 'asset'}),
    'read a day that is none': read({...entry, 'localDay': '2026-02-30'}),
    'read an offset that is none': read({...entry, 'utcOffsetMinutes': 2000}),
    'read a natural key that is no text': read({...entry, 'naturalKey': 5}),
    'read an open part that the form does not have': read({
      ...openSheet,
      'open': {'notes': (openSheet['open']! as Json)['waterMl']},
    }),
    'read a choice with one side': read({
      ...open,
      'open': {
        kWholeRecord: {
          'base': null,
          'sides': [
            (((open['open']! as Json)[kWholeRecord]! as Json)['sides']! as List)
                .first,
          ],
        },
      },
    }),
    'read a side without a time': read(side(open, {'updatedAt': null})),
    'read a side of a newer app': read(side(open, {'kindVersion': 9})),
    'read a side on a day that is none': read(side(open, {'localDay': 'x'})),
    for (final (type, format, records) in [
      ('record', 1, true),
      ('record', 2, true),
      ('record', 3, true),
      ('record', 2, false),
      ('tombstone', 1, false),
      ('tombstone', 2, false),
      ('tombstone', 2, true),
      ('tombstone', 3, true),
      ('entry', 1, true),
      ('entry', 2, true),
      ('entry', 0, true),
      ('later', 1, true),
    ])
      'classify $type $format ${records ? 'with' : 'without'} records': {
        'call': 'classify',
        'recordType': type,
        'format': format,
        'records': records,
      },
    for (final (form, version, onServer) in [
      ('finance_entry', 2, null),
      ('finance_entry', 3, 2),
      ('finance_entry', 4, null),
      ('finance_entry', 3, 3),
      ('task', 1, 1),
      ('health_plan', 3, null),
    ])
      'format of $form $version over $onServer': {
        'call': 'writeFormat',
        'form': form,
        'kindVersion': version,
        'onServer': onServer,
      },
    for (final (type, format) in [
      ('record', 2),
      ('record', 3),
      ('entry', 1),
      ('entry', 2),
    ])
      'format of the deletion of $type $format': {
        'call': 'deletionFormat',
        'recordType': type,
        'format': format,
      },
  };
}

void main() {
  final files = {'decisions': _decisions(), 'seals': _seals()};

  if (Platform.environment['WRITE_RECORD_SYNC'] == '1') {
    test('write the shared examples', () {
      void write(
        String name,
        String about,
        String list,
        Iterable<Json> rows, {
        Json more = const {},
      }) {
        final head = {'about': about, ...more};
        File('$_folder/$name.json')
          ..createSync(recursive: true)
          ..writeAsStringSync(
            '{${[for (final e in head.entries) '"${e.key}":${jsonEncode(e.value)}'].join(',')},"$list":[\n'
            '${rows.map(jsonEncode).join(',\n')}\n]}\n',
          );
      }

      write(
        'forms',
        'Every form that can be synced and its rule (L2-230). Read by Dart '
            'and Rust.',
        'forms',
        formTable(),
        more: {'localFields': _localFields},
      );
      for (final MapEntry(key: name, value: calls) in files.entries) {
        write(
          name,
          'Calls and their answers (L2-230), invented content. Read by Dart '
              'and Rust.',
          'examples',
          [
            for (final e in calls.entries)
              {'name': e.key, ...e.value, 'answer': answer(_plain(e.value))},
          ],
        );
      }
    });
    return;
  }

  List<Json> rows(String name, String list) => [
    ...((jsonDecode(File('$_folder/$name.json').readAsStringSync())
                as Json)[list]!
            as List)
        .cast<Json>(),
  ];

  test('the table of forms is the one Rust reads', () {
    expect(exactText(rows('forms', 'forms')), exactText(formTable()));
    final all = jsonDecode(File('$_folder/forms.json').readAsStringSync());
    expect((all as Json)['localFields'], _localFields);
  });

  for (final MapEntry(key: name, value: calls) in files.entries) {
    test('$name: every shared example has its answer', () {
      final all = rows(name, 'examples');
      expect(all.map((e) => e['name']), calls.keys);
      for (final e in all) {
        expect(
          exactText(answer(e)),
          exactText(e['answer']),
          reason: '${e['name']}',
        );
        expect(
          exactText({...e}..remove('answer')),
          exactText({'name': e['name'], ...calls[e['name']]!}),
          reason: '${e['name']}: written with WRITE_RECORD_SYNC=1',
        );
      }
    });
  }
}

/// [v] as it comes out of a file.
Json _plain(Json v) => jsonDecode(jsonEncode(v)) as Json;
