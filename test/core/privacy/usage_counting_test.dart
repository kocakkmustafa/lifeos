// L2-220a: counting of the first month on the phone. Nothing goes without the
// signed-in account's consent, and without it nothing is written; a withdrawal
// closes for good; a phone in use before never counts; only four marks, each once, with the week only.

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/privacy/usage_counting.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/private_preferences_erasure.dart';
import 'package:lifeos/domain/consent/consent.dart';
import 'package:shared_preferences/shared_preferences.dart';

const _a = 'account-one';
const _b = 'account-two';

ConsentEntry _decision(
  bool granted,
  String account, {
  String v = 'usage-v1',
  DateTime? at,
}) => ConsentEntry(
  purpose: ConsentPurpose.usageCount,
  granted: granted,
  textVersion: v,
  scopeVersion: 1,
  decidedAt: at ?? DateTime.utc(2027, 1, 1),
  source: 'consent.center',
  accountId: account,
);

class _Port implements UsageMarkPort {
  final sent = <(String, String, String)>[];
  UsageAnswer Function(UsageMark m) answer = (_) => UsageAnswer.counted;
  bool fail = false;

  /// Nothing left the phone.
  bool unsent = false;
  Future<void> Function()? during;

  @override
  Future<UsageAnswer> send(
    String account,
    UsageMark mark,
    DateTime week,
  ) async {
    if (fail) throw StateError('offline');
    if (unsent) throw UsageNotSent('no_session');
    sent.add((account, mark.wire, UsageCounting.wireDay(week)));
    await during?.call();
    return answer(mark);
  }
}

/// [account] allowed it on the day of its first entry.
UsageState _begun(DateTime at, String account) =>
    UsageCounting.begin(FirstEntry(at: at, account: account), at, account);

void main() {
  // Wednesday 2027-01-13; its week begins Monday 2027-01-11.
  final first = DateTime(2027, 1, 13, 21, 30);

  group('rules', () {
    test('the state begins on the day of the first entry only', () {
      UsageState on(int d, {String? by = _a, bool before = false}) =>
          UsageCounting.begin(
            FirstEntry(at: first, account: by, usedBefore: before),
            first.add(Duration(days: d)),
            _a,
          );
      for (final s in [on(0), on(0, by: null)]) {
        expect(s.firstDay, DateTime.utc(2027, 1, 13));
        expect(s.reached, {UsageMark.firstEntry});
        expect(s.accountDigest, UsageCounting.accountDigest(_a));
      }
      // Later, a day still to come (a wrong clock), another account's, or a
      // phone in use before: never.
      for (final s in [on(1), on(-1), on(0, by: _b), on(0, before: true)]) {
        expect(s.toJson().keys, {'v', 'closed'});
      }
    });

    test('returns count only inside their window', () {
      final s = _begun(first, _a);
      Set<UsageMark> on(int d) =>
          UsageCounting.opened(s, first.add(Duration(days: d)), _a).reached;
      expect(on(0), {UsageMark.firstEntry});
      expect(on(1), {UsageMark.firstEntry, UsageMark.day1});
      expect(on(2), {UsageMark.firstEntry});
      expect(on(6), {UsageMark.firstEntry});
      expect(on(7), contains(UsageMark.day7));
      expect(on(13), contains(UsageMark.day7));
      expect(on(14), {UsageMark.firstEntry});
      expect(on(29), {UsageMark.firstEntry});
      expect(on(30), contains(UsageMark.day30));
      expect(on(36), contains(UsageMark.day30));
      expect(on(37), {UsageMark.firstEntry});
    });

    test('a calendar day counts, not 24 hours', () {
      final s = _begun(first, _a);
      // 00:10 the next day, under three hours later.
      final next = UsageCounting.opened(s, DateTime(2027, 1, 14, 0, 10), _a);
      expect(next.reached, contains(UsageMark.day1));
    });

    test('after day 50 the month is closed and nothing of it is kept', () {
      final s = _begun(first, _a);
      final late = UsageCounting.opened(
        s,
        first.add(const Duration(days: 51)),
        _a,
      );
      expect(late.closed, isTrue);
      expect(late.firstDay, isNull);
      expect(late.reached, isEmpty);
      // A clock set back before the first entry changes nothing.
      expect(
        UsageCounting.opened(s, first.subtract(const Duration(days: 2)), _a),
        same(s),
      );
    });

    test('the week is its Monday', () {
      expect(UsageCounting.cohortWeek(first), DateTime.utc(2027, 1, 11));
      expect(
        UsageCounting.cohortWeek(DateTime(2027, 1, 17, 23)),
        DateTime.utc(2027, 1, 11),
      );
      expect(
        UsageCounting.cohortWeek(DateTime(2027, 1, 11)),
        DateTime.utc(2027, 1, 11),
      );
    });

    test('nothing is due without the own account consent', () {
      final s = _begun(first, _a);
      final none = ConsentSnapshot.empty;
      expect(UsageCounting.due(s, none, _a), isEmpty);
      expect(
        UsageCounting.due(s, ConsentSnapshot([_decision(true, _a)]), null),
        isEmpty,
      );
      expect(
        UsageCounting.due(s, ConsentSnapshot([_decision(true, _b)]), _a),
        isEmpty,
      );
      expect(
        UsageCounting.due(
          s,
          ConsentSnapshot([_decision(true, _a, v: 'usage-v0')]),
          _a,
        ),
        isEmpty,
      );
      expect(UsageCounting.due(s, ConsentSnapshot([_decision(true, _a)]), _a), [
        UsageMark.firstEntry,
      ]);
    });

    test('a withdrawal of the counted account closes for good; of another '
        'not', () {
      final s = _begun(first, _a);
      UsageState under(List<ConsentEntry> log, String who) =>
          UsageCounting.admitted(s, ConsentSnapshot(log), who, first);
      expect(under([_decision(false, _b)], _b).closed, isFalse);
      expect(
        under([_decision(true, _a), _decision(false, _a)], _a).closed,
        isTrue,
      );
      // Taken back and given again: the withdrawal stands.
      expect(
        under([
          _decision(true, _a),
          _decision(false, _a),
          _decision(true, _a),
        ], _a).closed,
        isTrue,
      );
    });

    test('only who allowed it on the day of the first entry goes on, and '
        'only if the first mark went out that day', () {
      final s = _begun(first, _a);
      final yes = ConsentSnapshot([_decision(true, _a)]);
      UsageState on(
        UsageState s,
        int d,
        ConsentSnapshot c, {
        String? who = _a,
      }) => UsageCounting.admitted(s, c, who, first.add(Duration(days: d)));
      final none = ConsentSnapshot.empty;
      expect(on(s, 0, none), same(s));
      expect(on(s, 1, none).closed, isTrue);
      expect(on(s, 1, none).firstDay, isNull);
      // Never sent on its day: whatever the decision's own time says.
      expect(on(s, 1, yes).closed, isTrue);
      final sent = s.copyWith(offered: true, done: {UsageMark.firstEntry});
      expect(on(sent, 1, yes), same(sent));
      expect(on(sent, 7, yes), same(sent));
      // The answer was lost: kept, but the first mark is not sent again.
      final lost = s.copyWith(offered: true);
      expect(on(lost, 0, yes), same(lost));
      expect(on(lost, 1, yes).closed, isFalse);
      expect(on(lost, 1, yes).reached, isEmpty);
      // Signed out or another account: kept, nothing is due.
      expect(on(sent, 1, none, who: null), same(sent));
      expect(on(sent, 1, none, who: _b), same(sent));
      expect(on(s, 1, none, who: null).closed, isTrue);
      expect(on(sent, 51, yes).closed, isTrue);
    });

    test('a return is one of the counted account only', () {
      final s = _begun(first, _a);
      final next = first.add(const Duration(days: 1));
      expect(UsageCounting.opened(s, next, _b), same(s));
      expect(UsageCounting.opened(s, next, null), same(s));
      expect(
        UsageCounting.opened(s, next, _a).reached,
        contains(UsageMark.day1),
      );
    });

    test('the stored form holds dates and a digest, never the account', () {
      final s = _begun(first, _a);
      final json = s.toJson();
      expect(json.toString(), isNot(contains(_a)));
      expect(json.keys.toSet(), {'v', 'firstDay', 'reached', 'account'});
      final more = UsageState.fromJson(s.copyWith(offered: true).toJson());
      expect(more.offered, isTrue);
      final back = UsageState.fromJson(json);
      expect(back.firstDay, s.firstDay);
      expect(back.reached, s.reached);
      expect(back.accountDigest, s.accountDigest);
      expect(
        UsageState.fromJson({
          'reached': ['nope'],
        }).closed,
        isTrue,
      );
      expect(UsageState.fromJson(null).closed, isTrue);
    });
  });

  group('runner', () {
    late _Port port;
    late ConsentSnapshot consent;
    String? account;
    late DateTime now;
    FirstEntry? entry;
    var read = 0;
    var recorded = true;
    var ready = true;
    var asked = 0;

    UsageCountingRunner runner() => UsageCountingRunner(
      port: port,
      consent: () => consent,
      account: () => account,
      firstEntry: () async {
        read++;
        return entry;
      },
      recorded: () async {
        asked++;
        return recorded;
      },
      ready: () => ready,
      clock: () => now,
    );

    setUp(() {
      SharedPreferences.setMockInitialValues({});
      port = _Port();
      consent = ConsentSnapshot.empty;
      account = _a;
      now = first;
      entry = null;
      read = 0;
      recorded = true;
      ready = true;
      asked = 0;
    });

    /// The person confirms a record; the journal holds the first one.
    Future<void> enter(UsageCountingRunner r) {
      entry ??= FirstEntry(at: now, account: account);
      return r.confirmedEntry();
    }

    final yes = ConsentSnapshot([_decision(true, _a)]);
    final day1 = first.add(const Duration(days: 1));

    /// Counted on the first day; day 1 and day 7 reached, not sent yet.
    Future<UsageCountingRunner> twoWaiting() async {
      consent = yes;
      final r = runner();
      await enter(r);
      port.fail = true;
      for (final d in [1, 7]) {
        now = first.add(Duration(days: d));
        await r.opened();
      }
      port.fail = false;
      expect(port.sent.map((m) => m.$2), ['first_entry']);
      return r;
    }

    test('allowed on the day of the first entry: each mark once', () async {
      final r = runner();
      await r.opened();
      await enter(r);
      expect(port.sent, isEmpty);
      consent = yes;
      await r.consentChanged();
      expect(port.sent, [(_a, 'first_entry', '2027-01-11')]);
      now = day1;
      await r.opened();
      await r.opened();
      await r.consentChanged();
      expect(port.sent.map((m) => m.$2), ['first_entry', 'day_1']);
    });

    test('allowed a day later: never counted, the day is gone', () async {
      final r = runner();
      await enter(r);
      now = day1;
      consent = ConsentSnapshot([_decision(true, _a, at: day1)]);
      await r.consentChanged();
      await r.opened();
      expect(port.sent, isEmpty);
      expect((await UsageStateStore.read())!.toJson().keys, {'v', 'closed'});
    });

    test('without a yes nothing is written for the counting', () async {
      final no = [
        ConsentSnapshot.empty,
        ConsentSnapshot([_decision(true, _b)]),
        ConsentSnapshot([_decision(true, _a, v: 'usage-v0')]),
        ConsentSnapshot([_decision(false, _a)]),
        ConsentSnapshot([
          _decision(true, _a),
          _decision(false, _a),
          _decision(true, _a),
        ]),
      ];
      final prefs = await SharedPreferences.getInstance();
      for (final (who, log) in [for (final c in no) (_a, c), (null, yes)]) {
        account = who;
        consent = log;
        final r = runner();
        for (final d in [0, 1, 7, 51]) {
          now = first.add(Duration(days: d));
          await r.opened();
          await enter(r);
          await r.consentChanged();
        }
        expect(prefs.getKeys(), isEmpty);
        expect(read, 0, reason: 'the records are not asked either');
        expect(port.sent, isEmpty);
      }
    });

    test('allowed before any record: nothing is written until there is '
        'one', () async {
      consent = yes;
      final r = runner();
      await r.opened();
      expect(await UsageStateStore.read(), isNull);
      now = day1;
      await enter(r);
      expect(
        (await UsageStateStore.read())!.firstDay,
        DateTime.utc(2027, 1, 14),
      );
    });

    test('taken back while the records are read: nothing is written', () async {
      consent = yes;
      final r = UsageCountingRunner(
        port: port,
        consent: () => consent,
        account: () => account,
        firstEntry: () async {
          consent = ConsentSnapshot([
            _decision(true, _a),
            _decision(false, _a),
          ]);
          return FirstEntry(at: first, account: _a);
        },
        recorded: () async => true,
        ready: () => true,
        clock: () => now,
      );
      await r.confirmedEntry();
      expect(await UsageStateStore.read(), isNull);
      expect(port.sent, isEmpty);
    });

    test('records that cannot be read: nothing is written, and the decision '
        'still goes', () async {
      consent = yes;
      final r = UsageCountingRunner(
        port: port,
        consent: () => consent,
        account: () => account,
        firstEntry: () async => throw StateError('locked'),
        recorded: () async {
          asked++;
          return true;
        },
        ready: () => true,
        clock: () => now,
      );
      await r.opened();
      expect(await UsageStateStore.read(), isNull);
      expect(asked, 1);
    });

    test('before the stores are read nothing is decided or kept', () async {
      ready = false;
      consent = yes;
      final r = runner();
      await r.opened();
      await enter(r);
      expect(await UsageStateStore.read(), isNull);
      expect(read, 0);
      ready = true;
      await r.opened();
      expect((await UsageStateStore.read())!.firstDay, isNotNull);
    });

    test('no mark before the server has the decision; an unsent decision '
        'goes again at each opening', () async {
      consent = yes;
      recorded = false;
      final r = runner();
      await enter(r);
      expect(port.sent, isEmpty);
      recorded = true;
      await r.opened();
      expect(port.sent, hasLength(1));
      consent = ConsentSnapshot([_decision(true, _a), _decision(false, _a)]);
      await r.consentChanged();
      asked = 0;
      await r.opened();
      expect(asked, 1);
      expect(port.sent, hasLength(1));
    });

    test('another phone of the account counts: this one closes; a lost '
        'answer of our own does not', () async {
      consent = yes;
      port.answer = (_) => UsageAnswer.already;
      await enter(runner());
      expect((await UsageStateStore.read())!.closed, isTrue);

      SharedPreferences.setMockInitialValues({});
      port.fail = true;
      final r = runner();
      await enter(r);
      port.fail = false;
      await r.opened();
      final s = (await UsageStateStore.read())!;
      expect(s.closed, isFalse);
      expect(s.done, {UsageMark.firstEntry});
    });

    test('a mark ahead of the server clock is not lost', () async {
      consent = yes;
      final r = runner();
      await enter(r);
      port.answer = (_) => UsageAnswer.tooEarly;
      now = first.add(const Duration(days: 8));
      await r.opened();
      now = day1;
      port.answer = (_) => UsageAnswer.counted;
      await r.opened();
      now = first.add(const Duration(days: 7));
      await r.opened();
      expect((await UsageStateStore.read())!.done, {
        UsageMark.firstEntry,
        UsageMark.day1,
        UsageMark.day7,
      });
    });

    test('the days of one account never go under the consent of '
        'another', () async {
      final r = runner();
      await enter(r);
      account = _b;
      consent = ConsentSnapshot([_decision(true, _b)]);
      await r.consentChanged();
      now = day1;
      await r.opened();
      expect(port.sent, isEmpty);
    });

    test('a withdrawal stops it for good, also after a new grant', () async {
      consent = ConsentSnapshot([_decision(true, _a)]);
      final r = runner();
      await r.opened();
      await enter(r);
      expect(port.sent, hasLength(1));
      consent = ConsentSnapshot([_decision(true, _a), _decision(false, _a)]);
      await r.consentChanged();
      consent = ConsentSnapshot([
        _decision(true, _a),
        _decision(false, _a),
        _decision(true, _a),
      ]);
      now = first.add(const Duration(days: 7));
      await r.opened();
      await r.consentChanged();
      expect(port.sent, hasLength(1));
      expect((await UsageStateStore.read())!.closed, isTrue);
    });

    test('a phone in use before never counts', () async {
      entry = FirstEntry(at: first, account: _a, usedBefore: true);
      consent = yes;
      final r = runner();
      await r.opened();
      await enter(r);
      expect(port.sent, isEmpty);
      expect((await UsageStateStore.read())!.toJson().keys, {'v', 'closed'});
    });

    test('offline: sent at the next opening of the same day', () async {
      consent = ConsentSnapshot([_decision(true, _a)]);
      final r = runner();
      port.fail = true;
      await r.opened();
      await enter(r);
      expect(port.sent, isEmpty);
      port.fail = false;
      await r.opened();
      expect(port.sent, [(_a, 'first_entry', '2027-01-11')]);
    });

    test('the first mark not sent on its day: never counted, or only who came '
        'back would be added', () async {
      consent = yes;
      port.unsent = true;
      final r = runner();
      await enter(r);
      expect((await UsageStateStore.read())!.offered, isFalse);
      port.unsent = false;
      now = day1;
      await r.opened();
      expect(port.sent, isEmpty);
      expect((await UsageStateStore.read())!.toJson().keys, {'v', 'closed'});
    });

    test('the answer to the first mark was lost: the return goes, and closes '
        'when the server has no first mark', () async {
      consent = yes;
      port.fail = true;
      final r = runner();
      await enter(r);
      port
        ..fail = false
        ..answer = (_) => UsageAnswer.refused;
      now = day1;
      await r.opened();
      expect(port.sent.map((m) => m.$2), ['day_1']);
      expect((await UsageStateStore.read())!.closed, isTrue);
    });

    test('an entry belongs to the account it was made in', () async {
      // Entered by one account; the other allows it the same day.
      entry = FirstEntry(at: first, account: _a);
      account = _b;
      consent = ConsentSnapshot([_decision(true, _b)]);
      final r = runner();
      await r.consentChanged();
      await r.opened();
      expect(port.sent, isEmpty);
      expect((await UsageStateStore.read())!.closed, isTrue);
    });

    test('another account opening the app is no return', () async {
      consent = yes;
      final r = runner();
      await enter(r);
      account = _b;
      now = day1;
      await r.opened();
      account = _a;
      now = first.add(const Duration(days: 2));
      await r.opened();
      expect(port.sent.map((m) => m.$2), ['first_entry']);
    });

    test('a flight to another time zone does not end it', () async {
      // The decision's time is 23:59 of the day before, or 00:01 of the next.
      for (final at in [DateTime(2027, 1, 12, 23, 59), DateTime(2027, 1, 14)]) {
        SharedPreferences.setMockInitialValues({});
        port.sent.clear();
        now = first;
        consent = ConsentSnapshot([_decision(true, _a, at: at)]);
        final r = runner();
        await enter(r);
        now = day1;
        await r.opened();
        expect(port.sent.map((m) => m.$2), ['first_entry', 'day_1']);
      }
    });

    test('an account removed from this phone leaves only "closed"', () async {
      consent = yes;
      final r = runner();
      await enter(r);
      await BackupLifecycle.wipe(() => UsageStateStore.forget(_b));
      expect((await UsageStateStore.read())!.firstDay, isNotNull);
      await BackupLifecycle.wipe(() => UsageStateStore.forget(_a));
      expect((await UsageStateStore.read())!.toJson().keys, {'v', 'closed'});
    });

    test('taken back on another phone, or no new person: closed', () async {
      consent = yes;
      for (final a in [UsageAnswer.consentRequired, UsageAnswer.refused]) {
        SharedPreferences.setMockInitialValues({});
        port.sent.clear();
        port.answer = (_) => a;
        final r = runner();
        await enter(r);
        await r.opened();
        expect(port.sent, hasLength(1));
        expect((await UsageStateStore.read())!.closed, isTrue, reason: a.name);
      }
    });

    test('the marks of this phone never go to another account', () async {
      consent = ConsentSnapshot([_decision(true, _a), _decision(true, _b)]);
      final r = runner();
      await r.opened();
      await enter(r);
      account = _b;
      now = first.add(const Duration(days: 1));
      await r.opened();
      await r.consentChanged();
      expect(port.sent, [(_a, 'first_entry', '2027-01-11')]);
    });

    test('a withdrawal while a mark is under way stops the next', () async {
      final r = await twoWaiting();
      port.during = () async => consent = ConsentSnapshot([
        _decision(true, _a),
        _decision(false, _a),
        _decision(true, _a),
      ]);
      await r.opened();
      expect(port.sent.map((m) => m.$2), ['first_entry', 'day_1']);
      expect((await UsageStateStore.read())!.closed, isTrue);
    });

    test('another account while a mark is under way gets none', () async {
      final r = await twoWaiting();
      consent = ConsentSnapshot([_decision(true, _a), _decision(true, _b)]);
      port.during = () async => account = _b;
      await r.opened();
      expect(port.sent.map((m) => (m.$1, m.$2)), [
        (_a, 'first_entry'),
        (_a, 'day_1'),
      ]);
    });

    test('a clock set back sends nothing and closes nothing', () async {
      consent = ConsentSnapshot([_decision(true, _a)]);
      final r = runner();
      port.fail = true;
      await enter(r);
      port.fail = false;
      now = first.subtract(const Duration(days: 9));
      await r.opened();
      await r.consentChanged();
      expect(port.sent, isEmpty);
      now = first.add(const Duration(days: 1));
      await r.opened();
      // The first mark is not sent again on a later day.
      expect(port.sent.map((s) => s.$2), ['day_1']);
    });

    test('a consent given after the month sends nothing', () async {
      final r = runner();
      await enter(r);
      now = first.add(const Duration(days: 51));
      consent = ConsentSnapshot([_decision(true, _a)]);
      await r.consentChanged();
      expect(port.sent, isEmpty);
    });

    test('erased while a mark is under way: nothing is written back', () async {
      consent = ConsentSnapshot([_decision(true, _a)]);
      final r = runner();
      port.during = () async =>
          (await SharedPreferences.getInstance()).remove(UsageStateStore.key);
      await enter(r);
      expect(port.sent, hasLength(1));
      expect(await UsageStateStore.read(), isNull);
    });

    test('while the private data is erased nothing is stored', () async {
      consent = yes;
      final r = runner();
      await BackupLifecycle.wipe(r.confirmedEntry);
      expect(await UsageStateStore.read(), isNull);
      await enter(r);
      expect(await UsageStateStore.read(), isNotNull);
    });

    test('an erasure of the private data takes the days with it', () async {
      consent = yes;
      final r = runner();
      await enter(r);
      expect((await UsageStateStore.read())!.firstDay, isNotNull);
      await BackupLifecycle.wipe(PrivatePreferencesErasure.wipe);
      expect(await UsageStateStore.read(), isNull);
    });

    test('signed out: nothing is sent', () async {
      account = null;
      final r = runner();
      await r.opened();
      await enter(r);
      expect(port.sent, isEmpty);
    });
  });
}
