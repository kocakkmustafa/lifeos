import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/services/memory_facts_service.dart';
import 'package:lifeos/domain/ai/memory_fact.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/legacy_scope_claim.dart';

class _Box extends Fake implements Box<Map> {
  final data = <String, Map>{};
  @override
  bool get isOpen => true;
  @override
  Iterable<dynamic> get keys => data.keys.toList();
  @override
  Iterable<Map> get values => data.values;
  @override
  bool containsKey(dynamic key) => data.containsKey(key);
  @override
  Map? get(dynamic key, {Map? defaultValue}) => data[key] ?? defaultValue;
  @override
  Future<void> delete(dynamic key) async => data.remove(key);
  @override
  Future<void> put(dynamic key, Map value) async => data[key as String] = value;
  @override
  Future<void> flush() async {}
}

void main() {
  late _Box box;
  late String scope;
  String? legacyOwner;
  late MemoryFactsService svc;

  setUp(() {
    box = _Box();
    scope = 'A';
    legacyOwner = null;
    svc = MemoryFactsService.forTesting(
      () => box,
      scope: () => scope,
      legacyOwner: (_) => legacyOwner,
    );
  });

  test('B sees none of A facts; cannot delete or edit; A intact', () async {
    final a = await svc.add(content: 'A likes tea');
    scope = 'B';
    expect(svc.all(), isEmpty);
    expect(svc.snapshotIfAvailable(), isEmpty);
    expect(await svc.topForPrompt(), isEmpty);
    expect(await svc.delete(a.id), isFalse);
    expect(await svc.edit(a.id, 'hacked'), isFalse);
    expect(await svc.resetAll(), 0);
    scope = 'A';
    expect(svc.all().single.content, 'A likes tea');
    expect(box.data.keys.single, 'A::${a.id}');
  });

  test(
    'L2-096: a write meant for A while B is signed in lands nowhere',
    () async {
      final a = await svc.add(content: 'A likes tea');
      scope = 'B';
      final before = Map.of(box.data);
      expect(await svc.delete(a.id, onlyScope: 'A'), isFalse);
      expect(await svc.edit(a.id, 'A likes coffee', onlyScope: 'A'), isFalse);
      await expectLater(
        svc.add(content: 'A likes coffee', onlyScope: 'A'),
        throwsStateError,
      );
      expect(box.data, before, reason: 'nothing written for B or A');
      scope = 'A';
      expect(await svc.edit(a.id, 'A likes coffee', onlyScope: 'A'), isTrue);
      expect(await svc.delete(a.id, onlyScope: 'A'), isTrue);
    },
  );

  test('guest scope is isolated the same way', () async {
    scope = 'guest';
    final g = await svc.add(content: 'guest fact');
    scope = 'A';
    expect(svc.all(), isEmpty);
    expect(await svc.delete(g.id), isFalse);
    scope = 'guest';
    expect(svc.all(), hasLength(1));
  });

  test('cap and eviction are per scope', () async {
    for (var i = 0; i < MemoryFactsService.maxFacts; i++) {
      await svc.add(content: 'a$i');
    }
    scope = 'B';
    await svc.add(content: 'b0');
    scope = 'A';
    expect(svc.all(), hasLength(MemoryFactsService.maxFacts));
    await svc.add(content: 'a-extra');
    expect(svc.all(), hasLength(MemoryFactsService.maxFacts));
    scope = 'B';
    expect(svc.all().single.content, 'b0');
    expect(
      box.data.values.where((r) => r['deleted'] == true).length,
      1,
      reason: 'only A evicted one',
    );
  });

  test('tombstone purge only touches the current scope', () async {
    final a = await svc.add(content: 'old');
    expect(await svc.delete(a.id), isTrue);
    final k = 'A::${a.id}';
    box.data[k] = {
      ...box.data[k]!,
      'deletedAt': DateTime.now()
          .subtract(const Duration(days: 40))
          .toIso8601String(),
    };
    scope = 'B';
    expect(await svc.purgeExpiredDeletions(), 0);
    expect(box.data.containsKey(k), isTrue);
    scope = 'A';
    expect(await svc.purgeExpiredDeletions(), 1);
  });

  test('unknown scope fails closed', () async {
    scope = '';
    expect(svc.snapshotIfAvailable(), isNull);
    expect(await svc.delete('x'), isFalse);
    await expectLater(svc.add(content: 'x'), throwsStateError);
    expect(box.data, isEmpty);
  });

  test('legacy rows: claimed by the one owner, hidden otherwise', () async {
    box.data['legacy-1'] = {
      'id': 'legacy-1',
      'content': 'old row',
      'addedAt': '2026-01-01T00:00:00Z',
    };
    scope = 'A';
    legacyOwner = 'A';
    expect(svc.all(), hasLength(1));
    scope = 'B';
    expect(svc.all(), isEmpty);
    expect(await svc.delete('legacy-1'), isFalse);
    scope = 'A';
    expect(await svc.delete('legacy-1'), isTrue);
    expect(box.data.keys, ['A::legacy-1']);
    // Hidden from everybody (two accounts / unreadable state).
    box.data
      ..clear()
      ..['legacy-2'] = {
        'id': 'legacy-2',
        'content': 'x',
        'addedAt': '2026-01-01T00:00:00Z',
      };
    legacyOwner = null;
    expect(svc.all(), isEmpty);
    await svc.add(content: 'new');
    expect(box.data.containsKey('legacy-2'), isTrue);
  });

  test('guest edits legacy rows in place and never adopts them; the first '
      'account then claims them', () async {
    box.data['legacy-1'] = {
      'id': 'legacy-1',
      'content': 'old row',
      'addedAt': '2026-01-01T00:00:00Z',
    };
    scope = 'guest';
    legacyOwner = 'guest';
    expect(svc.all().single.content, 'old row');
    expect(await svc.edit('legacy-1', 'edited by guest'), isTrue);
    expect((await svc.topForPrompt()).single.id, 'legacy-1');
    await svc.purgeExpiredDeletions();
    await svc.add(content: 'written by guest');
    // Still under the plain key: nothing was moved to `guest::`.
    expect(box.data.keys.where((k) => !k.startsWith('guest::')), ['legacy-1']);
    expect(box.data.containsKey('guest::legacy-1'), isFalse);
    expect(box.data['legacy-1']!['content'], 'edited by guest');
    // The first account appears: the rule names it, it sees and adopts the row.
    scope = 'A';
    legacyOwner = 'A';
    expect(svc.all().single.content, 'edited by guest');
    expect(await svc.delete('legacy-1'), isTrue);
    expect(box.data.containsKey('legacy-1'), isFalse);
    expect(box.data.containsKey('A::legacy-1'), isTrue);
  });

  test('guest can delete a legacy row in place', () async {
    box.data['legacy-1'] = {
      'id': 'legacy-1',
      'content': 'old row',
      'addedAt': '2026-01-01T00:00:00Z',
    };
    scope = 'guest';
    legacyOwner = 'guest';
    expect(await svc.delete('legacy-1'), isTrue);
    expect(svc.all(), isEmpty);
    expect(box.data.keys, ['legacy-1']);
    expect(box.data['legacy-1']!['deleted'], isTrue);
  });

  test('the facts list is rebuilt on an account switch', () async {
    addTearDown(() => ScopeService.setCurrentUserId(null));
    ScopeService.setCurrentUserId('user-a');
    final container = ProviderContainer(
      overrides: [
        memoryFactsServiceProvider.overrideWithValue(
          MemoryFactsService.forTesting(() => box, legacyOwner: (_) => null),
        ),
      ],
    );
    addTearDown(container.dispose);
    await container.read(memoryFactsServiceProvider).add(content: 'A tea');
    expect(container.read(memoryFactsProvider).single.content, 'A tea');
    ScopeService.setCurrentUserId('user-b');
    expect(container.read(memoryFactsProvider), isEmpty);
    ScopeService.setCurrentUserId('user-a');
    expect(container.read(memoryFactsProvider).single.content, 'A tea');
  });

  group('LegacyScopeClaim.decide', () {
    String d(Map<String, dynamic> meta, String cur) => LegacyScopeClaim.decide(
      meta: meta,
      currentScope: cur,
      metaKey: 'k',
      tokenOf: (s) => s,
    ).claimant;

    test('one account scope claims; two hide; guest device is guest', () {
      expect(d({}, 'A'), 'A');
      expect(d({}, 'guest'), 'guest');
      expect(
        d({
          'scopes': {
            'A': {'x': 1},
          },
        }, 'B'),
        '',
      );
      expect(
        d({
          'k': {'owner': 'A'},
        }, 'B'),
        'A',
      );
    });

    test('unreadable app_meta resolves to hidden', () {
      expect(
        LegacyScopeClaim.resolve(
          currentScope: 'A',
          metaKey: 'k',
          tokenOf: (s) => s,
        ),
        isNull,
      );
    });
  });

  group('L2-099: offers in the guest move', () {
    Map<String, Object?> row(
      String id, {
      bool pending = false,
      bool deleted = false,
      String addedAt = '2026-01-01T00:00:00.000',
    }) => MemoryFact(
      id: id,
      content: 'c $id',
      addedAt: addedAt,
      derivedKey: id.startsWith('derived:') ? id.substring(8) : null,
      pending: pending,
      deleted: deleted,
      deletedAt: deleted ? addedAt : null,
    ).toMap();

    test(
      'an offer takes no room: the guest\'s kept fact still moves',
      () async {
        for (var i = 0; i < MemoryFactsService.maxFacts - 1; i++) {
          box.data['A::own$i'] = row('own$i');
        }
        box.data['A::derived:a1'] = row('derived:a1', pending: true);
        box.data['A::derived:a2'] = row('derived:a2', pending: true);
        box.data['guest::kept'] = row('kept');
        for (final k in ['g1', 'g2', 'g3']) {
          box.data['guest::derived:$k'] = row(
            'derived:$k',
            pending: true,
            addedAt: '2026-12-01T00:00:00.000',
          );
        }
        expect(svc.guestMemoryState('A')!.facts, 1);
        await svc.beginGuestMove('A');
        await svc.finishGuestMove('A');
        expect(box.data.containsKey('A::kept'), isTrue);
        expect(box.data.containsKey('guest::kept'), isFalse);
      },
    );

    test('the guest\'s yes or no replaces the account\'s open offer', () async {
      box.data['A::derived:x'] = row('derived:x', pending: true);
      box.data['A::derived:y'] = row('derived:y', pending: true);
      box.data['guest::derived:x'] = row('derived:x');
      box.data['guest::derived:y'] = row('derived:y', deleted: true);
      await svc.beginGuestMove('A');
      await svc.finishGuestMove('A');
      final x = MemoryFact.fromMap(box.data['A::derived:x']!);
      final y = MemoryFact.fromMap(box.data['A::derived:y']!);
      expect(x.pending, isFalse);
      expect(x.inUse, isTrue);
      expect(y.deleted, isTrue);
      expect(
        box.data.keys.where((k) => k.startsWith('guest::derived')),
        isEmpty,
      );
    });
  });
}
