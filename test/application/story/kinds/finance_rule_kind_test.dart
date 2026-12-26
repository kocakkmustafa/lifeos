// L2-070: a finance rule from chat. An unclear row goes to review, no rule
// without a preview (requests/L2-062.md section 6). Synthetic values only.
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/finance_rule_kind.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/kinds/kinds_070.dart';
import 'package:lifeos/application/story/kinds/measure_kind.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/domain/finance/finance_rule.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';

import 'finance_story_support.dart';

class _Store extends SqlJsonStore implements FinanceRuleStore {
  _Store(AppDatabase db) : super(db, 'test_finance_rules');
}

/// Sentence -> (shop words, category words), exactly as written.
const _sentences = <String, (String, String)>{
  // Turkish
  "Migros'u hep market kategorisine koy": ('Migros', 'market'),
  'Migros harcamalarını hep market kategorisine koy': ('Migros', 'market'),
  "bundan sonra Starbucks'ı kahve olarak kaydet": ('Starbucks', 'kahve'),
  'Netflix ödemeleri abonelik kategorisine gitsin': ('Netflix', 'abonelik'),
  "Shell'i her zaman yakıt olarak yaz": ('Shell', 'yakıt'),
  "artık A101'i market olarak say": ('A101', 'market'),
  'Getir harcamalarını bundan sonra yemek kategorisine ekle': (
    'Getir',
    'yemek',
  ),
  "Uber'i hep ulaşım olarak işaretle": ('Uber', 'ulaşım'),
  "Spotify'ı otomatik olarak eğlence kategorisine at": ('Spotify', 'eğlence'),
  "her zaman Trendyol'u alışveriş olarak kaydet": ('Trendyol', 'alışveriş'),
  'Migros’u hep market kategorisine koy': ('Migros', 'market'),
  "Uber'i hep ulaşım olarak kaydedin": ('Uber', 'ulaşım'),
  "Shell'i bundan sonra yakıt olarak yazsın": ('Shell', 'yakıt'),
  "Migros'u bundan sonra market kategorisine koyalım": ('Migros', 'market'),
  "Uber'i hep ulaşım olarak işaretlesene": ('Uber', 'ulaşım'),
  // English
  'always put Starbucks under coffee': ('Starbucks', 'coffee'),
  'from now on Uber rides go under transport': ('Uber', 'transport'),
  'going forward Spotify goes under music': ('Spotify', 'music'),
  'from now on categorize Uber as transport': ('Uber', 'transport'),
  'always file Netflix under subscriptions': ('Netflix', 'subscriptions'),
  'Amazon purchases always go under shopping': ('Amazon', 'shopping'),
  'always mark Shell as fuel': ('Shell', 'fuel'),
  'from now on put my Spotify payments in entertainment': (
    'Spotify',
    'entertainment',
  ),
  'always count Tesco as groceries': ('Tesco', 'groceries'),
  'automatically tag Lyft rides as transport': ('Lyft', 'transport'),
  'going forward book Whole Foods as groceries': ('Whole Foods', 'groceries'),
  'always categorize Deliveroo orders as eating out': (
    'Deliveroo',
    'eating out',
  ),
  // Spanish, German
  'siempre pon Mercadona como supermercado': ('Mercadona', 'supermercado'),
  'buche Rewe immer als Lebensmittel': ('Rewe', 'Lebensmittel'),
  'Rewe immer als Lebensmittel buchen': ('Rewe', 'Lebensmittel'),
};

FinanceRule _rule(String id, String value, String? cat, {bool on = true}) =>
    FinanceRule(
      id: id,
      name: id,
      field: FinanceRuleField.merchant,
      op: FinanceRuleOp.contains,
      value: value,
      targetCategory: cat,
      enabled: on,
      createdAt: '2026-01-01',
    );

void main() {
  late AppDatabase db;
  late _Store store;
  late FinanceRuleKind kind;
  var active = ownerA;

  setUp(() {
    db = memoryDb();
    store = _Store(db);
    active = ownerA;
    kind = FinanceRuleKind(
      store: store,
      writer: FinanceRuleWriter(store, activeOwner: () => active),
    );
  });
  tearDown(() => db.close());

  FinanceRuleProposal one(String text) {
    final ps = proposeAll(kind, inputOf(text));
    expect(ps, hasLength(1), reason: text);
    return ps.single as FinanceRuleProposal;
  }

  FinanceRuleProposal previewed(String text) =>
      previewFinanceRule(one(text), const [], const []);

  group('proposals and sources', () {
    for (final MapEntry(key: text, value: (shop, cat)) in _sentences.entries) {
      test(text, () {
        final p = one(text);
        expect(p.pattern, shop);
        expect(p.category, cat);
        expectSourced(p, text, {'pattern': shop, 'category': cat});
        // The model check finds both words in the text.
        expect(checkOf(kind, p, inputOf(text)).canSave(0), isTrue);
      });
    }
  });

  group('not a rule, or unclear (asked, never guessed)', () {
    for (final text in [
      'Starbucks kahve olsun mu?',
      'Starbucks kahvesi 90 TL',
      "Migros'ta 250 TL harcadım",
      'spent 40 dollars at Tesco',
      'should I always put Uber under transport?',
      // A statement, not an asking form: no rule.
      "Migros'u hep market kategorisine koydum",
    ]) {
      test('no proposal: $text', () {
        expect(proposeAll(kind, inputOf(text)), isEmpty);
      });
    }

    for (final text in [
      'bundan sonra harcamalarımı market kategorisine koy',
      'always put everything under misc',
    ]) {
      test('no shop named: the words are asked ($text)', () {
        final p = previewed(text);
        expect(p.field('pattern')!.asked, isTrue);
        expect(
          kind.validate(p, contextOf(inputOf(text))),
          contains(const FieldProblem('pattern', 'asked')),
        );
      });
    }

    for (final text in [
      'never put Uber under transport',
      "don't always put Uber under transport",
      "Uber'i hep ulaşım olarak işaretleme",
      'nunca pongas Uber como transporte',
      "Migros'u hep market kategorisine koymasın",
      "Migros'u hep market kategorisine koymayın",
      "Migros'u hep market kategorisine koymuyorum",
      "Migros'u hep market kategorisine koymamalısın",
      "Migros'u hep market kategorisine koyamazsın",
      'Migros’u hep market kategorisine koyma',
      'don’t always put Uber under transport',
      "Uber shouldn't always go under transport",
      'Uber won’t always go under transport',
      'Uber should not always go under transport',
      'put all my Uber rides under transport',
    ]) {
      test('a negation is no rule: $text', () {
        expect(proposeAll(kind, inputOf(text)), isEmpty);
      });
    }

    test('the rule covers its own words, never an amount beside it', () {
      const text =
          "Migros'ta 250 TL harcadım ve bundan sonra Migros'u hep market kategorisine koy";
      final ps = proposeAll(kind, inputOf(text));
      expect(ps, hasLength(1));
      final covered = ps.single.span.of(text);
      expect(covered, isNot(contains('250')));
      expect(covered, contains("Migros'u hep market kategorisine koy"));
    });

    test('a question or a negation never reaches the kind', () {
      expect(kind.routes, {MessageRoute.record});
    });
  });

  test('polite words are not part of the shop', () {
    expect(
      one("lütfen Migros'u hep market kategorisine koy").pattern,
      'Migros',
    );
    expect(one('please always put Tesco under groceries').pattern, 'Tesco');
    const t = 'ok always put my Tesco under groceries';
    expect(one(t).field('pattern')!.span!.of(t), 'Tesco');
    const u = "lütfen Migros'u hep market kategorisine koy";
    expect(one(u).field('pattern')!.span!.of(u), 'Migros');
  });

  test('a fixed value of another type is no text', () {
    final p = one(
      "Migros'u hep market kategorisine koy",
    ).withField('pattern', 5);
    expect(p.pattern, isNull);
  });

  group('validator and preview', () {
    const text = "Migros'u hep market kategorisine koy";

    test('no rule without a preview', () {
      final p = one(text);
      expect(
        kind.validate(p, contextOf(inputOf(text))),
        contains(const FieldProblem('preview', 'missing')),
      );
      expect(kind.validate(previewed(text), contextOf(inputOf(text))), isEmpty);
    });

    test('a fix drops the preview; the fixed rule is previewed again', () {
      final fixed = previewed(text).withField('pattern', 'Migros Jet');
      expect(fixed.preview, isNull);
      expect(fixed.field('pattern')!.conversion, SourceConversion.confirmed);
      final ctx = contextOf(inputOf(text));
      expect(
        kind.validate(fixed, ctx),
        contains(const FieldProblem('preview', 'missing')),
      );
      expect(
        kind.validate(previewFinanceRule(fixed, const [], const []), ctx),
        isEmpty,
      );
    });

    test('a preview of other words is not the preview of this rule', () {
      final old = previewed(text);
      final other = previewed("Uber'i hep ulaşım olarak işaretle");
      final mixed = old.withPreview(other.preview!);
      expect(mixed.previewCurrent, isFalse);
      expect(
        kind.validate(mixed, contextOf(inputOf(text))),
        contains(const FieldProblem('preview', 'missing')),
      );
    });

    test('too general or invalid words are problems, never corrected', () {
      final ctx = contextOf(inputOf(text));
      for (final bad in ['a', 'everything', 'hepsi']) {
        final p = previewFinanceRule(
          previewed(text).withField('pattern', bad),
          const [],
          const [],
        );
        expect(
          kind.validate(p, ctx),
          contains(const FieldProblem('pattern', 'too_general')),
          reason: bad,
        );
        expect(p.pattern, bad);
      }
      final long = previewFinanceRule(
        previewed(text).withField('category', 'x' * 61),
        const [],
        const [],
      );
      expect(
        kind.validate(long, ctx),
        contains(const FieldProblem('category', 'invalid')),
      );
    });

    test('the preview counts, lists unclear rows for review, changes none', () {
      final rows = [
        const RulePreviewRow('t1', 'Migros alışverişi', 'general'),
        const RulePreviewRow('t2', 'MIGROS JET', 'market'),
        const RulePreviewRow('t3', 'migros kira payı', 'ev'),
        const RulePreviewRow('t4', 'Uber', 'general'),
        const RulePreviewRow('t5', 'Migros', ''),
      ];
      final p = previewFinanceRule(one(text), rows, const []);
      expect(p.preview!.matching, 4);
      expect(p.preview!.alreadyThere, 1);
      expect(p.preview!.reviewIds, ['t3']);
      expect(p.preview!.conflictRuleId, isNull);
      expect(rows[2].category, 'ev');
      expect(p.toJson()['preview'], {
        'matching': 4,
        'alreadyThere': 1,
        'review': 1,
        'conflict': false,
        'exists': false,
      });
    });

    test('the preview matches exactly what the rules engine matches', () {
      // The engine lower-cases note and rule value as they are (contains):
      // the preview counts the same rows, the dotted capital included.
      final p = previewFinanceRule(one('always put İKEA under furniture'), [
        const RulePreviewRow('t1', 'İKEA Ümraniye', 'general'),
        const RulePreviewRow('t2', 'IKEA online', 'general'),
        const RulePreviewRow('t3', 'ikea', 'general'),
        const RulePreviewRow('t4', 'I K E A', 'general'),
      ], const []);
      expect(p.pattern, 'İKEA');
      bool engine(String note) =>
          note.toLowerCase().contains(p.pattern!.toLowerCase());
      expect(
        p.preview!.matching,
        [
          'İKEA Ümraniye',
          'IKEA online',
          'ikea',
          'I K E A',
        ].where(engine).length,
      );
      expect(p.preview!.matching, 3);
    });

    test(
      'the same words ruled elsewhere are a conflict the person settles',
      () {
        final ctx = contextOf(inputOf(text));
        final p = previewFinanceRule(one(text), const [], [
          _rule('r0', 'MIGROS', 'gıda', on: false),
          _rule('r1', 'migros', 'gıda'),
        ]);
        expect(p.preview!.conflictRuleId, 'r1');
        expect(
          kind.validate(p, ctx),
          contains(const FieldProblem('pattern', 'conflict')),
        );
        final same = previewFinanceRule(one(text), const [], [
          _rule('r2', 'Migros', 'Market'),
        ]);
        expect(same.preview!.conflictRuleId, isNull);
        expect(same.preview!.sameRuleId, 'r2');
        expect(
          kind.validate(same, ctx),
          contains(const FieldProblem('pattern', 'exists')),
        );
      },
    );

    test('an asked proposal is not previewed', () {
      final p = one('always put everything under misc');
      expect(previewFinanceRule(p, const [], const []).preview, isNull);
    });
  });

  group('model check', () {
    const text = 'always put Starbucks under coffee';

    test('toModelRow names both words; a word not written leaves a gap', () {
      final ctx = contextOf(inputOf(text));
      final p = kind.fromModel(
        {'kind': financeRuleKind, 'pattern': 'Costa', 'category': 'coffee'},
        0,
        ctx,
      )!;
      expect(p.field('pattern')!.span, isNull);
      expect(
        kind.validate(p, ctx),
        contains(const FieldProblem('pattern', 'no_source')),
      );
      final v = checkOf(kind, p, inputOf(text));
      expect(v.canSave(0), isFalse);
      expect(v.gaps.map((g) => g.key), contains('pattern'));
      final ok = kind.fromModel(
        {'kind': financeRuleKind, 'pattern': 'starbucks', 'category': 'coffee'},
        0,
        ctx,
      )!;
      expect(ok.field('pattern')!.span!.of(text), 'Starbucks');
      expect(checkOf(kind, ok, inputOf(text)).canSave(0), isTrue);
      expect(kind.toModelRow(ok).names.keys, {'pattern', 'category'});
    });

    test('a row of another kind or without words is not taken as given', () {
      final ctx = contextOf(inputOf(text));
      expect(kind.fromModel({'kind': 'expense'}, 0, ctx), isNull);
      final p = kind.fromModel({'kind': financeRuleKind}, -1, ctx)!;
      expect(p.field('pattern')!.asked, isTrue);
      expect(p.span, const SourceSpan(0, 0));
    });

    test('a picture never sources the words', () {
      final p = previewed(text);
      final v = checkOf(kind, p, inputOf(text, origin: StoryOrigin.picture));
      expect(v.canSave(0), isFalse);
    });
  });

  group('one write through the gate, undo, two accounts', () {
    const text = "Migros'u hep market kategorisine koy";

    Future<int> count(String owner) async => (await readTotals(
      kind.totals,
      TotalQuery(ownerRef: owner, day: '2026-12-23'),
    ))['finance_rule.count']!['rules']!.toInt();

    test('choose writes one journaled rule; twice is a duplicate', () async {
      final gate = gateOf(db, extra: [FinanceRuleFamily(store)]);
      final r = await kind.writer.write(
        previewed(text),
        writeContext(gate, financeRuleKind),
      );
      expect(r.status, StoryWriteStatus.applied);
      final again = await kind.writer.write(
        previewed(text),
        writeContext(gate, financeRuleKind),
      );
      expect(again.status, StoryWriteStatus.duplicate);
      final j = await journalOf(db);
      expect(j, hasLength(1));
      expect(j.single['kind'], financeRuleKind);
      expect(j.single['op'], 'create');
      expect(j.single['owner_ref'], ownerA);
      expect(j.single['status'], 'applied');
      for (final e in j.single.entries) {
        if (e.key == 'inverse_enc') continue;
        expect('${e.value}', isNot(contains('Migros')), reason: e.key);
      }
      final row = (await store.all()).single;
      expect(row['value'], 'Migros');
      expect(row['targetCategory'], 'market');
      expect(row[financeRuleOwnerKey], ownerA);
      expect(await count(ownerA), 1);
      // A rule writes no money: no movement exists.
      expect(await db.select(db.financeTransactions).get(), isEmpty);
    });

    test(
      'without a current preview or with a conflict nothing is written',
      () async {
        final gate = gateOf(db, extra: [FinanceRuleFamily(store)]);
        final noPreview = await kind.writer.write(
          one(text),
          writeContext(gate, financeRuleKind),
        );
        expect(noPreview.status, StoryWriteStatus.rejected);
        final conflict = await kind.writer.write(
          previewFinanceRule(one(text), const [], [_rule('r1', 'Migros', 'x')]),
          writeContext(gate, financeRuleKind, key: 'k2'),
        );
        expect(conflict.status, StoryWriteStatus.rejected);
        expect(await journalOf(db), isEmpty);
        expect(await store.all(), isEmpty);
      },
    );

    for (final step in [
      TxStep.afterRead,
      TxStep.afterApply,
      TxStep.afterJournal,
    ]) {
      test('a cut at ${step.name} leaves nothing', () async {
        final gate = gateOf(
          db,
          extra: [FinanceRuleFamily(store)],
          cut: (s) {
            if (s == step) throw StateError('cut');
          },
        );
        final r = await kind.writer.write(
          previewed(text),
          writeContext(gate, financeRuleKind),
        );
        expect(r.status, StoryWriteStatus.failed);
        expect(await journalOf(db), isEmpty);
        expect(await store.all(), isEmpty);
        expect(await count(ownerA), 0);
      });
    }

    // The app's box is outside the database transaction: a cut after the
    // put takes the row back, so no rule stands without its journal row.
    for (final step in [TxStep.afterApply, TxStep.afterJournal]) {
      test('a box store: a cut at ${step.name} takes the rule back', () async {
        final box = _MapStore();
        final gate = gateOf(
          db,
          extra: [FinanceRuleFamily(box)],
          cut: (s) {
            if (s == step) throw StateError('cut');
          },
        );
        final r = await FinanceRuleWriter(
          box,
          activeOwner: () => ownerA,
        ).write(previewed(text), writeContext(gate, financeRuleKind));
        expect(r.status, StoryWriteStatus.failed);
        expect(await journalOf(db), isEmpty);
        expect(box.rows, isEmpty);
      });
    }

    // The rules screen saves the row after the write was asked for and before
    // it is applied; then the journal fails.
    for (final op in [WriteOp.create, WriteOp.update, WriteOp.delete]) {
      test('a box store: a failed ${op.name} keeps what the rules screen saved '
          'before it was applied', () async {
        final box = _MapStore();
        final c = writeContext(
          _Between(
            gateOf(
              db,
              extra: [FinanceRuleFamily(box)],
              cut: (s) {
                if (s == TxStep.afterJournal) throw StateError('cut');
              },
            ),
            () => box.rows['r1'] = {
              ..._rule('r1', 'Migros', 'by hand').toMap(),
              financeRuleOwnerKey: ownerA,
            },
          ),
          financeRuleKind,
        );
        if (op != WriteOp.create) {
          box.rows['r1'] = {
            ..._rule('r1', 'Migros', 'before').toMap(),
            financeRuleOwnerKey: ownerA,
          };
        }
        final r = await FinanceRuleWriter(box, activeOwner: () => ownerA).write(
          previewed(text),
          KindWriteContext(
            ownerRef: c.ownerRef,
            key: c.key,
            recordId: 'r1',
            source: c.source,
            occurredAt: c.occurredAt,
            gate: c.gate,
            op: op,
            replaces: op == WriteOp.create ? null : 'r1',
            correction: op != WriteOp.create,
          ),
        );
        expect(r.status, StoryWriteStatus.failed);
        expect(await journalOf(db), isEmpty);
        expect(box.rows['r1']?['targetCategory'], 'by hand');
      });
    }

    test('a box store: a failed write keeps what the rules screen saved after '
        'it', () async {
      final box = _MapStore();
      final byHand = {
        ..._rule('r1', 'Migros', 'by hand').toMap(),
        financeRuleOwnerKey: ownerA,
      };
      for (final op in [WriteOp.create, WriteOp.update, WriteOp.delete]) {
        box.rows.clear();
        if (op != WriteOp.create) {
          box.rows['r1'] = {
            ..._rule('r1', 'Migros', 'before').toMap(),
            financeRuleOwnerKey: ownerA,
          };
        }
        final gate = gateOf(
          db,
          extra: [FinanceRuleFamily(box)],
          cut: (s) {
            if (s != TxStep.afterJournal) return;
            box.rows['r1'] = byHand;
            throw StateError('cut');
          },
        );
        final c = writeContext(gate, financeRuleKind);
        final r = await FinanceRuleWriter(box, activeOwner: () => ownerA).write(
          previewed(text),
          KindWriteContext(
            ownerRef: c.ownerRef,
            key: c.key,
            recordId: 'r1',
            source: c.source,
            occurredAt: c.occurredAt,
            gate: c.gate,
            op: op,
            replaces: op == WriteOp.create ? null : 'r1',
            correction: op != WriteOp.create,
          ),
        );
        expect(r.status, StoryWriteStatus.failed, reason: op.name);
        expect(box.rows['r1'], byHand, reason: op.name);
      }
    });

    test('the family names the rule owner, so the gate checks it', () async {
      final box = _MapStore()
        ..rows['r1'] = {'id': 'r1', financeRuleOwnerKey: ownerB};
      final read = await FinanceRuleFamily(box).read('r1');
      expect(read?[kTxOwnerField], ownerB);
      await FinanceRuleFamily(box).restore('r1', read);
      expect(box.rows['r1']!.containsKey(kTxOwnerField), isFalse);
    });

    test(
      'undo by the owner restores exactly; another owner changes nothing',
      () async {
        final gate = gateOf(db, extra: [FinanceRuleFamily(store)]);
        expect(await count(ownerA), 0);
        final r = await kind.writer.write(
          previewed(text),
          writeContext(gate, financeRuleKind),
        );
        expect(await count(ownerA), 1);
        final foreign = await gate.undo(r.journalId!, ownerRef: ownerB);
        expect(foreign.status, UndoStatus.foreignOwner);
        expect(await count(ownerA), 1);
        final u = await gate.undo(r.journalId!, ownerRef: ownerA);
        expect(u.status, UndoStatus.undone);
        expect(await count(ownerA), 0);
        expect(await store.all(), isEmpty);
        final again = await gate.undo(r.journalId!, ownerRef: ownerA);
        expect(again.status, UndoStatus.duplicate);
      },
    );

    test("A's story never writes into B's scope", () async {
      final gate = gateOf(db, extra: [FinanceRuleFamily(store)]);
      active = ownerB;
      final r = await kind.writer.write(
        previewed(text),
        writeContext(gate, financeRuleKind),
      );
      expect(r.status, StoryWriteStatus.foreignOwner);
      expect(await journalOf(db), isEmpty);
      expect(await count(ownerA), 0);
      expect(await count(ownerB), 0);
      active = ownerA;
      await kind.writer.write(
        previewed(text),
        writeContext(gate, financeRuleKind),
      );
      expect(await count(ownerB), 0);
      await kind.writer.settle(ownerA, '2026-12-23');
      expect(await count(ownerA), 1);
    });

    test('the writer refuses what the validator refuses', () async {
      final gate = gateOf(db, extra: [FinanceRuleFamily(store)]);
      for (final (key, value) in [
        ('pattern', 'a'),
        ('pattern', ''),
        ('pattern', '50'),
        ('pattern', 'everything'),
        ('category', 'x' * 61),
      ]) {
        final p = previewFinanceRule(
          previewed(text).withField(key, value),
          const [],
          const [],
        );
        expect(p.previewCurrent, isTrue);
        final r = await kind.writer.write(
          p,
          writeContext(gate, financeRuleKind, key: 'k-$value'),
        );
        expect(r.status, StoryWriteStatus.rejected, reason: value);
      }
      expect(await journalOf(db), isEmpty);
      expect(await store.all(), isEmpty);
    });

    test('the saved row is read by the existing rules engine', () async {
      final gate = gateOf(db, extra: [FinanceRuleFamily(store)]);
      await kind.writer.write(
        previewed(text),
        writeContext(gate, financeRuleKind),
      );
      final row = (await store.all()).single;
      expect(financeRuleOwnerKey, FinanceOwnerEnvelope.key);
      expect(FinanceOwnerEnvelope.owns(row, ownerA), isTrue);
      expect(FinanceOwnerEnvelope.owns(row, ownerB), isFalse);
      final rule = FinanceRule.fromMap(row);
      expect(rule.field, FinanceRuleField.merchant);
      expect(rule.op, FinanceRuleOp.contains);
      expect(rule.value, 'Migros');
      expect(rule.targetCategory, 'market');
      expect(rule.enabled, isTrue);
    });

    test('a gate error is a failure, never a saved rule', () async {
      final r = await kind.writer.write(
        previewed(text),
        writeContext(_Broken(), financeRuleKind),
      );
      expect(r.status, StoryWriteStatus.failed);
      expect(await store.all(), isEmpty);
    });
  });

  group('off', () {
    test('release off: the registry gives the kind to nobody', () {
      expect(kind.release, KindRelease.off);
      expect(
        StoryKinds.liveFrom(sliceOn: true, listed: () => [kind]).all,
        isEmpty,
      );
      expect(StoryKinds.forTest([kind]).byId(financeRuleKind), same(kind));
    });

    test('with the slice off the list is never read', () {
      expect(
        StoryKinds.liveFrom(
          sliceOn: false,
          listed: () => throw StateError('list read'),
        ).all,
        isEmpty,
      );
    });

    test('the list file holds the rule kind, off, over the bound store', () {
      final k = kinds070().single as FinanceRuleKind;
      expect(k.release, KindRelease.off);
      expect(k.store, isA<BoundFinanceRuleStore>());
    });

    test(
      'an unbound store reads nothing and the writer answers noGate',
      () async {
        FinanceRuleStores.current = null;
        const s = BoundFinanceRuleStore();
        expect(await s.all(), isEmpty);
        expect(() => s.get('x'), throwsStateError);
        expect(() => s.put('x', const {}), throwsStateError);
        final db = memoryDb();
        addTearDown(db.close);
        final r = await FinanceRuleWriter(s).write(
          one("Migros'u hep market kategorisine koy"),
          writeContext(gateOf(db), financeRuleKind),
        );
        expect(r.status, StoryWriteStatus.noGate);
      },
    );

    test('the rule covers only its own words and replaces nothing', () {
      expect(kind.replaces, isEmpty);
      const t = 'always put Starbucks under coffee';
      expect(one(t).span.of(t), 'put Starbucks under coffee');
    });

    test('an expense told in the same part is never dropped by the rule', () {
      const t =
          'spent 40 dollars at Tesco and always put Tesco under groceries';
      final items = proposeStory(inputOf(t), [
        ExpenseKind(),
        kind,
      ], now: writtenAt);
      final kinds = [
        for (final i in items)
          for (final a in i.alternatives) a.proposal.kindId,
      ];
      expect(kinds, containsAll(['expense', financeRuleKind]));
    });
  });
  group('the rule is read first', () {
    List<String> read(String t) => [
      for (final a in proposeStory(inputOf(t, profileCurrency: 'USD'), [
        ExpenseKind(),
        MeasureKind(),
        kind,
      ], now: writtenAt).first.alternatives)
        a.proposal.kindId,
    ];
    for (final t in [
      'always put coffee expenses in the food category',
      'kahve harcamalarını hep yemek kategorisine koy',
    ]) {
      test('no caffeine first: $t', () {
        expect(read(t).first, financeRuleKind);
        expect(read(t), contains('measure'), reason: 'still offered');
      });
    }

    test('a complete reading keeps its place', () {
      final e = _Full();
      final items = proposeStory(
        inputOf('always put coffee under food', profileCurrency: 'USD'),
        [e, kind],
        now: writtenAt,
      );
      expect(items.single.proposal.kindId, 'expense');
    });
  });
  group('the pipeline prepares the preview (KindPrepare)', () {
    late _Rows rows;
    StoryCommit commitOf(FinanceRuleKind k) => StoryCommit(
      kinds: StoryKinds.forTest([k]),
      activeOwner: () => active,
      isUndone: (_) async => false,
      gate: () => _Broken(),
    );
    StripItem itemOf(FinanceRuleKind k, String text) =>
        proposeStory(inputOf(text), [k], now: writtenAt).single;
    bool waitsForPreview(StripItem i) =>
        i.problems.any((p) => p.key == 'preview');

    setUp(() {
      rows = _Rows({
        ownerA: const [
          RulePreviewRow('t1', 'Migros alışverişi', 'general'),
          RulePreviewRow('t2', 'MIGROS JET', 'ev'),
        ],
        ownerB: const [RulePreviewRow('b1', 'Migros', 'general')],
      });
      kind = FinanceRuleKind(
        store: store,
        writer: FinanceRuleWriter(store, activeOwner: () => active),
        boundRows: rows,
      );
    });
    tearDown(() => FinanceRulePreviewSources.current = null);

    test('after propose the item waits; prepare previews the owner\'s own '
        'movements and rules, then it may be chosen', () async {
      await store.put('r-b', {
        ..._rule('r-b', 'Migros', 'other').toMap(),
        financeRuleOwnerKey: ownerB,
      });
      final c = commitOf(kind);
      final item = itemOf(kind, "Migros'u hep market kategorisine koy");
      expect(waitsForPreview(item), isTrue);
      final ready = await c.prepare(item, writtenAt);
      expect(rows.asked, [ownerA]);
      final p = ready.proposal as FinanceRuleProposal;
      expect(p.previewCurrent, isTrue);
      expect(p.preview!.matching, 2);
      expect(p.preview!.reviewIds, ['t2']);
      // Another owner's rule on the same words is no conflict here.
      expect(p.preview!.conflictRuleId, isNull);
      expect(ready.problems, isEmpty);
    });

    test('the owner\'s own rule to another category is a conflict', () async {
      await store.put('r-a', {
        ..._rule('r-a', 'migros', 'ev').toMap(),
        financeRuleOwnerKey: ownerA,
      });
      final c = commitOf(kind);
      final ready = await c.prepare(
        itemOf(kind, "Migros'u hep market kategorisine koy"),
        writtenAt,
      );
      expect(
        (ready.proposal as FinanceRuleProposal).preview!.conflictRuleId,
        'r-a',
      );
      expect(ready.problems.map((p) => p.code), contains('conflict'));
    });

    test(
      'a fix drops the preview until prepare runs on the new words',
      () async {
        final c = commitOf(kind);
        final ready = await c.prepare(
          itemOf(kind, "Migros'u hep market kategorisine koy"),
          writtenAt,
        );
        final fixed = c.fix(ready, 'category', 'yemek', writtenAt);
        expect(waitsForPreview(fixed), isTrue);
        final again = await c.prepare(fixed, writtenAt);
        final p = again.proposal as FinanceRuleProposal;
        expect(p.preview!.category, 'yemek');
        expect(again.problems, isEmpty);
      },
    );

    test(
      'without bound movements no preview is made (asked, not guessed)',
      () async {
        final bare = FinanceRuleKind(store: store);
        final item = itemOf(bare, "Migros'u hep market kategorisine koy");
        final same = await commitOf(bare).prepare(item, writtenAt);
        expect(waitsForPreview(same), isTrue);
        // Bound at start, the same kind previews.
        FinanceRulePreviewSources.current = rows;
        final ready = await commitOf(bare).prepare(item, writtenAt);
        expect(waitsForPreview(ready), isFalse);
      },
    );

    test('an unreadable rule row leaves the item asked, never a partial '
        'preview', () async {
      await store.put('r-bad', {
        'value': 'Migros',
        financeRuleOwnerKey: ownerA,
      });
      final c = commitOf(kind);
      final ready = await c.prepare(
        itemOf(kind, "Migros'u hep market kategorisine koy"),
        writtenAt,
      );
      expect(waitsForPreview(ready), isTrue);
    });

    test('a rule row without an owner stamp is not the owner\'s', () async {
      await store.put('r-old', _rule('r-old', 'Migros', 'ev').toMap());
      final ready = await commitOf(kind).prepare(
        itemOf(kind, "Migros'u hep market kategorisine koy"),
        writtenAt,
      );
      expect(ready.problems, isEmpty);
    });

    test('another account signed in: nothing is read', () async {
      final c = commitOf(kind);
      final item = itemOf(kind, "Migros'u hep market kategorisine koy");
      active = ownerB;
      final foreign = await c.prepare(item, writtenAt);
      expect(rows.asked, isEmpty);
      expect(foreign.note, StripNote.foreignOwner);
      expect(waitsForPreview(foreign), isTrue);
    });
  });
}

class _Rows implements FinanceRulePreviewRows {
  _Rows(this.byOwner);
  final Map<String, List<RulePreviewRow>> byOwner;
  final asked = <String>[];
  @override
  Future<List<RulePreviewRow>> of(String ownerRef) async {
    asked.add(ownerRef);
    return byOwner[ownerRef] ?? const [];
  }
}

class _Broken implements JournaledWriter {
  @override
  Future<WriteResult> run(TxWrite w, Future<void> Function() apply) =>
      throw StateError('storage');
  @override
  Future<UndoResult> undo(String journalId, {required String ownerRef}) =>
      throw StateError('storage');
}

/// Runs [_first] right before the write is applied.
class _Between implements JournaledWriter {
  _Between(this._gate, this._first);
  final JournaledWriter _gate;
  final void Function() _first;
  @override
  Future<WriteResult> run(TxWrite w, Future<void> Function() apply) {
    _first();
    return _gate.run(w, apply);
  }

  @override
  Future<UndoResult> undo(String journalId, {required String ownerRef}) =>
      _gate.undo(journalId, ownerRef: ownerRef);
}

class _MapStore implements FinanceRuleStore {
  final rows = <String, Map<String, Object?>>{};
  @override
  Future<Map<String, Object?>?> get(String id) async => rows[id];
  @override
  Future<void> put(String id, Map<String, Object?> row) async => rows[id] = row;
  @override
  Future<void> remove(String id) async => rows.remove(id);
  @override
  Future<List<Map<String, Object?>>> all() async => rows.values.toList();
}

/// An expense whose every field is said.
class _Full extends ExpenseKind {
  @override
  List<Proposal> propose(StoryPart part, StoryContext ctx) => [
    ExpenseProposal(
      partIndex: part.index,
      span: SourceSpan(part.start, part.start + part.text.length),
      income: false,
      amount: SourcedField(
        key: 'amount',
        spec: const MoneySpec(),
        value: const Money(100, 'USD'),
        span: SourceSpan(part.start, part.start + 1),
      ),
      day: SourcedField(
        key: 'day',
        spec: const DaySpec(),
        value: '2026-12-23',
        span: SourceSpan(part.start, part.start + 1),
      ),
      note: SourcedField(
        key: 'note',
        spec: const TextSpec(),
        value: part.text,
        span: SourceSpan(part.start, part.start + part.text.length),
      ),
      writtenAt: ctx.input.writtenAt,
      raw: part.text,
      storyText: ctx.input.text,
    ),
  ];
}
