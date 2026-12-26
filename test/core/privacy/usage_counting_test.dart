// L2-220a: counting of the first month on the phone. Nothing goes without the
// signed-in account's consent; a withdrawal closes for good; a phone in use
// before never counts; only four marks, each once, with the week only.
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
  Future<void> Function()? during;

  @override
  Future<UsageAnswer> send(
    String account,
    UsageMark mark,
    DateTime week,
  ) async {
    if (fail) throw StateError('offline');
    sent.add((account, mark.wire, UsageCounting.wireDay(week)));
    await during?.call();
    return answer(mark);
  }
}

void main() {
  // Wednesday 2027-01-13; its week begins Monday 2027-01-11.
  final first = DateTime(2027, 1, 13, 21, 30);

  group('rules', () {
    test('the first entry is the first one only', () {
      var s = UsageCounting.entry(UsageState.empty, first, _a);
      expect(s.firstDay, DateTime.utc(2027, 1, 13));
      expect(s.reached, {UsageMark.firstEntry});
      s = UsageCounting.entry(s, first.add(const Duration(days: 2)), _a);
      expect(s.firstDay, DateTime.utc(2027, 1, 13));
    });

    test('returns count only inside their window', () {
      final s = UsageCounting.entry(UsageState.empty, first, _a);
      Set<UsageMark> on(int d) =>
          UsageCounting.opened(s, first.add(Duration(days: d))).reached;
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
      final s = UsageCounting.entry(UsageState.empty, first, _a);
      // 00:10 the next day, under three hours later.
      final next = UsageCounting.opened(s, DateTime(2027, 1, 14, 0, 10));
      expect(next.reached, contains(UsageMark.day1));
    });

    test('after day 50 the month is closed and nothing of it is kept', () {
      final s = UsageCounting.entry(UsageState.empty, first, _a);
      final late = UsageCounting.opened(s, first.add(const Duration(days: 51)));
      expect(late.closed, isTrue);
      expect(late.firstDay, isNull);
      expect(late.reached, isEmpty);
      // A clock set back before the first entry changes nothing.
      expect(
        UsageCounting.opened(s, first.subtract(const Duration(days: 2))),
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
      final s = UsageCounting.entry(UsageState.empty, first, _a);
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
      final s = UsageCounting.entry(UsageState.empty, first, _a);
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

    test('only who allowed it by the day of the first entry goes on', () {
      final s = UsageCounting.entry(UsageState.empty, first, _a);
      UsageState on(int d, List<ConsentEntry> log, {String? who = _a}) =>
          UsageCounting.admitted(
            s,
            ConsentSnapshot(log),
            who,
            first.add(Duration(days: d)),
          );
      final sameDay = _decision(true, _a, at: DateTime(2027, 1, 13, 23, 59));
      final nextDay = _decision(true, _a, at: DateTime(2027, 1, 14, 0, 1));
      expect(on(0, const []), same(s));
      expect(on(1, const []).closed, isTrue);
      expect(on(1, const []).firstDay, isNull);
      expect(on(1, [sameDay]), same(s));
      expect(on(1, [nextDay]).closed, isTrue);
      expect(on(7, [sameDay]), same(s));
      // Signed out or another account: kept, nothing decided about it.
      expect(on(1, const [], who: null), same(s));
      expect(on(1, const [], who: _b), same(s));
      expect(on(51, [sameDay]).closed, isTrue);
    });

    test('an entry made signed out belongs to the first account of the '
        'day', () {
      final s = UsageCounting.entry(UsageState.empty, first, null);
      expect(s.accountDigest, isNull);
      final none = ConsentSnapshot.empty;
      expect(
        UsageCounting.admitted(s, none, _a, first).accountDigest,
        UsageCounting.accountDigest(_a),
      );
      final next = first.add(const Duration(days: 1));
      expect(UsageCounting.admitted(s, none, null, next).closed, isTrue);
    });

    test('the stored form holds dates and a digest, never the account', () {
      final s = UsageCounting.entry(UsageState.empty, first, _a);
      final json = s.toJson();
      expect(json.toString(), isNot(contains(_a)));
      expect(json.keys.toSet(), {'v', 'firstDay', 'reached', 'account'});
      expect(
        UsageState.fromJson(s.copyWith(offered: true).toJson()).offered,
        isTrue,
      );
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
    var inUse = false;
    var recorded = true;
    var ready = true;
    var asked = 0;

    UsageCountingRunner runner() => UsageCountingRunner(
      port: port,
      consent: () => consent,
      account: () => account,
      wasInUse: () => inUse,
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
      inUse = false;
      recorded = true;
      ready = true;
      asked = 0;
    });

    final yes = ConsentSnapshot([_decision(true, _a)]);
    final day1 = first.add(const Duration(days: 1));

    /// First entry and day 1 reached with consent, nothing sent yet.
    Future<UsageCountingRunner> twoWaiting() async {
      consent = yes;
      final r = runner();
      port.fail = true;
      await r.confirmedEntry();
      now = day1;
      await r.opened();
      port.fail = false;
      expect(port.sent, isEmpty);
      return r;
    }

    test('allowed on the day of the first entry: each mark once', () async {
      final r = runner();
      await r.opened();
      await r.confirmedEntry();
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
      await r.confirmedEntry();
      now = day1;
      consent = ConsentSnapshot([_decision(true, _a, at: day1)]);
      await r.consentChanged();
      await r.opened();
      expect(port.sent, isEmpty);
      expect((await UsageStateStore.read())!.toJson().keys, {'v', 'closed'});
    });

    test('before the stores are read nothing is decided or kept', () async {
      ready = false;
      final r = runner();
      await r.opened();
      await r.confirmedEntry();
      expect(await UsageStateStore.read(), isNull);
      ready = true;
      inUse = true;
      await r.opened();
      expect((await UsageStateStore.read())!.existing, isTrue);
    });

    test('no mark before the server has the decision; an unsent decision '
        'goes again at each opening', () async {
      consent = yes;
      recorded = false;
      final r = runner();
      await r.confirmedEntry();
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
      await runner().confirmedEntry();
      expect((await UsageStateStore.read())!.closed, isTrue);

      SharedPreferences.setMockInitialValues({});
      port.fail = true;
      final r = runner();
      await r.confirmedEntry();
      port.fail = false;
      await r.opened();
      final s = (await UsageStateStore.read())!;
      expect(s.closed, isFalse);
      expect(s.done, {UsageMark.firstEntry});
    });

    test('a mark ahead of the server clock is not lost', () async {
      consent = yes;
      final r = runner();
      await r.confirmedEntry();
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
      await r.confirmedEntry();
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
      await r.confirmedEntry();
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
      inUse = true;
      consent = ConsentSnapshot([_decision(true, _a)]);
      final r = runner();
      await r.opened();
      // Stays decided even when the first screens are done later.
      inUse = false;
      await r.confirmedEntry();
      expect(port.sent, isEmpty);
      expect((await UsageStateStore.read())!.existing, isTrue);
    });

    test('offline: kept and sent at the next opening', () async {
      consent = ConsentSnapshot([_decision(true, _a)]);
      final r = runner();
      port.fail = true;
      await r.opened();
      await r.confirmedEntry();
      expect(port.sent, isEmpty);
      port.fail = false;
      await r.opened();
      expect(port.sent, [(_a, 'first_entry', '2027-01-11')]);
    });

    test('taken back on another phone, or no new person: closed', () async {
      consent = yes;
      for (final a in [UsageAnswer.consentRequired, UsageAnswer.refused]) {
        SharedPreferences.setMockInitialValues({});
        port.sent.clear();
        port.answer = (_) => a;
        final r = runner();
        await r.confirmedEntry();
        await r.opened();
        expect(port.sent, hasLength(1));
        expect((await UsageStateStore.read())!.closed, isTrue, reason: a.name);
      }
    });

    test('the marks of this phone never go to another account', () async {
      consent = ConsentSnapshot([_decision(true, _a), _decision(true, _b)]);
      final r = runner();
      await r.opened();
      await r.confirmedEntry();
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
      expect(port.sent, [(_a, 'first_entry', '2027-01-11')]);
      expect((await UsageStateStore.read())!.closed, isTrue);
    });

    test('another account while a mark is under way gets none', () async {
      final r = await twoWaiting();
      consent = ConsentSnapshot([_decision(true, _a), _decision(true, _b)]);
      port.during = () async => account = _b;
      await r.opened();
      expect(port.sent, [(_a, 'first_entry', '2027-01-11')]);
    });

    test('a clock set back sends nothing and closes nothing', () async {
      consent = ConsentSnapshot([_decision(true, _a)]);
      final r = runner();
      port.fail = true;
      await r.confirmedEntry();
      port.fail = false;
      now = first.subtract(const Duration(days: 9));
      await r.opened();
      await r.consentChanged();
      expect(port.sent, isEmpty);
      now = first.add(const Duration(days: 1));
      await r.opened();
      expect(port.sent.map((s) => s.$2), ['first_entry', 'day_1']);
    });

    test('a consent given after the month sends nothing', () async {
      final r = runner();
      await r.confirmedEntry();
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
      await r.confirmedEntry();
      expect(port.sent, hasLength(1));
      expect(await UsageStateStore.read(), isNull);
    });

    test('while the private data is erased nothing is stored', () async {
      final r = runner();
      await BackupLifecycle.wipe(r.confirmedEntry);
      expect(await UsageStateStore.read(), isNull);
      await r.confirmedEntry();
      expect(await UsageStateStore.read(), isNotNull);
    });

    test('an erasure of the private data takes the days with it', () async {
      final r = runner();
      await r.confirmedEntry();
      expect((await UsageStateStore.read())!.firstDay, isNotNull);
      await BackupLifecycle.wipe(PrivatePreferencesErasure.wipe);
      expect(await UsageStateStore.read(), isNull);
    });

    test('signed out: nothing is sent', () async {
      account = null;
      final r = runner();
      await r.opened();
      await r.confirmedEntry();
      expect(port.sent, isEmpty);
    });
  });
}
