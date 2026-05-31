import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/drift_semantic_index.dart';

void main() {
  late BrainDatabase db;
  late DriftSemanticIndex index;

  setUp(() {
    db = BrainDatabase(NativeDatabase.memory());
    index = DriftSemanticIndex(db);
  });

  tearDown(() async {
    await db.close();
  });

  test('put + size, and put upserts the same id', () async {
    expect(await index.size(), 0);

    await index.put('a', [1, 0, 0]);
    await index.put('b', [0, 1, 0]);
    expect(await index.size(), 2);

    // re-putting same id updates, not duplicates.
    await index.put('a', [0, 0, 1]);
    expect(await index.size(), 2);
  });

  test('nearest ranks by cosine similarity, descending', () async {
    await index.put('same', [1, 0, 0]);
    await index.put('orthogonal', [0, 1, 0]);
    await index.put('opposite', [-1, 0, 0]);
    await index.put('close', [0.9, 0.1, 0]);

    final results = await index.nearest([1, 0, 0]);
    final order = results.map((r) => r.id).toList();

    // 'same' is most similar, 'opposite' least.
    expect(order.first, 'same');
    expect(order.last, 'opposite');
    // 'close' beats 'orthogonal'.
    expect(order.indexOf('close'), lessThan(order.indexOf('orthogonal')));

    // scores are sorted descending.
    for (var i = 0; i < results.length - 1; i++) {
      expect(results[i].score, greaterThanOrEqualTo(results[i + 1].score));
    }
    // exact match → cosine 1.0.
    expect(results.first.score, closeTo(1.0, 1e-9));
  });

  test('nearest respects k limit', () async {
    for (var i = 0; i < 10; i++) {
      await index.put('v$i', [i.toDouble(), 1, 0]);
    }
    final top3 = await index.nearest([1, 1, 0], k: 3);
    expect(top3, hasLength(3));

    final top1 = await index.nearest([1, 1, 0], k: 1);
    expect(top1, hasLength(1));
  });

  test('nearest on empty index returns empty', () async {
    final results = await index.nearest([1, 0, 0]);
    expect(results, isEmpty);
  });

  test('remove drops the vector', () async {
    await index.put('a', [1, 0, 0]);
    await index.put('b', [0, 1, 0]);
    expect(await index.size(), 2);

    await index.remove('a');
    expect(await index.size(), 1);

    final results = await index.nearest([1, 0, 0]);
    expect(results.map((r) => r.id), isNot(contains('a')));
    expect(results.map((r) => r.id), contains('b'));
  });

  test('vectors persist independent of any cell (round-trip)', () async {
    final vec = [0.1, 0.2, 0.3, 0.4, 0.5];
    await index.put('standalone', vec);

    // No cell with this id exists; vector still retrievable via nearest.
    final results = await index.nearest(vec, k: 1);
    expect(results, hasLength(1));
    expect(results.first.id, 'standalone');
    expect(results.first.score, closeTo(1.0, 1e-9));
  });
}
