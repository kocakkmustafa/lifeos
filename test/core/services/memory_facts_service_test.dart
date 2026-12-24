import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/services/memory_facts_service.dart';
import 'package:lifeos/domain/ai/memory_fact.dart';

MemoryFact _fact(String id) =>
    MemoryFact(id: id, content: 'Fact $id', addedAt: '2026-09-01T00:00:00Z');

class _Box extends Fake implements Box<Map> {
  final data = <String, Map>{};
  final writes = <String>[];
  bool Function(String, Map)? failPut;
  bool mutateBeforeFailure = false;

  @override
  bool get isOpen => true;

  @override
  Iterable<dynamic> get keys => data.keys.map((k) => 'guest::$k').toList();

  // YENI-80a: the service keys rows '<scope>::<id>' (guest scope here);
  // `data` stays keyed by the plain id so the assertions read the same.
  static String _n(dynamic key) => key.toString().replaceFirst('guest::', '');

  @override
  bool containsKey(dynamic key) => data.containsKey(_n(key));

  @override
  Iterable<Map> get values => data.values;

  @override
  Map? get(dynamic key, {Map? defaultValue}) => data[_n(key)] ?? defaultValue;

  @override
  Future<void> delete(dynamic key) async {
    data.remove(_n(key));
  }

  @override
  Future<void> put(dynamic key, Map value) async {
    final k = _n(key);
    writes.add(k);
    if (failPut?.call(k, value) ?? false) {
      if (mutateBeforeFailure) data[k] = value;
      throw StateError('test write failed');
    }
    data[k] = value;
  }
}

class _Service extends MemoryFactsService {
  List<MemoryFact> facts = [_fact('a'), _fact('b')];
  bool available = true;
  Future<MemoryFact> Function()? onAdd;
  Future<bool> Function(String)? onDelete;

  @override
  List<MemoryFact> all() => available ? List.of(facts) : [];

  @override
  List<MemoryFact>? snapshotIfAvailable() => available ? List.of(facts) : null;

  @override
  Future<MemoryFact> add({
    required String content,
    String? category,
    double confidence = 1,
    String? onlyScope,
  }) => onAdd!();

  @override
  Future<bool> delete(String id, {String? onlyScope}) => onDelete!(id);
}

void main() {
  group('write-before-evict', () {
    late _Box box;
    late MemoryFactsService service;
    setUp(() {
      box = _Box();
      for (var i = 0; i < MemoryFactsService.maxFacts; i++) {
        final fact = _fact('old-$i');
        box.data[fact.id] = fact.toMap();
      }
      service = MemoryFactsService.forTesting(() => box, legacyOwner: (s) => s);
    });

    for (final mutationBeforeError in [false, true]) {
      test(
        'failed new put preserves all old 50; mutation=$mutationBeforeError',
        () async {
          box.mutateBeforeFailure = mutationBeforeError;
          box.failPut = (id, _) => !id.startsWith('old-');
          await expectLater(service.add(content: 'New fact'), throwsStateError);
          expect(box.writes, hasLength(1));
          expect(box.writes.single, isNot(startsWith('old-')));
          for (var i = 0; i < 50; i++) {
            expect(MemoryFact.fromMap(box.data['old-$i']!).deleted, isFalse);
          }
        },
      );
    }

    test(
      'successful put precedes old eviction and cap returns to 50',
      () async {
        final result = await service.add(content: 'New fact');
        expect(box.writes.first, result.id);
        expect(box.writes, hasLength(2));
        expect(box.writes.last, startsWith('old-'));
        expect(service.all(), hasLength(50));
        expect(service.all().any((fact) => fact.id == result.id), isTrue);
      },
    );

    test(
      'eviction failure propagates; does not claim rollback of new fact',
      () async {
        box.failPut = (id, _) => id.startsWith('old-');
        await expectLater(service.add(content: 'New fact'), throwsStateError);
        expect(service.all(), hasLength(51));
        expect(
          service.all().where((fact) => fact.content == 'New fact'),
          hasLength(1),
        );
        expect(
          service.all().where((fact) => fact.id.startsWith('old-')),
          hasLength(50),
        );
      },
    );

    test(
      'later successful new add repairs prior overflow without evicting itself',
      () async {
        box.failPut = (id, _) => id.startsWith('old-');
        await expectLater(
          service.add(content: 'First new fact'),
          throwsStateError,
        );
        box.failPut = null;
        final result = await service.add(content: 'Second new fact');
        expect(service.all(), hasLength(50));
        expect(service.all().any((fact) => fact.id == result.id), isTrue);
      },
    );

    test('closed box rejects add and does not confirm delete', () async {
      final closed = MemoryFactsService.forTesting(() => null);
      await expectLater(closed.add(content: 'New fact'), throwsStateError);
      expect(await closed.delete('old-0'), isFalse);
    });

    test(
      'retrying a confirmed partial add merges its ID and repairs overflow',
      () async {
        box.failPut = (id, _) => id.startsWith('old-');
        await expectLater(service.add(content: 'New fact'), throwsStateError);
        final originalId = service
            .all()
            .singleWhere((fact) => fact.content == 'New fact')
            .id;
        box.failPut = null;
        final result = await service.add(content: 'New fact');
        expect(result.id, originalId);
        expect(service.all(), hasLength(50));
        expect(
          service.all().where((fact) => fact.content == 'New fact'),
          hasLength(1),
        );
      },
    );

    test(
      'ordinary merge at capacity preserves every existing active ID',
      () async {
        final originalIds = service.all().map((fact) => fact.id).toSet();
        final result = await service.add(content: 'Fact old-0');
        expect(result.id, 'old-0');
        expect(box.writes, ['old-0']);
        expect(service.all().map((fact) => fact.id).toSet(), originalIds);
      },
    );
  });

  group('soft-delete retention measured from deletedAt', () {
    late _Box box;
    late MemoryFactsService service;
    setUp(() {
      box = _Box();
      service = MemoryFactsService.forTesting(() => box, legacyOwner: (s) => s);
    });

    String ago(int days) =>
        DateTime.now().subtract(Duration(days: days)).toIso8601String();

    test('old fact deleted now is not purged', () async {
      final old = MemoryFact(id: 'x', content: 'Old', addedAt: ago(60));
      box.data['x'] = old.toMap();
      expect(await service.delete('x'), isTrue);
      expect(await service.purgeExpiredDeletions(), 0);
      expect(box.data.containsKey('x'), isTrue);
    });

    test('deletedAt 31 days ago is purged', () async {
      final f = MemoryFact(
        id: 'x',
        content: 'Old',
        addedAt: ago(90),
        deleted: true,
        deletedAt: ago(31),
      );
      box.data['x'] = f.toMap();
      expect(await service.purgeExpiredDeletions(), 1);
      expect(box.data.containsKey('x'), isFalse);
    });

    test(
      'legacy tombstone is stamped, kept, then purged after window',
      () async {
        final legacy = MemoryFact(
          id: 'x',
          content: 'Rejected',
          addedAt: ago(90),
          lastUsedAt: ago(80),
          deleted: true,
        );
        box.data['x'] = legacy.toMap();
        expect(await service.purgeExpiredDeletions(), 0);
        final stamped = MemoryFact.fromMap(box.data['x']!);
        expect(stamped.deletedAt, isNotNull);
        expect(
          DateTime.now().difference(DateTime.parse(stamped.deletedAt!)).inDays,
          0,
        );
        // Stamped time moves past the retention window.
        box.data['x'] = stamped.copyWith(deletedAt: ago(31)).toMap();
        expect(await service.purgeExpiredDeletions(), 1);
        expect(box.data.containsKey('x'), isFalse);
      },
    );

    test('future deletedAt (clock skew) is re-stamped to now', () async {
      final f = MemoryFact(
        id: 'x',
        content: 'Skewed',
        addedAt: ago(90),
        deleted: true,
        deletedAt: DateTime(9999).toIso8601String(),
      );
      box.data['x'] = f.toMap();
      expect(await service.purgeExpiredDeletions(), 0);
      final stamped = MemoryFact.fromMap(box.data['x']!);
      expect(
        DateTime.now().difference(DateTime.parse(stamped.deletedAt!)).inDays,
        0,
      );
    });

    test('delete() and resetAll() stamp deletedAt', () async {
      box.data['a'] = _fact('a').toMap();
      box.data['b'] = _fact('b').toMap();
      expect(await service.delete('a'), isTrue);
      expect(MemoryFact.fromMap(box.data['a']!).deletedAt, isNotNull);
      expect(await service.resetAll(), 1);
      final b = MemoryFact.fromMap(box.data['b']!);
      expect(b.deleted, isTrue);
      expect(b.deletedAt, isNotNull);
    });

    test('fromMap tolerates missing deletedAt; round trip keeps it', () {
      final m = _fact('a').toMap();
      expect(MemoryFact.fromMap(m).deletedAt, isNull);
      final f = _fact(
        'a',
      ).copyWith(deleted: true, deletedAt: '2026-12-01T00:00:00Z');
      expect(MemoryFact.fromMap(f.toMap()).deletedAt, '2026-12-01T00:00:00Z');
    });
  });

  group('notifier mutation receipts', () {
    late _Service service;
    late ProviderContainer container;
    late MemoryFactsNotifier notifier;
    var disposed = false;
    setUp(() {
      disposed = false;
      service = _Service();
      container = ProviderContainer(
        overrides: [memoryFactsServiceProvider.overrideWithValue(service)],
      );
      notifier = container.read(memoryFactsProvider.notifier);
    });
    tearDown(() {
      if (!disposed) container.dispose();
    });

    test(
      'false delete after store closes retains prior visible facts',
      () async {
        service.onDelete = (_) async {
          service.available = false;
          return false;
        };
        expect(await notifier.delete('a'), isFalse);
        expect(container.read(memoryFactsProvider).map((fact) => fact.id), [
          'a',
          'b',
        ]);
      },
    );

    test('thrown delete retains prior visible facts', () async {
      service.onDelete = (_) async => throw StateError('delete failed');
      await expectLater(notifier.delete('a'), throwsStateError);
      expect(container.read(memoryFactsProvider).map((fact) => fact.id), [
        'a',
        'b',
      ]);
    });

    test('confirmed delete removes only its ID even if store closes', () async {
      service.onDelete = (_) async {
        service.available = false;
        return true;
      };
      expect(await notifier.delete('a'), isTrue);
      expect(container.read(memoryFactsProvider).map((fact) => fact.id), ['b']);
    });

    test(
      'confirmed add retains prior facts when post-write store is unavailable',
      () async {
        service.onAdd = () async {
          service.available = false;
          return _fact('new');
        };
        await notifier.add('Fact new');
        expect(
          container.read(memoryFactsProvider).map((fact) => fact.id),
          containsAll(['a', 'b', 'new']),
        );
      },
    );

    test('failed add never replaces prior state', () async {
      service.onAdd = () async => throw StateError('save failed');
      await expectLater(notifier.add('Fact new'), throwsStateError);
      expect(container.read(memoryFactsProvider).map((fact) => fact.id), [
        'a',
        'b',
      ]);
    });

    test(
      'refresh from a closed store does not mean an empty confirmed list',
      () async {
        service.available = false;
        await notifier.refresh();
        expect(container.read(memoryFactsProvider).map((fact) => fact.id), [
          'a',
          'b',
        ]);
      },
    );

    test('pending add completion after notifier disposal is safe', () async {
      final pending = Completer<MemoryFact>();
      service.onAdd = () => pending.future;
      final result = notifier.add('Fact new');
      container.dispose();
      disposed = true;
      final checked = expectLater(result, completes);
      pending.complete(_fact('new'));
      await checked;
    });

    test('pending delete completion after notifier disposal is safe', () async {
      final pending = Completer<bool>();
      service.onDelete = (_) => pending.future;
      final result = notifier.delete('a');
      container.dispose();
      disposed = true;
      final checked = expectLater(result, completion(isTrue));
      pending.complete(true);
      await checked;
    });

    test(
      'receipt race: add cannot hide a pending then failed deletion',
      () async {
        final pendingDelete = Completer<bool>();
        service.onDelete = (_) {
          // Hive may expose an in-memory mutation before its Future confirms it.
          service.facts.removeWhere((fact) => fact.id == 'a');
          return pendingDelete.future;
        };
        final deletion = notifier.delete('a');
        final checked = expectLater(deletion, throwsStateError);
        service.onAdd = () async {
          final fact = _fact('new');
          service.facts.add(fact);
          return fact;
        };
        await notifier.add('Fact new');
        final whilePending = container.read(memoryFactsProvider);
        pendingDelete.completeError(StateError('unconfirmed delete'));
        await checked;
        expect(
          whilePending.map((fact) => fact.id),
          containsAll(['a', 'b', 'new']),
        );
        await notifier.refresh();
        expect(
          container.read(memoryFactsProvider).map((fact) => fact.id),
          containsAll(['a', 'b', 'new']),
        );
      },
    );

    test(
      'receipt race: late same-ID add cannot resurrect a confirmed deletion',
      () async {
        final pendingAdd = Completer<MemoryFact>();
        service.onAdd = () => pendingAdd.future;
        final addition = notifier.add('Fact a');
        service.onDelete = (_) async {
          service.available = false;
          return true;
        };
        expect(await notifier.delete('a'), isTrue);
        pendingAdd.complete(_fact('a'));
        await addition;
        expect(container.read(memoryFactsProvider).map((fact) => fact.id), [
          'b',
        ]);
      },
    );
  });
}
