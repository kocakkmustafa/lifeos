// L2-083: the people cards a person made in 1.6.1 stand under ONE bare key of
// the main box. After the update their owner (the owner of the old memory,
// one decision with the memory facts) sees them and takes them over once;
// nobody else ever gets or sees them; a take-over or a guest move cut at any
// step goes on, never twice, never lost. Synthetic data only.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/storage/people_card_keys.dart';

/// A card exactly as 1.6.1 wrote it (`PersonCard.toJson` of v1.6.1-30).
Map<String, Object?> _v161(String id, String name, {bool role = false}) => {
  'id': id,
  'name': name,
  'isRole': role,
  'createdAt': '2026-10-01T00:00:00.000Z',
  'mentions': [
    {'date': '2026-10-01', 'snippet': '$name ile kahve'},
  ],
};

class _Died implements Exception {
  const _Died();
}

/// The real box until the "process" dies at write step [dieAt].
class _DyingBox extends Fake implements Box<dynamic> {
  _DyingBox(this.real, this.dieAt);
  final Box<dynamic> real;
  final int dieAt;
  int steps = 0;

  void _tick() {
    if (steps == dieAt) throw const _Died();
    steps++;
  }

  @override
  bool containsKey(dynamic key) => real.containsKey(key);
  @override
  dynamic get(dynamic key, {dynamic defaultValue}) => real.get(key);
  @override
  Future<void> put(dynamic key, dynamic value) async {
    _tick();
    await real.put(key, value);
  }

  @override
  Future<void> delete(dynamic key) async {
    _tick();
    await real.delete(key);
  }

  @override
  Future<void> flush() async {
    _tick();
    await real.flush();
  }
}

void main() {
  late Directory dir;
  late Box<dynamic> box;
  var n = 0;

  setUp(() async {
    dir = await Directory.systemTemp.createTemp('lifeos_people_keys_');
    Hive.init(dir.path);
    box = await Hive.openBox<dynamic>('people_${n++}');
  });

  tearDown(() async {
    await Hive.close();
    if (dir.existsSync()) await dir.delete(recursive: true);
  });

  String? ownerA(String _) => 'a';
  String? guestOwns(String _) => 'guest';
  String? nobody(String _) => null;

  List<String> ids(List<Map<String, Object?>> cards) => [
    for (final c in cards) c['id']! as String,
  ];

  group('a box written in the form of 1.6.1', () {
    setUp(() async {
      await box.put(PeopleCardKeys.legacyKey, [
        _v161('c1', 'Ayşe'),
        _v161('c2', 'Ayşe'),
        _v161('c3', 'annem', role: true),
      ]);
    });

    test(
      'the owner sees its cards after the update; another account never',
      () {
        expect(ids(PeopleCardKeys.read(box, 'a', owner: ownerA)), [
          'c1',
          'c2',
          'c3',
        ]);
        expect(PeopleCardKeys.read(box, 'b', owner: ownerA), isEmpty);
        expect(PeopleCardKeys.read(box, 'guest', owner: ownerA), isEmpty);
        // Several accounts known before the decision: kept, shown to nobody.
        expect(PeopleCardKeys.read(box, 'a', owner: nobody), isEmpty);
        expect(box.get(PeopleCardKeys.legacyKey), hasLength(3));
      },
    );

    test(
      'taken over once by the owner; two cards of one name stay two',
      () async {
        expect(
          await PeopleCardKeys.adoptLegacy(box, 'b', owner: ownerA),
          isFalse,
        );
        expect(box.containsKey(PeopleCardKeys.keyOf('b')), isFalse);
        expect(
          await PeopleCardKeys.adoptLegacy(box, 'a', owner: ownerA),
          isTrue,
        );
        expect(box.containsKey(PeopleCardKeys.legacyKey), isFalse);
        final mine = box.get(PeopleCardKeys.keyOf('a')) as List;
        expect([for (final c in mine) (c as Map)['id']], ['c1', 'c2', 'c3']);
        expect((mine.first as Map)['mentions'], hasLength(1));
        expect(
          await PeopleCardKeys.adoptLegacy(box, 'a', owner: ownerA),
          isFalse,
        );
        expect(box.get(PeopleCardKeys.keyOf('a')), hasLength(3));
      },
    );

    test('the guest never takes over: its claim is not final', () async {
      expect(
        await PeopleCardKeys.adoptLegacy(box, 'guest', owner: guestOwns),
        isFalse,
      );
      expect(box.get(PeopleCardKeys.legacyKey), hasLength(3));
      expect(PeopleCardKeys.read(box, 'guest', owner: guestOwns), hasLength(3));
    });

    test(
      'a take-over cut at every step goes on: never twice, never lost',
      () async {
        final before = box.get(PeopleCardKeys.legacyKey);
        for (var dieAt = 0; dieAt < 6; dieAt++) {
          await box.put(PeopleCardKeys.legacyKey, before);
          await box.delete(PeopleCardKeys.keyOf('a'));
          try {
            await PeopleCardKeys.adoptLegacy(
              _DyingBox(box, dieAt),
              'a',
              owner: ownerA,
            );
          } on _Died {
            // Between the cut and the next start the person sees each card once.
            expect(ids(PeopleCardKeys.read(box, 'a', owner: ownerA)), [
              'c1',
              'c2',
              'c3',
            ], reason: 'cut at $dieAt');
          }
          await PeopleCardKeys.adoptLegacy(box, 'a', owner: ownerA);
          expect(box.containsKey(PeopleCardKeys.legacyKey), isFalse);
          final mine = box.get(PeopleCardKeys.keyOf('a')) as List;
          expect(
            [for (final c in mine) (c as Map)['id']],
            ['c1', 'c2', 'c3'],
            reason: 'cut at $dieAt',
          );
        }
      },
    );

    test(
      'a card the owner changed after a cut take-over keeps the change',
      () async {
        await box.put(PeopleCardKeys.keyOf('a'), [
          {..._v161('c1', 'Ayşe'), 'name': 'Ayşe (iş)'},
        ]);
        await PeopleCardKeys.adoptLegacy(box, 'a', owner: ownerA);
        final mine = box.get(PeopleCardKeys.keyOf('a')) as List;
        expect(
          [for (final c in mine) (c as Map)['name']],
          ['Ayşe (iş)', 'Ayşe', 'annem'],
        );
      },
    );

    test('an entry that is not a readable card keeps the bare key', () async {
      await box.put(PeopleCardKeys.legacyKey, [
        _v161('c1', 'Ayşe'),
        'not a card',
      ]);
      expect(
        await PeopleCardKeys.adoptLegacy(box, 'a', owner: ownerA),
        isFalse,
      );
      // The card is taken over; only the entry that is no card stays.
      expect(box.get(PeopleCardKeys.legacyKey), ['not a card']);
      expect(ids(List.from(box.get(PeopleCardKeys.keyOf('a')) as List)), [
        'c1',
      ]);
      expect(ids(PeopleCardKeys.read(box, 'a', owner: ownerA)), ['c1']);
    });

    test('after a take-over that keeps an unreadable entry, a card the owner '
        'removes stays removed and is exported once', () async {
      await box.put(PeopleCardKeys.legacyKey, [
        _v161('c1', 'Ayşe'),
        _v161('c2', 'Mert'),
        'not a card',
      ]);
      await PeopleCardKeys.adoptLegacy(box, 'a', owner: ownerA);
      expect(box.get(PeopleCardKeys.legacyKey), ['not a card']);
      expect(PeopleCardKeys.hasLegacy(box), isFalse);
      final cards = PeopleCardKeys.read(box, 'a', owner: ownerA);
      await PeopleCardKeys.write(box, 'a', [
        for (final c in cards)
          if (c['id'] != 'c1') c,
      ], owner: ownerA);
      await PeopleCardKeys.adoptLegacy(box, 'a', owner: ownerA);
      expect(ids(PeopleCardKeys.read(box, 'a', owner: ownerA)), ['c2']);
    });

    test('export and erasure follow the owner', () async {
      expect(
        PeopleCardKeys.ownedBy('a', PeopleCardKeys.legacyKey, owner: ownerA),
        isTrue,
      );
      expect(
        PeopleCardKeys.ownedBy('b', PeopleCardKeys.legacyKey, owner: ownerA),
        isFalse,
      );
      expect(
        PeopleCardKeys.ownedBy('a', PeopleCardKeys.keyOf('b'), owner: ownerA),
        isFalse,
      );
      expect(PeopleCardKeys.ownedBy('a', 'journal_entries'), isTrue);

      await box.put(PeopleCardKeys.keyOf('b'), [_v161('b1', 'Ali')]);
      expect(await PeopleCardKeys.deleteScope(box, 'b', owner: ownerA), 1);
      expect(box.get(PeopleCardKeys.legacyKey), hasLength(3));
      await PeopleCardKeys.adoptLegacy(box, 'a', owner: ownerA);
      await box.put(PeopleCardKeys.legacyKey, [_v161('c9', 'Yeni')]);
      expect(await PeopleCardKeys.deleteScope(box, 'a', owner: ownerA), 2);
      expect(box.containsKey(PeopleCardKeys.legacyKey), isFalse);
      expect(box.containsKey(PeopleCardKeys.keyOf('a')), isFalse);
    });
  });

  group('the guest area', () {
    test(
      'edits a bare card in place; a new card goes to its own key',
      () async {
        await box.put(PeopleCardKeys.legacyKey, [
          _v161('c1', 'Ayşe'),
          'not a card',
        ]);
        final cards = PeopleCardKeys.read(box, 'guest', owner: guestOwns);
        await PeopleCardKeys.write(box, 'guest', [
          {...cards.single, 'name': 'Ayşe K.'},
          _v161('g1', 'Mert'),
        ], owner: guestOwns);
        expect(box.get(PeopleCardKeys.legacyKey), [
          'not a card',
          {..._v161('c1', 'Ayşe'), 'name': 'Ayşe K.'},
        ]);
        expect(ids(List.from(box.get(PeopleCardKeys.keyOf('guest')) as List)), [
          'g1',
        ]);
        await PeopleCardKeys.write(box, 'guest', [
          _v161('g1', 'Mert'),
        ], owner: guestOwns);
        expect(box.get(PeopleCardKeys.legacyKey), ['not a card']);
      },
    );

    test('moves to the account only the named cards; two of one name stay two; '
        'the bare cards only while the guest owns them', () async {
      await box.put(PeopleCardKeys.keyOf('guest'), [
        _v161('g1', 'Ayşe'),
        _v161('g2', 'Ayşe'),
        _v161('g3', 'later'),
      ]);
      await box.put(PeopleCardKeys.legacyKey, [_v161('c1', 'Eski')]);
      expect(PeopleCardKeys.guestCardsFor(box, 'a', owner: guestOwns), {
        'g1',
        'g2',
        'g3',
        'c1',
      });
      expect(PeopleCardKeys.guestCardsFor(box, 'a', owner: ownerA), {
        'g1',
        'g2',
        'g3',
      });
      final moved = await PeopleCardKeys.moveGuestCards(box, 'a', {
        'g1',
        'g2',
        'c1',
      }, owner: guestOwns);
      expect(moved, 3);
      expect(ids(PeopleCardKeys.read(box, 'a', owner: guestOwns)), [
        'g1',
        'g2',
        'c1',
      ]);
      expect(ids(PeopleCardKeys.read(box, 'guest', owner: guestOwns)), ['g3']);
      expect(box.get(PeopleCardKeys.legacyKey), isEmpty);
      expect(PeopleCardKeys.read(box, 'b', owner: guestOwns), isEmpty);
    });

    test('the bare cards an account owns never move as the guest\'s', () async {
      await box.put(PeopleCardKeys.keyOf('guest'), [_v161('g1', 'Ayşe')]);
      await box.put(PeopleCardKeys.legacyKey, [_v161('c1', 'Eski')]);
      final moved = await PeopleCardKeys.moveGuestCards(box, 'b', {
        'g1',
        'c1',
      }, owner: ownerA);
      expect(moved, 1);
      expect(ids(List.from(box.get(PeopleCardKeys.keyOf('b')) as List)), [
        'g1',
      ]);
      expect(box.get(PeopleCardKeys.legacyKey), [_v161('c1', 'Eski')]);
    });

    test('while the old memory decision cannot be read, a promised bare card '
        'keeps the move open', () async {
      await box.put(PeopleCardKeys.keyOf('guest'), [_v161('g1', 'Ayşe')]);
      await box.put(PeopleCardKeys.legacyKey, [_v161('c1', 'Eski')]);
      await expectLater(
        PeopleCardKeys.moveGuestCards(box, 'a', {'g1', 'c1'}, owner: nobody),
        throwsStateError,
      );
      expect(box.containsKey(PeopleCardKeys.keyOf('a')), isFalse);
      expect(box.get(PeopleCardKeys.legacyKey), [_v161('c1', 'Eski')]);
    });

    test('a move cut at every step goes on: never twice, never lost', () async {
      final guest = [_v161('g1', 'Ayşe'), _v161('g2', 'Ayşe')];
      final bare = [_v161('c1', 'Eski')];
      for (var dieAt = 0; dieAt < 8; dieAt++) {
        await box.put(PeopleCardKeys.keyOf('guest'), guest);
        await box.put(PeopleCardKeys.legacyKey, bare);
        await box.delete(PeopleCardKeys.keyOf('a'));
        try {
          await PeopleCardKeys.moveGuestCards(_DyingBox(box, dieAt), 'a', {
            'g1',
            'g2',
            'c1',
          }, owner: guestOwns);
        } on _Died {
          // nothing more arrives
        }
        await PeopleCardKeys.moveGuestCards(box, 'a', {
          'g1',
          'g2',
          'c1',
        }, owner: guestOwns);
        expect(ids(List.from(box.get(PeopleCardKeys.keyOf('a')) as List)), [
          'g1',
          'g2',
          'c1',
        ], reason: 'cut at $dieAt');
        expect(PeopleCardKeys.read(box, 'guest', owner: guestOwns), isEmpty);
      }
    });

    test(
      'a card the account holds in another form stays with the guest',
      () async {
        await box.put(PeopleCardKeys.keyOf('guest'), [_v161('g1', 'Ayşe')]);
        await box.put(PeopleCardKeys.keyOf('a'), [
          {..._v161('g1', 'Ayşe'), 'name': 'other'},
        ]);
        expect(
          await PeopleCardKeys.moveGuestCards(box, 'a', {
            'g1',
          }, owner: guestOwns),
          0,
        );
        expect(ids(PeopleCardKeys.read(box, 'guest', owner: guestOwns)), [
          'g1',
        ]);
      },
    );
  });
}
