import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/features/brain/data/brain_database.dart';
import 'package:lifeos/features/brain/data/drift_semantic_index.dart';
import 'package:lifeos/features/brain/data/in_memory_semantic_index.dart';
import 'package:lifeos/features/brain/domain/semantic_index.dart';

void main() {
  for (final persistent in [false, true]) {
    group(persistent ? 'Drift vector validity' : 'Memory vector validity', () {
      late SemanticIndex index;
      BrainDatabase? db;
      setUp(() {
        if (persistent) {
          db = BrainDatabase(NativeDatabase.memory());
          index = DriftSemanticIndex(db!);
        } else {
          index = InMemorySemanticIndex();
        }
      });
      tearDown(() async {
        await db?.close();
      });

      test('invalid query cannot seed unrelated RAG context', () async {
        await index.put('valid', [1, 0]);
        for (final query in <List<double>>[
          [],
          [0, 0],
          [double.nan, 1],
          [double.infinity, 1],
        ]) {
          expect(await index.nearest(query), isEmpty);
        }
      });
      test(
        'different dimension and zero document vectors are skipped',
        () async {
          await index.put('valid', [1, 0]);
          await index.put('wrong-dimension', [1, 0, 0]);
          await index.put('zero', [0, 0]);
          await index.put('empty', []);
          expect((await index.nearest([1, 0])).map((v) => v.id), ['valid']);
          expect(
            await index.size(),
            4,
            reason: 'Invalid legacy rows are preserved.',
          );
        },
      );
      test('nonpositive k returns no candidates', () async {
        await index.put('valid', [1, 0]);
        expect(await index.nearest([1, 0], k: 0), isEmpty);
        expect(await index.nearest([1, 0], k: -1), isEmpty);
      });
      test(
        'large and tiny finite vectors have a finite correct cosine',
        () async {
          await index.put('large', [1e300, 1e300]);
          await index.put('tiny', [1e-300, 1e-300]);
          final results = await index.nearest([1, 1]);
          expect(results, hasLength(2));
          for (final result in results) {
            expect(result.score.isFinite, isTrue);
            expect(result.score, closeTo(1, 1e-12));
          }
        },
      );
      if (persistent) {
        test(
          'malformed and unsupported JSON do not break healthy retrieval',
          () async {
            await index.put('valid', [1, 0]);
            final invalid = {
              'broken': 'not json',
              'nonnumeric': '["secret",1]',
              'object': '{"vector":[1,0]}',
              'null': 'null',
              'overflow': '[1e999,0]',
            };
            for (final entry in invalid.entries) {
              await db!
                  .into(db!.vectors)
                  .insert(
                    VectorsCompanion.insert(
                      cellId: entry.key,
                      vectorJson: entry.value,
                    ),
                  );
            }
            expect((await index.nearest([1, 0])).map((v) => v.id), ['valid']);
            final rows = await db!.select(db!.vectors).get();
            expect({
              for (final row in rows)
                if (invalid.containsKey(row.cellId)) row.cellId: row.vectorJson,
            }, invalid);
          },
        );
      } else {
        test('nonfinite document vectors cannot become seeds', () async {
          await index.put('valid', [1, 0]);
          await index.put('nan', [double.nan, 0]);
          await index.put('infinity', [double.infinity, 1]);
          expect((await index.nearest([1, 0])).map((v) => v.id), ['valid']);
        });
      }
    });
  }
}
