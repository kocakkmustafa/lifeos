// L2-190: the outside meaning service behind the account's own consent.
// Nothing reaches the service without that consent, from another account,
// from the guest, or after a withdrawal; a withdrawal drops the vectors and
// asks the service to forget the account. Made-up records only.
import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:drift/drift.dart' hide isNull, isNotNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/search/meaning/fake_meaning_provider.dart';
import 'package:lifeos/core/search/meaning/meaning_consent_control.dart';
import 'package:lifeos/core/search/meaning/meaning_provider.dart';
import 'package:lifeos/core/search/record_search.dart';
import 'package:lifeos/core/search/search_index.dart';
import 'package:lifeos/core/search/search_plan.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/search/meaning_consent_store.dart';

/// The stand-in, with a way to hold a call open and to fail [forget].
class _Held implements MeaningProvider {
  final inner = FakeMeaningProvider();
  Completer<void>? hold;
  bool failEmbed = false;
  bool throwAtOnce = false;
  bool shortAnswer = false;
  bool failForget = false;
  bool hangForget = false;
  String? country;
  final started = <String>[];

  @override
  String get modelId => inner.modelId;
  @override
  int get dimensions => inner.dimensions;
  @override
  String get recipient => inner.recipient;
  @override
  String get countryCode => country ?? inner.countryCode;

  @override
  Future<List<Float32List>> embed(
    List<String> texts, {
    required String account,
  }) {
    started.add(account);
    if (throwAtOnce) throw StateError('not ready');
    return _answer(texts, account);
  }

  Future<List<Float32List>> _answer(List<String> texts, String account) async {
    final out = await inner.embed(texts, account: account);
    final h = hold;
    if (h != null) await h.future;
    if (failEmbed) throw StateError('down');
    return shortAnswer ? out.sublist(1) : out;
  }

  @override
  Future<void> forget(String account) async {
    if (failForget) throw StateError('down');
    if (hangForget) await Completer<void>().future;
    await inner.forget(account);
  }
}

void main() {
  late AppDatabase db;
  late DatabaseSearchRecordSource source;
  late SearchIndex index;
  late _Held provider;
  late Map<String, bool> consent;
  late Map<String, String> owed;
  late Set<String> erased;
  late RemoteMeaningEmbedder gate;
  var clock = 0;
  var now = DateTime.utc(2026, 12, 27);

  Future<void> add(String id, String owner, Map<String, Object?> payload) => db
      .into(db.records)
      .insert(
        RecordsCompanion.insert(
          id: id,
          ownerRef: Value(owner),
          sourceRef: 'new/$id',
          kind: 'event',
          kindVersion: 2,
          occurredAt: 0,
          recordedAt: 1,
          localDay: '2026-12-20',
          utcOffsetMinutes: 180,
          source: 'test',
          payload: jsonEncode(payload),
        ),
      );

  RemoteMeaningEmbedder embedder() => RemoteMeaningEmbedder(
    provider,
    activeAccount: () {
      final s = ScopeService.currentScope();
      return s == ScopeService.guestScope
          ? null
          : RecordErasureHook.ownerRefOfScope(s);
    },
    generation: () => ScopeService.generation,
    allowed: (account) =>
        RecordErasureHook.currentOwnerRef() == account &&
        (consent[account] ?? false),
    limit: const Duration(milliseconds: 40),
    clock: () => now,
  );

  MeaningConsentControl control() => MeaningConsentControl(
    provider: provider,
    isGranted: (scope) =>
        consent[RecordErasureHook.ownerRefOfScope(scope)] ?? false,
    grantedBefore: (scope) =>
        consent[RecordErasureHook.ownerRefOfScope(scope)] ?? false,
    grantStore: (scope) async =>
        consent[RecordErasureHook.ownerRefOfScope(scope)] = true,
    withdrawStore: (scope) async {
      consent[RecordErasureHook.ownerRefOfScope(scope)] = false;
      return owed[scope] = 't${clock++}';
    },
    deleteMeaning: () => index.deleteMeaning(),
    idle: gate.idle,
    owedSince: (scope) => owed[scope],
    forgotten: (scope, at) async {
      if (owed[scope] == at) owed.remove(scope);
    },
    owners: () => [...owed.keys],
    erasedOwed: () async => {for (final a in erased) a: 0},
    erasedPaid: (account, _) async => erased.remove(account),
    limit: const Duration(milliseconds: 40),
  );

  Future<List<String>> search(String raw, {String owner = 'acct:a'}) async => [
    for (final hit in await searchRecords(
      index,
      raw: raw,
      now: DateTime(2026, 12, 24),
      owner: owner,
      enabledMask: SearchSensitive.all,
      meaning: true,
    ))
      hit.ref,
  ];

  setUp(() async {
    BackupLifecycle.debugResetForTesting();
    ScopeService.setCurrentUserId('a');
    db = AppDatabase.forTesting(NativeDatabase.memory());
    await add('car', 'acct:a', {
      'title': 'Araba servisi',
      'note': 'Yağ değişimi',
    });
    await add('carB', 'acct:b', {'title': 'Araba yıkama', 'note': 'Köpük'});
    source = DatabaseSearchRecordSource(db);
    provider = _Held();
    consent = {};
    owed = {};
    erased = {};
    gate = embedder();
    index = SearchIndex(
      source,
      activeOwner: RecordErasureHook.currentOwnerRef,
      meaning: gate,
    );
  });

  tearDown(() async {
    index.dispose();
    await source.close();
    await db.close();
    ScopeService.setCurrentUserId(null);
  });

  test('unanswered consent: nothing is sent, the words only', () async {
    expect(await search('otomobil'), isEmpty);
    expect(await search('araba'), ['car']);
    expect(provider.inner.totalCalls, 0);
    expect(index.debugMeaning!.debugVectorCount, 0);
  });

  test('consent given: found by the service, for this account only', () async {
    consent['acct:a'] = true;
    expect(await search('otomobil'), ['car']);
    expect(provider.started, everyElement('acct:a'));
    // Only the documents of this owner were handed over (one record) plus
    // the query.
    expect(provider.inner.textsFor('acct:a'), 2);
    expect(provider.inner.textsFor('acct:b'), 0);
  });

  test('another account\'s consent does not open it', () async {
    consent['acct:b'] = true;
    expect(await search('otomobil'), isEmpty);
    expect(provider.inner.totalCalls, 0);
  });

  test('the guest is never let through', () async {
    ScopeService.setCurrentUserId(null);
    consent['guest'] = true;
    expect(await search('otomobil', owner: 'guest'), isEmpty);
    expect(provider.inner.totalCalls, 0);
  });

  test('an account change while the service answers keeps nothing', () async {
    consent['acct:a'] = true;
    consent['acct:b'] = true;
    provider.hold = Completer<void>();
    final pending = search('otomobil');
    await pumpEventQueue();
    expect(provider.started, ['acct:a']);
    // A to B and back to A while the call is open.
    ScopeService.setCurrentUserId('b');
    ScopeService.setCurrentUserId('a');
    provider.hold!.complete();
    expect(await pending, isNot(contains('car')));
    expect(index.debugMeaning!.debugVectorCount, 0);
  });

  test('the embedder itself refuses vectors after an account change', () async {
    // The index drops on an account change too; this is the gate's own check.
    consent['acct:a'] = true;
    provider.hold = Completer<void>();
    final pending = embedder().embed(['Araba servisi']);
    await pumpEventQueue();
    ScopeService.setCurrentUserId('b');
    ScopeService.setCurrentUserId('a');
    provider.hold!.complete();
    await expectLater(pending, throwsA(isA<MeaningRefused>()));
  });

  group('the consent is asked once it can be told', () {
    late Completer<void> read;
    late RemoteMeaningEmbedder waiting;

    setUp(() {
      read = Completer<void>();
      consent['acct:a'] = true;
      consent['acct:b'] = true;
      waiting = RemoteMeaningEmbedder(
        provider,
        activeAccount: RecordErasureHook.currentOwnerRef,
        generation: () => ScopeService.generation,
        allowed: (account) => read.isCompleted && (consent[account] ?? false),
        ready: () => read.future,
        limit: const Duration(milliseconds: 40),
        clock: () => now,
      );
    });

    test('nothing is sent before, and the answer comes after', () async {
      final pending = waiting.embed(['Araba servisi']);
      await pumpEventQueue();
      expect(provider.started, isEmpty);
      read.complete();
      expect(await pending, hasLength(1));
      expect(provider.started, ['acct:a']);
    });

    test('another account, or a withdrawal, meanwhile: nothing is '
        'sent', () async {
      for (final change in [
        () => ScopeService.setCurrentUserId('b'),
        () {
          ScopeService.setCurrentUserId('b');
          ScopeService.setCurrentUserId('a');
        },
        () => consent['acct:a'] = false,
      ]) {
        ScopeService.setCurrentUserId('a');
        read = Completer<void>();
        final refused = expectLater(
          waiting.embedAll(['Araba servisi']),
          throwsA(isA<MeaningRefused>()),
        );
        change();
        read.complete();
        await refused;
      }
      expect(provider.started, isEmpty);
    });

    test('never told: given up, and not waited for again at once', () async {
      await expectLater(
        waiting.embed(['Araba']),
        throwsA(isA<MeaningRefused>()),
      );
      read.complete();
      await expectLater(
        waiting.embed(['Araba']),
        throwsA(isA<MeaningRefused>()),
      );
      now = now.add(const Duration(minutes: 2));
      expect(await waiting.embed(['Araba']), hasLength(1));
      expect(provider.started, ['acct:a']);
    });
  });

  test('a withdrawal while the service answers keeps nothing', () async {
    consent['acct:a'] = true;
    provider.hold = Completer<void>();
    final pending = search('otomobil');
    await pumpEventQueue();
    consent['acct:a'] = false;
    provider.hold!.complete();
    expect(await pending, isEmpty);
    expect(index.debugMeaning!.debugVectorCount, 0);
  });

  test('withdraw: gate closed, vectors gone, the service forgets', () async {
    consent['acct:a'] = true;
    expect(await search('otomobil'), ['car']);
    expect(index.debugMeaning!.debugVectorCount, 1);
    expect(index.debugMeaning!.debugQueryCount, 1);

    final c = control();
    expect(c.granted, isTrue);
    expect(await c.withdraw(), MeaningConsentOutcome.done);
    expect(consent['acct:a'], isFalse);
    expect(c.granted, isFalse);
    expect(index.debugMeaning!.debugVectorCount, 0);
    expect(index.debugMeaning!.debugQueryCount, 0);
    expect(provider.inner.forgotten, {'acct:a'});

    final before = provider.started.length;
    expect(await search('otomobil'), isEmpty);
    // The words still work.
    expect(await search('araba'), ['car']);
    expect(provider.started.length, before);
  });

  test('the deletion is asked for after calls already on their way', () async {
    consent['acct:a'] = true;
    provider.hold = Completer<void>();
    final pending = search('otomobil');
    await pumpEventQueue();
    expect(provider.started, ['acct:a']);
    final withdrawn = control().withdraw();
    await pumpEventQueue();
    // Stored and dropped at once, but the service is not asked yet.
    expect(consent['acct:a'], isFalse);
    expect(provider.inner.forgotten, isEmpty);
    provider.hold!.complete();
    expect(await withdrawn, MeaningConsentOutcome.done);
    expect(await pending, isEmpty);
    // The call that was on its way did not come after the deletion.
    expect(provider.inner.forgotten, {'acct:a'});
    expect(provider.inner.callsFor('acct:a'), 0);
  });

  test('a late confirmation does not clear a newer owed deletion', () async {
    consent['acct:a'] = true;
    provider.failForget = true;
    final c = control();
    expect(await c.withdraw(), MeaningConsentOutcome.forgetPending);
    final first = owed['a'];
    // Given and withdrawn again before the first deletion is confirmed.
    await c.grant();
    expect(await c.withdraw(), MeaningConsentOutcome.forgetPending);
    expect(owed['a'], isNot(first));
    provider.failForget = false;
    // The first withdrawal's confirmation names the first time only.
    await control().forgotten('a', first!);
    expect(owed['a'], isNotNull);
    await c.retryForget();
    expect(owed, isEmpty);
  });

  test('a deletion the service did not confirm is asked again', () async {
    consent['acct:a'] = true;
    provider.failForget = true;
    final c = control();
    expect(await c.withdraw(), MeaningConsentOutcome.forgetPending);
    expect(consent['acct:a'], isFalse);
    expect(owed.keys, ['a']);
    expect(provider.inner.forgotten, isEmpty);
    // Another account opens the section: A's deletion is not asked for it.
    ScopeService.setCurrentUserId('b');
    provider.failForget = false;
    await c.retryForget();
    expect(provider.inner.forgotten, isEmpty);
    ScopeService.setCurrentUserId('a');
    await c.retryForget();
    expect(provider.inner.forgotten, {'acct:a'});
    expect(owed, isEmpty);
  });

  test('a withdrawal that cannot be stored still drops the vectors', () async {
    consent['acct:a'] = true;
    expect(await search('otomobil'), ['car']);
    final c = MeaningConsentControl(
      provider: provider,
      isGranted: (_) => true,
      grantedBefore: (_) => true,
      grantStore: (_) async {},
      withdrawStore: (_) async => throw StateError('closed'),
      deleteMeaning: () => index.deleteMeaning(),
      idle: gate.idle,
      owedSince: (_) => null,
      forgotten: (_, _) async {},
      owners: () => const [],
      erasedOwed: () async => const {},
      erasedPaid: (_, _) async {},
    );
    expect(await c.withdraw(), MeaningConsentOutcome.failed);
    expect(index.debugMeaning!.debugVectorCount, 0);
    expect(provider.inner.forgotten, isEmpty);
  });

  test('a service that does not answer: the words, after the limit', () async {
    consent['acct:a'] = true;
    provider.hold = Completer<void>();
    expect(await search('araba'), ['car']);
    expect(provider.started, hasLength(1));
    expect(index.debugMeaning!.debugVectorCount, 0);
    // Not sent again while the call is still open.
    expect(await search('araba'), ['car']);
    expect(provider.started, hasLength(1));
    // Used once it answers: only the question is asked.
    provider.hold!.complete();
    provider.hold = null;
    expect(await search('otomobil'), ['car']);
    expect(provider.started, hasLength(2));
  });

  test('a clock set back does not keep the service paused', () async {
    consent['acct:a'] = true;
    expect(await search('araba'), ['car']);
    // A question without an answer makes the service rest.
    provider.hold = Completer<void>();
    expect(await search('otomobil'), isEmpty);
    provider.hold!.complete();
    provider.hold = null;
    expect(await search('otomobil'), isEmpty);
    now = now.subtract(const Duration(days: 1));
    expect(await search('otomobil'), ['car']);
  });

  test('a question without an answer: the words after the limit, and the '
      'service rests', () async {
    consent['acct:a'] = true;
    expect(await search('araba'), ['car']);
    provider.hold = Completer<void>();
    expect(await search('araba servisi'), ['car']);
    final asked = provider.started.length;
    expect(await search('araba servisi'), ['car']);
    expect(provider.started, hasLength(asked));
    provider.hold!.complete();
    provider.hold = null;
    now = now.add(const Duration(minutes: 1));
    expect(await search('otomobil'), ['car']);
    expect(provider.started, hasLength(asked + 1));
  });

  group('vectors that take longer than the limit', () {
    /// Begins them and gives the words of the search that did.
    Future<void> begin() async {
      consent['acct:a'] = true;
      provider.hold = Completer<void>();
      expect(await search('araba'), ['car']);
      expect(provider.started, ['acct:a']);
      expect(index.debugMeaning!.building, isTrue);
    }

    Future<void> end() async {
      provider.hold!.complete();
      provider.hold = null;
      await pumpEventQueue();
      expect(index.debugMeaning!.building, isFalse);
    }

    test('are used when they are there, without a second sending', () async {
      await begin();
      await end();
      expect(index.debugMeaning!.debugVectorCount, 1);
      // No rest: the clock did not move.
      expect(await search('otomobil'), ['car']);
      // One document and one question.
      expect(provider.inner.callsFor('acct:a'), 2);
      expect(provider.inner.textsFor('acct:a'), 2);
    });

    test('searches meanwhile give the words and send nothing', () async {
      await begin();
      final both = await Future.wait([search('araba'), search('otomobil')]);
      expect(both, [
        ['car'],
        <String>[],
      ]);
      expect(provider.started, ['acct:a']);
      await end();
      expect(await search('otomobil'), ['car']);
    });

    test('a record changed meanwhile: made again, one at a time', () async {
      await begin();
      await add('oil', 'acct:a', {'title': 'Araba', 'note': 'Lastik'});
      expect(await search('araba'), unorderedEquals(['car', 'oil']));
      expect(provider.started, ['acct:a'], reason: 'the first still runs');
      await end();
      expect(index.debugMeaning!.debugVectorCount, 0, reason: 'of before');
      expect(await search('otomobil'), unorderedEquals(['car', 'oil']));
      expect(index.debugMeaning!.debugVectorCount, 2);
    });

    test('another account meanwhile: nothing is kept for it', () async {
      await begin();
      consent['acct:b'] = true;
      ScopeService.setCurrentUserId('b');
      expect(await search('otomobil', owner: 'acct:b'), isEmpty);
      await end();
      expect(index.debugMeaning!.debugVectorCount, 0);
      expect(await search('otomobil', owner: 'acct:b'), ['carB']);
      expect(provider.inner.textsFor('acct:b'), 2);
    });

    test('withdrawn meanwhile: nothing is kept, also when given again at '
        'once', () async {
      await begin();
      final c = control();
      expect(await c.withdraw(), MeaningConsentOutcome.forgetPending);
      await c.grant();
      await end();
      expect(index.debugMeaning!.debugVectorCount, 0);
    });

    test('that fail when nobody waits any more: the service rests', () async {
      await begin();
      provider.failEmbed = true;
      await end();
      provider.failEmbed = false;
      expect(await search('otomobil'), isEmpty);
      expect(provider.started, hasLength(1));
      now = now.add(const Duration(minutes: 1));
      expect(await search('otomobil'), ['car']);
    });

    test('and are of a record changed since: not sent again before the pause, '
        'then used', () async {
      await begin();
      now = now.add(const Duration(seconds: 8));
      await add('oil', 'acct:a', {'title': 'Araba', 'note': 'Lastik'});
      await search('araba');
      await end();
      expect(await search('otomobil'), isEmpty);
      expect(provider.started, hasLength(1));
      now = now.add(const Duration(minutes: 1));
      expect(await search('otomobil'), unorderedEquals(['car', 'oil']));
      expect(provider.started, hasLength(3));
    });

    test('and still fit: the question is asked at once', () async {
      await begin();
      now = now.add(const Duration(seconds: 8));
      await end();
      expect(await search('otomobil'), ['car']);
      expect(provider.started, hasLength(2));
    });

    test('an index closed meanwhile keeps nothing', () async {
      await begin();
      index.dispose();
      await end();
      expect(index.debugMeaning!.debugVectorCount, 0);
    });

    test('a wipe meanwhile: nothing is kept', () async {
      await begin();
      await BackupLifecycle.wipe(() async {});
      await end();
      expect(index.debugMeaning!.debugVectorCount, 0);
    });
  });

  for (final (name, fail) in [
    ('failed', (_Held p, bool on) => p.failEmbed = on),
    ('failed at once', (_Held p, bool on) => p.throwAtOnce = on),
    ('came incomplete', (_Held p, bool on) => p.shortAnswer = on),
  ]) {
    test('vectors that $name: the service rests, nothing is sent again '
        'before', () async {
      consent['acct:a'] = true;
      fail(provider, true);
      expect(await search('araba'), ['car']);
      expect(await search('araba'), ['car']);
      expect(provider.started, hasLength(1));
      expect(index.debugMeaning!.debugVectorCount, 0);
      fail(provider, false);
      now = now.add(const Duration(minutes: 1));
      expect(await search('otomobil'), ['car']);
    });
  }

  test('a call that hangs does not hold the withdrawal up; the deletion is '
      'asked for and stays owed until none can arrive after it', () async {
    consent['acct:a'] = true;
    provider.hold = Completer<void>();
    expect(await search('araba'), ['car']); // the limit passed, still open
    final c = control();
    expect(await c.withdraw(), MeaningConsentOutcome.forgetPending);
    expect(provider.inner.forgotten, {'acct:a'});
    expect(owed.keys, ['a']);
    provider.hold!.complete();
    await pumpEventQueue();
    await c.settleOwed();
    expect(owed, isEmpty);
  });

  test('a deletion that is not answered stays owed', () async {
    consent['acct:a'] = true;
    provider.hangForget = true;
    expect(await control().withdraw(), MeaningConsentOutcome.forgetPending);
    expect(owed.keys, ['a']);
  });

  test('owed deletions are settled whoever is signed in', () async {
    consent['acct:a'] = true;
    provider.failForget = true;
    final c = control();
    await c.withdraw();
    erased.add('acct:gone');
    ScopeService.setCurrentUserId(null);
    await c.settleOwed();
    expect(owed.keys, ['a']);
    expect(erased, {'acct:gone'});
    provider.failForget = false;
    await c.settleOwed();
    expect(provider.inner.forgotten, {'acct:a', 'acct:gone'});
    expect(owed, isEmpty);
    expect(erased, isEmpty);
  });

  test('a country the app cannot name: no consent, and nothing is sent under '
      'an earlier one', () async {
    provider.country = 'XX';
    expect(await control().grant(), MeaningConsentOutcome.failed);
    expect(consent, isEmpty);
    consent['acct:a'] = true;
    await expectLater(gate.embed(['x']), throwsA(isA<MeaningRefused>()));
    expect(provider.started, isEmpty);
    expect(await control().withdraw(), MeaningConsentOutcome.done);
  });

  test('the guest can neither give nor withdraw it', () async {
    ScopeService.setCurrentUserId(null);
    final c = control();
    expect(c.canAsk, isFalse);
    expect(await c.grant(), MeaningConsentOutcome.failed);
    expect(await c.withdraw(), MeaningConsentOutcome.failed);
    expect(consent, isEmpty);
  });

  group('MeaningConsentStore', () {
    Map<String, Map<String, dynamic>> box = {};
    String? phone;
    MeaningConsentStore store({bool open = true}) => MeaningConsentStore(
      read: ({scope}) => box[scope] ?? const {},
      write: (data, {scope}) async => box[scope!] = {...?box[scope], ...data},
      isOpen: () => open,
      clock: () => DateTime.utc(2026, 12, 25, 8),
      phone: () => phone,
      ensurePhone: () async => phone ??= 'phone-new',
    );

    setUp(() {
      box = {};
      phone = 'phone-1';
    });

    test('unanswered is off; given is on for that owner only', () async {
      final s = store();
      expect(s.granted(scope: 'a'), isFalse);
      await s.grant(scope: 'a');
      expect(s.granted(scope: 'a'), isTrue);
      expect(s.granted(scope: 'b'), isFalse);
      expect(box['a']![meaningConsentKey], {
        'v': meaningConsentVersion,
        'granted': true,
        'at': '2026-12-25T08:00:00.000Z',
        'forget': false,
        'phone': 'phone-1',
      });
      await s.withdraw(scope: 'a');
      expect(s.granted(scope: 'a'), isFalse);
    });

    test('a withdrawal marks the deletion owed until confirmed', () async {
      final s = store();
      await s.grant(scope: 'a');
      expect(s.forgetPending(scope: 'a'), isFalse);
      await s.withdraw(scope: 'a');
      expect(s.forgetPending(scope: 'a'), isTrue);
      expect(s.forgetPending(scope: 'b'), isFalse);
      // Given again before the service confirmed: still owed.
      await s.grant(scope: 'a');
      expect(s.granted(scope: 'a'), isTrue);
      expect(s.forgetPending(scope: 'a'), isTrue);
      // A confirmation of another withdrawal does not clear it.
      await s.forgotten(scope: 'a', withdrawnAt: 'other');
      expect(s.forgetPending(scope: 'a'), isTrue);
      await s.forgotten(
        scope: 'a',
        withdrawnAt: s.owedSince(scope: 'a')!,
      );
      expect(s.forgetPending(scope: 'a'), isFalse);
      expect(s.owedSince(scope: 'a'), isNull);
      expect(s.granted(scope: 'a'), isTrue);
    });

    test('a consent to an older text can still be withdrawn', () async {
      box['a'] = {
        meaningConsentKey: {'v': 'meaning-v0', 'granted': true},
      };
      final s = store();
      expect(s.granted(scope: 'a'), isFalse);
      expect(s.grantedAnyVersion(scope: 'a'), isTrue);
      final at = await s.withdraw(scope: 'a');
      expect(s.grantedAnyVersion(scope: 'a'), isFalse);
      expect(s.owedSince(scope: 'a'), at);
    });

    test('a consent to an older text does not count', () {
      box['a'] = {
        meaningConsentKey: {'v': 'meaning-v0', 'granted': true},
      };
      expect(store().granted(scope: 'a'), isFalse);
    });

    test('a closed box, a broken value or the guest is off', () async {
      box['a'] = {
        meaningConsentKey: {
          'v': meaningConsentVersion,
          'granted': true,
          'phone': 'phone-1',
        },
      };
      expect(store().granted(scope: 'a'), isTrue);
      expect(store(open: false).granted(scope: 'a'), isFalse);
      box['b'] = {meaningConsentKey: true};
      expect(store().granted(scope: 'b'), isFalse);
      box[ScopeService.guestScope] = box['a']!;
      expect(store().granted(scope: ScopeService.guestScope), isFalse);
      expect(
        () => store().grant(scope: ScopeService.guestScope),
        throwsStateError,
      );
    });

    test('a consent given on another phone does not count here', () async {
      await store().grant(scope: 'a');
      for (final here in ['phone-2', null, '']) {
        phone = here;
        expect(store().granted(scope: 'a'), isFalse, reason: '$here');
        expect(store().grantedAnyVersion(scope: 'a'), isTrue);
      }
      // Agreed to here: it counts here, and no longer on the first phone.
      phone = 'phone-2';
      await store().grant(scope: 'a');
      expect(store().granted(scope: 'a'), isTrue);
      phone = 'phone-1';
      expect(store().granted(scope: 'a'), isFalse);
    });

    test('a consent that names no phone does not count', () {
      for (final mark in <Object?>[null, '', 7]) {
        box['a'] = {
          meaningConsentKey: {
            'v': meaningConsentVersion,
            'granted': true,
            'phone': ?mark,
          },
        };
        for (final here in ['phone-1', null, '']) {
          phone = here;
          expect(store().granted(scope: 'a'), isFalse, reason: '$mark $here');
        }
      }
    });

    test('a consent from another phone can be withdrawn here', () async {
      await store().grant(scope: 'a');
      phone = null;
      final at = await store().withdraw(scope: 'a');
      expect(store().grantedAnyVersion(scope: 'a'), isFalse);
      expect(store().owedSince(scope: 'a'), at);
      expect(phone, isNull, reason: 'a withdrawal needs no mark');
    });

    test('a mark that cannot be kept: nothing is stored', () async {
      final s = MeaningConsentStore(
        read: ({scope}) => box[scope] ?? const {},
        write: (data, {scope}) async => box[scope!] = data,
        isOpen: () => true,
        phone: () => null,
        ensurePhone: () async => throw StateError('locked'),
      );
      await expectLater(s.grant(scope: 'a'), throwsStateError);
      expect(box, isEmpty);
    });
  });
}
