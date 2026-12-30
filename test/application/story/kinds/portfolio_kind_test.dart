// L2-079: a holding of the portfolio from chat. No claim of a live price;
// finance and physical things apart; currencies never summed; money and
// quantity never guessed; one holding per name (requests/L2-062.md section
// 6). Synthetic values only.
import 'dart:io';

import 'package:lifeos/domain/story/story_duplicates.dart';
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/kinds/kinds_079.dart';
import 'package:lifeos/application/story/kinds/portfolio_kind.dart';
import 'package:lifeos/application/story/story_commit.dart';
import 'package:lifeos/application/story/story_kinds.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_pipeline.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import 'finance_story_support.dart';

/// The assets table of the finance family, read the way the portfolio
/// screen reads it (owner, not deleted); the currency per owner as the
/// finance profile keeps it.
class _Port implements FinancePortfolioPort {
  _Port(this.db);
  final AppDatabase db;
  final currencies = <String, String?>{ownerA: 'TRY', ownerB: 'TRY'};

  @override
  Future<String?> currency(String ownerRef) async => currencies[ownerRef];

  @override
  Future<List<PortfolioRecord>> holdings(String ownerRef) async => [
    for (final r
        in await (db.select(db.assets)
              ..where((t) => t.ownerRef.equals(ownerRef))
              ..where((t) => t.deletedAt.isNull()))
            .get())
      PortfolioRecord(
        id: r.id,
        name: r.assetName,
        type: r.assetType,
        quantity: r.quantity,
        unitPrice: r.avgPrice,
        value: r.currentValueOverride,
      ),
  ];

  @override
  Future<void> put(
    String ownerRef,
    String recordId,
    PortfolioRecord row, {
    required bool create,
  }) async {
    final now = DateTime.utc(2026, 12, 24);
    if (create) {
      await db
          .into(db.assets)
          .insert(
            AssetsCompanion.insert(
              id: recordId,
              ownerRef: Value(ownerRef),
              assetName: row.name,
              assetType: row.type,
              quantity: Value(row.quantity),
              avgPrice: Value(row.unitPrice),
              currentValueOverride: Value(row.value),
              createdAt: now,
              updatedAt: now,
            ),
          );
    } else {
      await (db.update(db.assets)
            ..where((t) => t.id.equals(recordId))
            ..where((t) => t.ownerRef.equals(ownerRef)))
          .write(
            AssetsCompanion(
              quantity: Value(row.quantity),
              avgPrice: Value(row.unitPrice),
              currentValueOverride: Value(row.value),
              updatedAt: Value(now),
            ),
          );
    }
  }
}

/// Changes the portfolio currency right after the writer's first read.
class _SwapPort implements FinancePortfolioPort {
  _SwapPort(this.inner);
  final _Port inner;
  var reads = 0;

  @override
  Future<String?> currency(String ownerRef) async =>
      reads++ == 0 ? inner.currency(ownerRef) : 'USD';

  @override
  Future<List<PortfolioRecord>> holdings(String ownerRef) =>
      inner.holdings(ownerRef);

  @override
  Future<void> put(
    String ownerRef,
    String recordId,
    PortfolioRecord row, {
    required bool create,
  }) => inner.put(ownerRef, recordId, row, create: create);
}

/// Shows nothing at the first read, the saved rows inside the transaction.
class _LatePort extends _SwapPort {
  _LatePort(super.inner);
  var listed = 0;

  @override
  Future<String?> currency(String ownerRef) => inner.currency(ownerRef);

  @override
  Future<List<PortfolioRecord>> holdings(String ownerRef) async =>
      listed++ == 0 ? const [] : inner.holdings(ownerRef);
}

/// (sentence, profile, name, type, quantity words, quantity, unit, amount
/// words, minor, currency, role, role words).
const _worded = [
  (
    "10 Apple hissem var, tanesi 180 dolardan aldım",
    'USD',
    'Apple',
    'stock',
    '10',
    10.0,
    'unit',
    '180 dolardan',
    18000,
    'USD',
    'unit',
    'tanesi 180 dolardan',
  ),
  (
    "THYAO hissesinden değil, 100 adet ASELS hissesi aldım 4.500 TL'ye",
    'TRY',
    null,
    null,
    null,
    null,
    null,
    null,
    null,
    null,
    null,
    null,
  ),
  (
    "100 adet ASELS hissesi aldım 4.500 TL'ye",
    'TRY',
    'ASELS',
    'stock',
    '100',
    100.0,
    'unit',
    '4.500 TL',
    450000,
    'TRY',
    'total',
    "4.500 TL'ye",
  ),
  (
    'I bought 20 shares of Tesla at \$250 each',
    'USD',
    'Tesla',
    'stock',
    '20',
    20.0,
    'unit',
    '\$250',
    25000,
    'USD',
    'unit',
    'at \$250 each',
  ),
  (
    'I own 15 Microsoft shares worth \$6000',
    'USD',
    'Microsoft',
    'stock',
    '15',
    15.0,
    'unit',
    '\$6000',
    600000,
    'USD',
    'value',
    'worth \$6000',
  ),
  (
    'I bought 0.5 BTC for \$20,000',
    'USD',
    'BTC',
    'crypto',
    '0.5',
    0.5,
    'unit',
    '\$20,000',
    2000000,
    'USD',
    'total',
    'for \$20,000',
  ),
  (
    '2 ethereum aldım toplam 9000 dolar',
    'USD',
    'ethereum',
    'crypto',
    '2',
    2.0,
    'unit',
    '9000 dolar',
    900000,
    'USD',
    'total',
    'toplam 9000 dolar',
  ),
  (
    '50 gram altınım var 150.000 TL değerinde',
    'TRY',
    'altın',
    'gold',
    '50',
    50.0,
    'gram',
    '150.000 TL',
    15000000,
    'TRY',
    'value',
    '150.000 TL değerinde',
  ),
  (
    'tengo 10 acciones de Apple por 1800 euros',
    'EUR',
    'Apple',
    'stock',
    '10',
    10.0,
    'unit',
    '1800 euros',
    180000,
    'EUR',
    'total',
    'por 1800 euros',
  ),
  (
    'ich habe 10 Apple-Aktien für 1800 Euro gekauft',
    'EUR',
    'Apple',
    'stock',
    '10',
    10.0,
    'unit',
    '1800 Euro',
    180000,
    'EUR',
    'total',
    'für 1800 Euro',
  ),
  (
    'ich habe 20 Gramm Gold für 1500 Euro gekauft',
    'EUR',
    'Gold',
    'gold',
    '20',
    20.0,
    'gram',
    '1500 Euro',
    150000,
    'EUR',
    'total',
    'für 1500 Euro',
  ),
];

/// Joined letter, plain letter, and the letter with a separate mark.
const _circumflexPairs = [('Kâğıt', 'Kağıt'), ('Kağıt', 'Ka\u0302ğıt')];

void main() {
  late AppDatabase db;
  late _Port port;
  late PortfolioKind kind;
  var active = ownerA;

  setUp(() {
    db = memoryDb();
    port = _Port(db);
    active = ownerA;
    kind = PortfolioKind(port: port, activeOwner: () => active);
  });
  tearDown(() => db.close());

  List<Proposal> all(String text, {String? profile = 'TRY'}) =>
      proposeAll(kind, inputOf(text, profileCurrency: profile));

  PortfolioProposal one(String text, {String? profile = 'TRY'}) {
    final ps = all(text, profile: profile);
    expect(ps, hasLength(1), reason: text);
    return ps.single as PortfolioProposal;
  }

  Future<List<Map<String, Object?>>> movements() async => [
    for (final r in await db.select(db.financeTransactions).get()) r.toJson(),
  ];

  group('every value has its exact words', () {
    for (final (
          t,
          profile,
          name,
          type,
          qWords,
          qty,
          unit,
          aWords,
          minor,
          cur,
          role,
          rWords,
        )
        in _worded) {
      if (name == null) {
        test('a refusal in the sentence gives nothing: $t', () {
          expect(all(t, profile: profile), isEmpty);
        });
        continue;
      }
      test(t, () {
        final input = inputOf(t, profileCurrency: profile);
        final p = one(t, profile: profile);
        expectSourced(p, t, {
          'name': name,
          'quantity': qWords!,
          'amount': aWords!,
          'role': rWords!,
        });
        expect(p.type, type);
        expect(p.quantity, Quantity(qty!, unit!));
        expect(p.amount, Money(minor!, cur!));
        expect(p.role, role);
        expect(kind.validate(p, contextOf(input)), isEmpty);
        expect(checkOf(kind, p, input).canSave(0), isTrue);
      });
    }
  });

  group('no claim of a live price', () {
    for (final t in [
      'Bitcoin is at \$90,000 now',
      'Apple hissesi bugün 180 dolar',
      'gram altın 3000 TL olmuş',
      'Tesla stock price is \$250',
      'el oro está a 2000 euros',
      'der Goldpreis liegt bei 2000 Euro',
      'how much is my Bitcoin worth?',
      'Apple hisselerim ne kadar eder?',
    ]) {
      test('a price without a holding gives nothing: $t', () {
        expect(all(t, profile: 'USD'), isEmpty);
      });
    }

    test('the kind looks up no price: no network, no price source', () {
      final src = File(
        'lib/application/story/kinds/portfolio_kind.dart',
      ).readAsStringSync();
      for (final banned in [
        'package:http',
        'package:dio',
        'dart:io',
        'HttpClient',
        'Uri.parse',
        'supabase',
        'quote',
        'ticker',
      ]) {
        expect(src, isNot(contains(banned)), reason: banned);
      }
    });

    test('no value told: asked, never filled from a price', () {
      final p = one('10 Apple hissem var', profile: 'USD');
      expect(p.amount, isNull);
      expect(p.role, isNull);
      expect(
        kind.validate(p, contextOf(inputOf('10 Apple hissem var'))),
        containsAll(const [
          FieldProblem('amount', 'asked'),
          FieldProblem('role', 'asked'),
        ]),
      );
    });

    test('the total is the person\'s own numbers in one currency', () async {
      final gate = gateOf(db);
      await kind.writer.write(
        one('10 Apple hissem var, tanesi 180 TL\'den aldım'),
        writeContext(gate, portfolioKind),
      );
      await kind.writer.write(
        one('50 gram altınım var 150.000 TL değerinde'),
        writeContext(gate, portfolioKind, key: 'story:in2:in2:0:0:1'),
      );
      await kind.writer.write(
        one('2 ethereum aldım toplam 9000 TL'),
        writeContext(gate, portfolioKind, key: 'story:in3:in3:0:0:1'),
      );
      expect(await kind.totals.single.read(_q(ownerA)), {
        'holdings': 3,
        'TRY': 180000 + 15000000 + 900000,
      });
      expect(await movements(), isEmpty, reason: 'buying is no movement');
    });
  });

  group('finance and physical things apart', () {
    for (final t in [
      'arabam var 800.000 TL değerinde',
      'altın bileziğim var 20 gram 60.000 TL',
      'I have a gold watch worth \$5000',
      'I bought a house for \$300,000',
      'tengo un anillo de oro de 500 euros',
      'ich habe eine Wohnung für 300.000 Euro gekauft',
    ]) {
      test('no holding: $t', () => expect(all(t, profile: 'USD'), isEmpty));
    }
  });

  group('currencies are never summed together', () {
    test('another currency than the portfolio is refused', () async {
      final input = inputOf('I bought 0.5 BTC for \$20,000');
      final p = one('I bought 0.5 BTC for \$20,000');
      expect(
        kind.validate(p, contextOf(input)),
        contains(const FieldProblem('amount', 'currency')),
      );
      final r = await kind.writer.write(
        p,
        writeContext(gateOf(db), portfolioKind),
      );
      expect(r.error, 'currency');
      expect(await port.holdings(ownerA), isEmpty);
      expect(await journalOf(db), isEmpty);
    });

    test('no portfolio currency: refused, never assumed', () async {
      port.currencies[ownerA] = null;
      final p = one('50 gram altınım var 150.000 TL değerinde');
      final r = await kind.writer.write(
        p,
        writeContext(gateOf(db), portfolioKind),
      );
      expect(r.error, 'currency');
      expect(
        kind.validate(
          p,
          contextOf(
            inputOf(
              '50 gram altınım var 150.000 TL değerinde',
              profileCurrency: null,
            ),
          ),
        ),
        contains(const FieldProblem('amount', 'currency')),
      );
    });

    test('a currency changed between check and write stops it', () async {
      final k = PortfolioKind(port: _SwapPort(port), activeOwner: () => active);
      final r = await k.writer.write(
        one('50 gram altınım var 150.000 TL değerinde'),
        writeContext(gateOf(db), portfolioKind),
      );
      expect(r.status, StoryWriteStatus.failed);
      expect(await port.holdings(ownerA), isEmpty);
      expect(await journalOf(db), isEmpty);
    });
  });

  group('asked, never guessed', () {
    for (final t in [
      '5 çeyrek altınım var 50.000 TL değerinde',
      '2 ons altınım var 150.000 TL değerinde',
      'altınım var 150.000 TL değerinde',
    ]) {
      test('gold only in grams: $t', () {
        expect(one(t).quantity, isNull);
      });
    }

    for (final t in [
      'Apple hisselerim var 1800 TL',
      '10 Apple hissem var 1800 TL 200 TL',
      '10 Apple hissem var 1800 TL tanesi 2000 TL',
    ]) {
      test('amount or what it stands for asked: $t', () {
        final p = one(t);
        expect(
          p.amount == null || p.role == null || p.quantity == null,
          isTrue,
        );
        expect(kind.validate(p, contextOf(inputOf(t))), isNotEmpty);
      });
    }

    test('the quantity is no amount', () {
      final p = one('100 adet ASELS hissesi aldım');
      expect(p.quantity, const Quantity(100, 'unit'));
      expect(p.amount, isNull);
    });

    for (final t in [
      'BTC ve altınım var 100.000 TL',
      '0.5 BTC and 2 ETH bought for \$20,000',
      'Apple ve Tesla hisselerim var 5000 TL',
    ]) {
      test('two holdings in one sentence: nothing or name asked: $t', () {
        final ps = all(t);
        expect(ps.every((p) => (p as PortfolioProposal).name == null), isTrue);
      });
    }
  });

  group('a sale, a wish or more is no holding', () {
    for (final t in [
      '10 Apple hissemi sattım 1800 dolara',
      'I sold 0.5 BTC for \$20,000',
      'vendí 10 acciones de Apple por 1800 euros',
      'ich habe 10 Apple-Aktien verkauft',
      '10 Apple hissesi alacağım',
      'I want to buy 10 Tesla shares',
      '10 Apple hissesi daha aldım 1800 dolara',
      'I bought 10 more Tesla shares at \$250 each',
      'I don\'t have any Bitcoin',
      'hiç altınım yok',
    ]) {
      test(t, () => expect(all(t, profile: 'USD'), isEmpty));
    }
  });

  group('review round 1: no wrong record from one tap', () {
    test('an amount of another thing in the sentence stays its own', () {
      for (final (t, cur) in [
        ('10 Apple hissem var, dün markete 200 TL harcadım', 'TRY'),
        ('I bought 0.5 BTC and a coffee for \$5', 'USD'),
        ('10 Apple hissem var, kahve için 50 TL verdim', 'TRY'),
      ]) {
        final p = one(t, profile: cur);
        expect(p.amount, isNull, reason: t);
        expect(p.role, isNull, reason: t);
      }
    });

    test('the expense beside a holding is not replaced', () {
      const t = '10 Apple hissem var, dün markete 200 TL harcadım';
      final items = proposeStory(inputOf(t), [
        ExpenseKind(),
        kind,
      ], now: writtenAt);
      final kinds = [
        for (final i in items)
          for (final a in i.alternatives) a.proposal.kindId,
      ];
      expect(kinds, containsAll(['expense', portfolioKind]));
    });

    for (final t in [
      "10 Apple hissem vardı, tanesi 180 dolardan aldım",
      'I used to own 2 ETH, bought at \$500 each',
      'I had 2 ETH bought at \$500 each',
      'I could have bought 1 BTC at \$100',
      'if I bought 1 BTC at \$100',
      'keşke 1 bitcoin alsaydım 100 dolara',
      'My dad bought 0.5 BTC for \$20,000',
      "Ahmet'in 10 Apple hissesi var, tanesi 180 dolardan",
      'babam 50 gram altın aldı 150.000 TL',
      'mi padre tiene 10 acciones de Apple por 1800 euros',
      'mein Vater hat 10 Apple-Aktien für 1800 Euro gekauft',
      '50 gram altınım var, hepsi bilezik, 150.000 TL değerinde',
      '20 gram altın zincirim var 40.000 TL değerinde',
      'I have a gold chain of 20 grams worth \$2000',
      'I bought 10 extra Apple shares at \$180',
      'I bought an additional 10 Apple shares at \$180',
      'my new Apple shares, 10 of them at \$180 each',
      'Bitcoin has hit \$90,000',
      "I've got Bitcoin at \$90,000",
    ]) {
      test('no holding: $t', () => expect(all(t, profile: 'USD'), isEmpty));
    }

    for (final t in [
      "I have 0.5 BTC, it's at \$90,000 now",
      '0,5 bitcoinim var, şu an 3 milyon TL',
      'tengo 0,5 bitcoin, ahora cotiza a 90000 dólares',
    ]) {
      test('a price of the market is no paid price: $t', () {
        final p = one(t, profile: 'USD');
        expect(p.amount, isNull);
        expect(p.role, isNull);
      });
    }

    for (final t in ['I bought \$500 BTC', '₺500 bitcoin aldım']) {
      test('money is no quantity: $t', () {
        expect(one(t, profile: 'USD').quantity, isNull);
      });
    }
  });

  group('review round 2: no wrong record from one tap', () {
    for (final t in [
      '0.250 BTC aldım, toplam 500.000 TL',
      'I bought 0,250 BTC for 500,000 TRY',
      '1.000 Apple hissem var toplam 5000 TL',
    ]) {
      test('a decimal or a thousand is asked: $t', () {
        expect(one(t).quantity, isNull);
      });
    }

    test('more than an amount is no price per unit', () {
      for (final t in [
        "100.000 TL'den fazla değerinde 50 gram altınım var",
        '100.000 liradan fazla değerinde 50 gram altınım var',
      ]) {
        expect(one(t).role, isNot('unit'), reason: t);
      }
    });

    test('a currency code before a number is no quantity', () {
      expect(
        one('USD 1800 Apple shares I own', profile: 'USD').quantity,
        isNull,
      );
      expect(one('TL 500 bitcoin aldım').quantity, isNull);
    });
  });

  group('one holding per name; keep or replace', () {
    const t = "10 Apple hissem var, tanesi 180 TL'den aldım";

    test('the saved one is the same; a second create is refused', () async {
      final gate = gateOf(db);
      await kind.writer.write(one(t), writeContext(gate, portfolioKind));
      final existing = await kind.existingOn(ownerA, '2026-12-24');
      expect(existing.single.summary, 'Apple · 10 · 1800.00 TRY');
      final again = one("12 APPLE hissem var, tanesi 200 TL'den aldım");
      expect(kind.same(again, existing.single), isTrue);
      final r = await kind.writer.write(
        again,
        writeContext(gate, portfolioKind, key: 'story:in2:in2:0:0:1'),
      );
      expect(r.error, 'exists');
      expect(await port.holdings(ownerA), hasLength(1));
    });

    test('a holding name is the same with and without the circumflex', () {
      final p = one(t);
      for (final (saved, said) in _circumflexPairs) {
        final a = p.withField('name', saved);
        final b = p.withField('name', said);
        expect(kind.sameProposal(a, b), isTrue, reason: said);
      }
    });

    test('BTC and Bitcoin are one holding', () {
      final a = one('I bought 0.5 BTC for 20000 TL');
      final b = one('1 bitcoin aldım toplam 40000 TL');
      expect(kind.sameProposal(a, b), isTrue);
    });

    test('replace sets what was told, keeps the saved name and type', () async {
      final gate = gateOf(db);
      final first = writeContext(gate, portfolioKind);
      await kind.writer.write(one(t), first);
      final r = await kind.writer.write(
        one('12 APPLE hissem var toplam 2400 TL'),
        _update(gate, first.recordId),
      );
      expect(r.status, StoryWriteStatus.applied);
      final h = (await port.holdings(ownerA)).single;
      expect(h.name, 'Apple');
      expect(h.type, 'stock');
      expect(h.quantity, 12);
      expect(h.unitPrice, 200);
      expect(h.value, isNull);
    });

    test(
      'a worth keeps the paid price; a paid price drops the worth',
      () async {
        final gate = gateOf(db);
        final first = writeContext(gate, portfolioKind);
        await kind.writer.write(one(t), first);
        await kind.writer.write(
          one('10 Apple hissem var 2500 TL değerinde'),
          _update(gate, first.recordId),
        );
        var h = (await port.holdings(ownerA)).single;
        expect(h.unitPrice, 180);
        expect(h.value, 2500);
        await kind.writer.write(
          one("10 Apple hissem var, tanesi 190 TL'den aldım"),
          KindWriteContext(
            ownerRef: ownerA,
            key: 'story:in8:in8:0:0:1',
            recordId: first.recordId,
            source: WriteSource.chat,
            occurredAt: writtenAt,
            gate: gate,
            op: WriteOp.update,
            replaces: first.recordId,
          ),
        );
        h = (await port.holdings(ownerA)).single;
        expect(h.unitPrice, 190);
        expect(h.value, isNull);
      },
    );

    test('an update of another holding is refused', () async {
      final gate = gateOf(db);
      final first = writeContext(gate, portfolioKind);
      await kind.writer.write(one(t), first);
      final r = await kind.writer.write(
        one('20 Tesla hissem var toplam 5000 TL'),
        _update(gate, first.recordId),
      );
      expect(r.error, 'replaces');
    });

    test('a retry of the same write is the same row', () async {
      final gate = gateOf(db);
      final c = writeContext(gate, portfolioKind);
      await kind.writer.write(one(t), c);
      final r = await kind.writer.write(one(t), c);
      expect(r.status, StoryWriteStatus.duplicate);
      expect(await port.holdings(ownerA), hasLength(1));
    });

    test('one saved between check and write stops the write', () async {
      await port.put(
        ownerA,
        'other',
        const PortfolioRecord(
          id: 'other',
          name: 'apple',
          type: 'stock',
          quantity: 1,
        ),
        create: true,
      );
      final k = PortfolioKind(port: _LatePort(port), activeOwner: () => active);
      final r = await k.writer.write(
        one(t),
        writeContext(gateOf(db), portfolioKind),
      );
      expect(r.status, StoryWriteStatus.failed);
      expect(await port.holdings(ownerA), hasLength(1));
      expect(await journalOf(db), isEmpty);
    });

    test(
      'confirm writes once through the pipeline; skip writes nothing',
      () async {
        final commit = StoryCommit(
          kinds: StoryKinds.forTest([kind]),
          activeOwner: () => active,
          isUndone: (_) async => false,
          gate: () => gateOf(db),
        );
        final items = proposeStory(inputOf(t), [kind], now: writtenAt);
        final skipped = commit.drop(items.single);
        expect(skipped.state, StripItemState.dropped);
        expect(await port.holdings(ownerA), isEmpty);
        expect(await journalOf(db), isEmpty);

        final saved = await commit.choose(items.single, ownerRefNow: ownerA);
        expect(saved.state, StripItemState.saved);
        expect(await port.holdings(ownerA), hasLength(1));
        expect(await journalOf(db), hasLength(1));
        expect(await movements(), isEmpty);
      },
    );
  });

  group('gate, undo, two accounts', () {
    const t = "10 Apple hissem var, tanesi 180 TL'den aldım";

    for (final step in [
      TxStep.afterRead,
      TxStep.afterApply,
      TxStep.afterJournal,
    ]) {
      test('a cut at ${step.name} leaves nothing', () async {
        final gate = gateOf(
          db,
          cut: (s) {
            if (s == step) throw StateError('cut');
          },
        );
        final r = await kind.writer.write(
          one(t),
          writeContext(gate, portfolioKind),
        );
        expect(r.status, StoryWriteStatus.failed);
        expect(await port.holdings(ownerA), isEmpty);
        expect(await journalOf(db), isEmpty);
      });
    }

    test(
      'undo by the owner removes it; another owner changes nothing',
      () async {
        final gate = gateOf(db);
        final r = await kind.writer.write(
          one(t),
          writeContext(gate, portfolioKind),
        );
        expect(
          (await gate.undo(r.journalId!, ownerRef: ownerB)).status,
          UndoStatus.foreignOwner,
        );
        expect(await port.holdings(ownerA), hasLength(1));
        expect(
          (await gate.undo(r.journalId!, ownerRef: ownerA)).status,
          UndoStatus.undone,
        );
        expect(await port.holdings(ownerA), isEmpty);
        expect(await kind.totals.single.read(_q(ownerA)), {'holdings': 0});
      },
    );

    test('undo of a replace brings the saved row back', () async {
      final gate = gateOf(db);
      final first = writeContext(gate, portfolioKind);
      await kind.writer.write(one(t), first);
      final r = await kind.writer.write(
        one('12 Apple hissem var toplam 2400 TL'),
        _update(gate, first.recordId),
      );
      await gate.undo(r.journalId!, ownerRef: ownerA);
      final h = (await port.holdings(ownerA)).single;
      expect(h.quantity, 10);
      expect(h.unitPrice, 180);
    });

    test("A's story never writes into B's scope", () async {
      active = ownerB;
      final r = await kind.writer.write(
        one(t),
        writeContext(gateOf(db), portfolioKind),
      );
      expect(r.status, StoryWriteStatus.foreignOwner);
      expect(await journalOf(db), isEmpty);
      expect(await port.holdings(ownerA), isEmpty);
      expect(await port.holdings(ownerB), isEmpty);
    });

    test("B's holdings are never A's: not counted, not the same", () async {
      active = ownerB;
      await kind.writer.write(
        one(t),
        writeContext(gateOf(db), portfolioKind, owner: ownerB),
      );
      expect(await kind.existingOn(ownerA, '2026-12-24'), isEmpty);
      expect(await kind.totals.single.read(_q(ownerA)), {'holdings': 0});
    });

    test('the writer refuses what the validator refuses', () async {
      final r = await kind.writer.write(
        one('10 Apple hissem var'),
        writeContext(gateOf(db), portfolioKind),
      );
      expect(r.status, StoryWriteStatus.rejected);
      expect(await journalOf(db), isEmpty);
    });

    test('no store bound: no write', () async {
      final r = await PortfolioKind().writer.write(
        one(t),
        writeContext(gateOf(db), portfolioKind),
      );
      expect(r.status, StoryWriteStatus.noGate);
    });

    test('one journal row: no words in plain columns', () async {
      await kind.writer.write(one(t), writeContext(gateOf(db), portfolioKind));
      final j = await journalOf(db);
      expect(j, hasLength(1));
      expect(j.single['op'], 'create');
      expect(j.single['owner_ref'], ownerA);
      for (final e in j.single.entries) {
        if (e.key == 'inverse_enc') continue;
        expect('${e.value}', isNot(contains('Apple')), reason: e.key);
        expect(
          '${e.value}',
          isNot(matches(RegExp(r'(?<!\d)(?:180|18000)(?:\.0+)?(?!\d)'))),
          reason: e.key,
        );
      }
    });
  });

  group('off', () {
    test('release off; listed once; replaces the expense on its words', () {
      expect(kind.release, KindRelease.off);
      expect(kinds079().map((k) => k.id), [portfolioKind]);
      expect(kind.routes, {MessageRoute.record});
      expect(kind.replaces, {'expense'});
      expect(
        StoryKinds.liveFrom(sliceOn: true, listed: () => [kind]).all,
        isEmpty,
      );
    });

    test('the model path gives no holding', () {
      final ctx = contextOf(inputOf('10 Apple hissem var'));
      expect(kind.fromModel(const {'kind': portfolioKind}, 0, ctx), isNull);
    });

    test('an expense of the same story on other words stays', () {
      const t =
          "dün markete 300 TL harcadım. 10 Apple hissem var, tanesi 180 TL'den aldım";
      final items = proposeStory(inputOf(t), [
        ExpenseKind(),
        kind,
      ], now: writtenAt);
      final kinds = [
        for (final i in items)
          for (final a in i.alternatives) a.proposal.kindId,
      ];
      expect(kinds, containsAll(['expense', portfolioKind]));
    });
  });

  group('two saved names that differ only by a mark or a dot', () {
    for (final (older, newer) in [('Kar', 'Kâr'), ('kır', 'kir')]) {
      test('$older and $newer: each is met by its own spelling', () async {
        for (final (id, name) in [('old', older), ('new', newer)]) {
          await port.put(
            ownerA,
            id,
            PortfolioRecord(id: id, name: name, type: 'stock', quantity: 1),
            create: true,
          );
        }
        for (final (id, name) in [('old', older), ('new', newer)]) {
          final twin = await savedTwin(
            kind,
            one(
              "10 Apple hissem var, tanesi 180 TL'den aldım",
            ).withField('name', name),
            ownerA,
          );
          expect(twin?.recordId, id, reason: name);
        }
      });
    }
  });
}

KindWriteContext _update(JournaledWriter gate, String recordId) =>
    KindWriteContext(
      ownerRef: ownerA,
      key: 'story:in9:in9:0:0:1',
      recordId: recordId,
      source: WriteSource.chat,
      occurredAt: writtenAt,
      gate: gate,
      op: WriteOp.update,
      replaces: recordId,
    );

TotalQuery _q(String owner) =>
    TotalQuery(ownerRef: owner, day: '2026-12-24', period: TotalPeriod.month);
