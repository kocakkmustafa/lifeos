// L2-067: a vehicle or a household thing from chat, its warranty date and
// one reminder on the right thing; the cost stays ONE expense
// (requests/L2-062.md sections 6 and 8). Synthetic values only.
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/asset_kind.dart';
import 'package:lifeos/application/story/kinds/asset_story_port.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/kinds/kinds_067.dart';
import 'package:lifeos/application/story/story_origin_store.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/write_families/families_042.dart';
import 'package:lifeos/domain/model_check/model_answer_sources.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_totals.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

import 'finance_story_support.dart';

class _People implements EntityDirectory {
  @override
  Future<List<EntityRef>> entitiesOf(String ownerRef) async => const [
    EntityRef(kind: EntityKind.person, id: 'p1', label: 'Ayşe'),
  ];
}

void main() {
  late AppDatabase db;
  late GateAssetStoryPort port;
  late AssetKind kind;
  late DriftJournaledWriter gate;
  var scope = 'a';
  String active() => 'acct:$scope';

  setUp(() {
    db = memoryDb();
    scope = 'a';
    port = GateAssetStoryPort(
      db,
      scope: () => scope,
      clock: () => DateTime.utc(2026, 12, 23),
    );
    kind = AssetKind(port: port, activeOwner: active);
    gate = gateOf(db);
  });
  tearDown(() => db.close());

  List<AssetProposal> all(String text, {bool? dayFirst}) => [
    for (final p in proposeAll(kind, inputOf(text))) p as AssetProposal,
  ];

  AssetProposal one(String text) {
    final ps = all(text);
    expect(ps, hasLength(1), reason: text);
    return ps.single;
  }

  Future<AssetProposal> ready(String text, {String owner = ownerA}) async =>
      await kind.prepare(one(text), owner) as AssetProposal;

  List<FieldProblem> problems(AssetProposal p) =>
      kind.validate(p, contextOf(inputOf('x')));

  Future<String> seed(String name, String cls, {String? warranty}) async {
    final id = 'seed-$name-$scope';
    await port.createThing(
      active(),
      id,
      name: name,
      kind: cls,
      warrantyUntil: warranty,
    );
    return id;
  }

  Future<KindWriteResult> write(
    Proposal p, {
    String key = 'story:in1:i1:0',
    WriteOp op = WriteOp.create,
    String? replaces,
    String owner = ownerA,
  }) => kind.writer.write(
    p,
    KindWriteContext(
      ownerRef: owner,
      key: key,
      recordId: '$assetKindId:$key',
      source: WriteSource.chat,
      occurredAt: writtenAt,
      gate: gate,
      op: op,
      replaces: replaces,
    ),
  );

  test('the journal kinds are those of the asset family', () {
    expect(assetJournalKind, Kinds042.asset);
    expect(assetReminderJournalKind, Kinds042.assetReminder);
  });

  test('listed once, off until its release step', () {
    final ks = kinds067();
    expect(ks.single, isA<AssetKind>());
    expect(ks.single.release, KindRelease.off);
    expect(ks.single.id, assetKindId);
  });

  group('a thing bought now', () {
    for (final (t, name, cls) in [
      ('yeni bir buzdolabı aldım', 'buzdolabı', 'appliance'),
      ('bugün araba aldım', 'araba', 'vehicle'),
      ('I bought a new laptop', 'laptop', 'electronics'),
      ('ich habe eine Waschmaschine gekauft', 'Waschmaschine', 'appliance'),
      ('compré un coche', 'coche', 'vehicle'),
    ]) {
      test(t, () {
        final p = one(t);
        expect(p.act, AssetAct.thing);
        expectSourced(p, inputOf(t).text, {'name': name, 'kind': name});
        expect(p.name, name);
        expect(p.thingKind, cls);
        expect(p.purchaseDay, '2026-12-23');
        expect(p.field('warranty'), isNull);
        expect(problems(p), isEmpty);
      });
    }

    test('a thing named with an ending gets its name asked', () {
      final p = one('arabamı dün aldım');
      expect(p.name, isNull);
      expect(p.thingKind, 'vehicle');
      expect(p.purchaseDay, '2026-12-22');
      expect(problems(p), contains(const FieldProblem('name', 'asked')));
    });

    test('a warranty in years counts from the purchase day', () {
      const t = '2 yıl garantili çamaşır makinesi aldım';
      final p = one(t);
      expect(p.warrantyUntil, '2028-12-23');
      final w = p.field('warranty')!;
      expect(w.span!.of(t), '2 yıl');
      expect(w.conversion, SourceConversion.dayWords);
      expect(
        one('I bought a fridge with a two-year warranty').warrantyUntil,
        '2028-12-23',
      );
    });

    test('a warranty told with a date, and one without a day', () {
      expect(
        one(
          'buzdolabı aldım, garantisi 01.03.2029 tarihine kadar',
        ).warrantyUntil,
        '2029-03-01',
      );
      final p = one('buzdolabı aldım, garantisi Mart 2029 a kadar');
      expect(p.warrantyUntil, isNull);
      expect(problems(p), contains(const FieldProblem('warranty', 'asked')));
    });

    test('one cost: no money here, the expense of the same words stays', () {
      const t = "yeni araba aldım 900.000 TL'ye";
      final p = one(t);
      expect(p.fields.where((f) => f.spec is MoneySpec), isEmpty);
      expect(p.toJson().keys, isNot(contains('amount')));
      expect(kind.replaces, isEmpty);
      final expenses = proposeAll(ExpenseKind(), inputOf(t));
      expect(expenses, hasLength(1));
    });

    test('a wish, a sale, someone else, a question: nothing', () {
      for (final t in [
        'araba almak istiyorum',
        'arabamı sattım',
        'annem buzdolabı aldı',
        'my dad bought a car',
        'I want to buy a new phone',
        'araba aldın mı?',
        'ich werde ein Auto kaufen',
      ]) {
        expect(all(t), isEmpty, reason: t);
      }
    });

    test('two classes in one sentence: nothing', () {
      expect(all('araba ve telefon aldım'), isEmpty);
    });
  });

  group('the right thing', () {
    test('a warranty date goes to the thing its class names', () async {
      final fridge = await seed('Buzdolabı', 'appliance');
      await seed('Corolla', 'vehicle');
      const t = "buzdolabının garantisi 01.03.2028'e kadar";
      final p = await ready(t);
      expect(p.act, AssetAct.warranty);
      expect(p.thingId, fridge);
      expect(p.warrantyUntil, '2028-03-01');
      expect(p.field('warranty')!.span!.of(t), '01.03.2028');
      expect(problems(p), isEmpty);

      final r = await write(p);
      expect(r.status, StoryWriteStatus.applied);
      expect(r.recordId, fridge);
      final row = await (db.select(
        db.physicalAssets,
      )..where((x) => x.id.equals(fridge))).getSingle();
      expect(row.warrantyUntil, '2028-03-01');
      final j = await journalOf(db);
      expect(j.last['kind'], Kinds042.asset);
      expect(j.last['record_id'], fridge);

      final u = await gate.undo(r.journalId!, ownerRef: ownerA);
      expect(u.status, UndoStatus.undone);
      final back = await (db.select(
        db.physicalAssets,
      )..where((x) => x.id.equals(fridge))).getSingle();
      expect(back.warrantyUntil, isNull);
    });

    test('its saved name wins over the class', () async {
      await seed('Clio', 'vehicle');
      final corolla = await seed('Corolla', 'vehicle');
      const t = "Corolla'nın yağ değişimi 15.01.2027";
      final p = await ready(t);
      expect(p.thingId, corolla);
      expect(p.field('thing')!.span!.of(t), 'Corolla');
      expect(p.reminderKind, 'oil_change');
      expect(p.dueDay, '2027-01-15');
    });

    group('two names that differ by the circumflex', () {
      Future<List<String>> offered(String words) async => [
        ...((await ready(words)).field('thing')!.spec as ChoiceSpec).options,
      ];

      test('each is met by its own spelling', () async {
        final plain = await seed('Lale', 'vehicle');
        final marked = await seed('Lâle', 'vehicle');
        expect(
          (await ready("Lale'nin yağ değişimi 15.01.2027")).thingId,
          plain,
        );
        expect(
          (await ready("Lâle'nin yağ değişimi 15.01.2027")).thingId,
          marked,
        );
      });

      test('both in the words: both are offered', () async {
        final plain = await seed('Lale', 'vehicle');
        final marked = await seed('Lâle', 'vehicle');
        expect(await offered('Lale ve Lâle yağ değişimi 15.01.2027'), [
          assetOptionOf(plain),
          assetOptionOf(marked),
        ]);
      });

      test('a name after "hâlâ" (still) is found', () async {
        await seed('Clio', 'vehicle');
        final hala = await seed('Hala', 'vehicle');
        const t = "hâlâ Hala'nın yağ değişimi 15.01.2027";
        final p = await ready(t);
        expect(p.thingId, hala);
        expect(p.field('thing')!.span!.of(t), 'Hala');
      });
    });

    test('two things of the class: asked, then the chosen one', () async {
      await seed('Clio', 'vehicle');
      final corolla = await seed('Corolla', 'vehicle');
      final p = await ready("arabanın muayenesi 15 Ocak 2027'de");
      expect(p.thingId, isNull);
      expect((p.field('thing')!.spec as ChoiceSpec).options, hasLength(2));
      expect(problems(p), contains(const FieldProblem('thing', 'asked')));
      expect(
        await write(p),
        isA<KindWriteResult>().having(
          (r) => r.status,
          'status',
          StoryWriteStatus.rejected,
        ),
      );
      final chosen = p.withField('thing', assetOptionOf(corolla));
      expect(chosen.thingId, corolla);
      expect(problems(chosen), isEmpty);
      // A choice the person made stays when the words are read again.
      final again = await kind.prepare(chosen, ownerA) as AssetProposal;
      expect(again.thingId, corolla);
      final r = await write(chosen);
      expect(r.status, StoryWriteStatus.applied);
      final rem = await db.select(db.assetReminders).getSingle();
      expect(rem.assetId, corolla);
      expect(rem.kind, 'inspection');
      expect(rem.dueDate, '2027-01-15');
    });

    test('an oil change names the one vehicle by itself', () async {
      await seed('Buzdolabı', 'appliance');
      final car = await seed('Corolla', 'vehicle');
      const t = "yağ değişimi 15.000 km'de";
      final p = await ready(t);
      expect(p.thingId, car);
      expect(p.dueKm, 15000);
      expect(p.dueDay, isNull);
      expect(p.field('km')!.span!.of(t), '15.000');
      expect(problems(p), isEmpty);
    });

    test('no thing of the owner: no choice, never another owner\'s', () async {
      scope = 'b';
      await seed('Corolla', 'vehicle');
      scope = 'a';
      final p = await ready('arabanın bakımı 2027-02-01');
      expect(p.thingId, isNull);
      expect(problems(p), contains(const FieldProblem('thing', 'none')));
    });

    test('a car battery is not a phone battery', () {
      expect(all('telefonun bataryası 2027-02-01'), isEmpty);
      expect(one('arabanın aküsü 2027-02-01').reminderKind, 'battery_12v');
    });

    test('an oil change of an appliance: nothing', () {
      expect(all('buzdolabının yağ değişimi 2027-02-01'), isEmpty);
    });
  });

  group('reminder words and days', () {
    test('a day and month without a year is the next one', () {
      final p = one("arabanın bakımı 15 Ocak'ta");
      expect(p.dueDay, '2027-01-15');
      expect(p.reminderKind, 'service');
    });

    test('day words after today', () {
      const t = 'remind me the car service tomorrow';
      final p = one(t);
      expect(p.dueDay, '2026-12-24');
      expect(p.field('due')!.span!.of(t), 'tomorrow');
      // Another day word is asked, never guessed; a greeting is no day.
      final friday = one('arabanın bakımı cuma');
      expect(friday.dueDay, isNull);
      expect(problems(friday), contains(const FieldProblem('due', 'asked')));
      final greeting = one('Guten Morgen, Erinnerung: Auto Wartung');
      expect(greeting.dueDay, isNull);
    });

    test('a day already past is a problem, never saved', () {
      final p = one('arabanın bakımı 2026-12-01');
      expect(problems(p), contains(const FieldProblem('due', 'past')));
    });

    test('done work is the expense\'s cost, not a reminder', () {
      for (final t in [
        'arabanın bakımını yaptırdım 3000 TL',
        'yağ değişimi yaptırdım',
        'I had the car serviced',
        'buzdolabını garantiye gönderdim',
      ]) {
        expect(all(t), isEmpty, reason: t);
      }
      expect(
        proposeAll(
          ExpenseKind(),
          inputOf('arabanın bakımını yaptırdım 3000 TL'),
        ),
        hasLength(1),
      );
    });

    test('no day, no distance, no reminding word: nothing', () {
      expect(all('arabanın bakımı'), isEmpty);
      expect(all('cilt bakımı yarın'), isEmpty);
    });

    test('a reminding word without a day: the day is asked', () {
      final p = one('arabanın bakımını hatırlat');
      expect(p.dueDay, isNull);
      expect(problems(p), contains(const FieldProblem('due', 'asked')));
    });

    test('a warranty without its year is asked', () {
      final p = one("buzdolabının garantisi 1 Mart'a kadar");
      expect(p.warrantyUntil, isNull);
      expect(problems(p), contains(const FieldProblem('warranty', 'asked')));
    });

    test('a numeric date read two ways is asked when the order is unknown', () {
      final ctx = contextOf(
        StoryInput(
          inputId: 'in1',
          text: 'buzdolabının garantisi 03/04/2028 kadar',
          ownerRef: ownerA,
          writtenAt: writtenAt,
          dayFirst: null,
        ),
      );
      final ps = [
        for (final part in ctx.parts) ...kind.propose(part, ctx),
      ].cast<AssetProposal>();
      expect(ps.single.warrantyUntil, isNull);
    });
  });

  group('one reminder per thing and kind, one thing per name', () {
    test('a second open reminder of the kind is the same one', () async {
      await seed('Corolla', 'vehicle');
      final p = await ready('yağ değişimi 2027-01-15');
      expect((await write(p)).status, StoryWriteStatus.applied);
      final p2 = await ready('yağ değişimi 2027-03-01');
      final r2 = await write(p2, key: 'story:in2:i1:0');
      expect(r2.status, StoryWriteStatus.rejected);
      expect(r2.error, 'exists');

      final saved = await kind.existingOn(ownerA, '2026-12-23');
      final rem = saved.firstWhere((e) => e.summary.contains('oil_change'));
      expect(kind.same(p2, rem), isTrue);
      expect(kind.sameProposal(p, p2), isTrue);

      final r3 = await write(
        p2,
        key: 'story:in2:i1:1',
        op: WriteOp.update,
        replaces: rem.recordId,
      );
      expect(r3.status, StoryWriteStatus.applied);
      final rows = await db.select(db.assetReminders).get();
      expect(rows, hasLength(1));
      expect(rows.single.dueDate, '2027-03-01');
      expect(
        (await gate.undo(r3.journalId!, ownerRef: ownerA)).status,
        UndoStatus.undone,
      );
      expect(
        (await db.select(db.assetReminders).getSingle()).dueDate,
        '2027-01-15',
      );
    });

    test('a thing of the same name is refused, its undo removes it', () async {
      final p = one('yeni araba aldım');
      final r = await write(p);
      expect(r.status, StoryWriteStatus.applied);
      final row = await db.select(db.physicalAssets).getSingle();
      expect(row.name, 'araba');
      expect(row.kind, 'vehicle');
      expect(row.purchaseCost, isNull);
      expect(row.ownerRef, ownerA);
      expect(
        (await write(one('bugün araba aldım'), key: 'story:in2:i1:0')).error,
        'exists',
      );
      final saved = await kind.existingOn(ownerA, '2026-12-23');
      expect(kind.same(one('bugün araba aldım'), saved.single), isTrue);
      // The same key again: the same write, no second row.
      expect((await write(p)).status, StoryWriteStatus.duplicate);
      expect(
        (await gate.undo(r.journalId!, ownerRef: ownerA)).status,
        UndoStatus.undone,
      );
      expect(await db.select(db.physicalAssets).get(), isEmpty);
    });

    test('replace of a thing sets only its warranty date', () async {
      final id = await seed('buzdolabı', 'appliance');
      final p = one('buzdolabı aldım, garantisi 2029-05-01 kadar');
      final r = await write(p, op: WriteOp.update, replaces: id);
      expect(r.error, isNull);
      expect(r.status, StoryWriteStatus.applied);
      expect(r.recordId, id);
      final rows = await db.select(db.physicalAssets).get();
      expect(rows.single.warrantyUntil, '2029-05-01');
      final noDate = one('buzdolabı aldım');
      expect(
        (await write(
          noDate,
          key: 'k2',
          op: WriteOp.update,
          replaces: id,
        )).error,
        'replaces',
      );
    });

    test('a reminder that was undone leaves nothing', () async {
      await seed('Corolla', 'vehicle');
      final r = await write(await ready('yağ değişimi 2027-01-15'));
      await gate.undo(r.journalId!, ownerRef: ownerA);
      expect(await db.select(db.assetReminders).get(), isEmpty);
    });
  });

  group('review round 1', () {
    test('a purchase date before the warranty word is no warranty date', () {
      final a = all("15.12.2026'da buzdolabı aldım, 2 yıl garantili");
      expect(a.single.warrantyUntil, isNot('2026-12-15'));
      final b = one(
        'I bought a laptop on March 3, 2026 with a two-year warranty',
      );
      expect(b.warrantyUntil, isNot('2026-03-03'));
      // A time ago is no warranty and no purchase today.
      final c = one('2 yıl önce buzdolabı aldım, 3 yıl garantili');
      expect(c.purchaseDay, isNot('2026-12-23'));
      expect(c.warrantyUntil, isNot('2028-12-23'));
    });

    test("someone else's thing, also with an ending", () {
      for (final t in [
        "Babamın arabasının muayenesi 15 Ocak'ta",
        'Eşime yeni telefon aldım',
        'annemin buzdolabının garantisi 2028-01-01 kadar',
        'I bought a phone for my mom',
        'die Garantie vom Auto meiner Frau läuft bis 2028-01-01',
      ]) {
        expect(all(t), isEmpty, reason: t);
      }
    });

    test('more forms of done work', () {
      for (final t in [
        "Yağ değişimini 45.000 km'de yaptırttım",
        'Bugün arabanın bakımını yaptırdık',
        'arabanın muayenesi geçti 2027-01-01',
        'Auto Wartung erledigt 2027-01-01',
      ]) {
        expect(all(t), isEmpty, reason: t);
      }
    });

    test('a distance from now is no odometer reading', () {
      for (final t in [
        'Yağ değişimi 10.000 km sonra',
        'oil change in 5,000 km',
        'her 10.000 km de yağ değişimi',
      ]) {
        final p = one(t);
        expect(p.dueKm, isNull, reason: t);
        expect(problems(p), contains(const FieldProblem('due', 'asked')));
      }
    });

    test('bought FOR a thing, taken back, or not bought: no new thing', () {
      for (final t in [
        'arabamı servisten aldım',
        'I bought new tyres for my car',
        'Buzdolabım için ek garanti aldım',
        "I haven't bought a phone",
        'no compré un coche',
      ]) {
        expect(
          all(t).where((p) => p.act == AssetAct.thing),
          isEmpty,
          reason: t,
        );
      }
    });

    test('Turkish months with the dotless i', () {
      expect(one('Arabanın muayenesi 15 Aralık 2027').dueDay, '2027-12-15');
      expect(
        one("buzdolabının garantisi 10 Mayıs 2028'e kadar").warrantyUntil,
        '2028-05-10',
      );
      expect(one('arabanın bakımı 3 Kasım 2027').dueDay, '2027-11-03');
    });

    test('a warranty date is journaled as a change of the thing', () async {
      final fridge = await seed('Buzdolabı', 'appliance');
      final r = await write(
        await ready('buzdolabının garantisi 2028-03-01 kadar'),
      );
      expect(r.recordId, fridge);
      final j = await journalOf(db);
      expect(j.last['op'], WriteOp.update.name);
    });

    test('"am Morgen" is no tomorrow', () {
      final p = one('Erinnerung: Auto Wartung am Morgen');
      expect(p.dueDay, isNull);
    });
  });

  group('review round 2', () {
    test('only an end date is a warranty date', () {
      final bought = one("15.12.2026'da buzdolabı aldım, 2 yıl garantili");
      expect(bought.purchaseDay, '2026-12-15');
      expect(bought.warrantyUntil, '2028-12-15');
      for (final t in [
        'I bought a fridge with 2 year warranty on December 15, 2026',
        "2 yıl garantili buzdolabı aldım 15.12.2026'da",
        "buzdolabının garantisi 2026-01-01'de başladı",
        'the fridge warranty from 2026-01-01 for 2 years',
      ]) {
        final w = all(t).map((p) => p.warrantyUntil).toList();
        expect(w.every((x) => x == null), isTrue, reason: '$t: $w');
      }
      expect(
        one('fridge warranty until 2028-01-01').warrantyUntil,
        '2028-01-01',
      );
    });

    test('a distance not told as the point it is due at is asked', () {
      for (final t in [
        "10.000 km'de bir yağ değişimi",
        'yağ değişimine 5.000 km kaldı',
        'oil change after 5,000 km',
        'noch 5.000 km bis zum Ölwechsel',
        'My car is at 80,000 km, remind me the oil change',
      ]) {
        expect(all(t).single.dueKm, isNull, reason: t);
      }
      expect(one('oil change at 60,000 km').dueKm, 60000);
      expect(one("yağ değişimi 60.000 km'de").dueKm, 60000);
    });

    test('done before is no reminder', () {
      for (final t in [
        "Arabanın son muayenesi 15 Aralık'taydı",
        "car's last service: March 3, remind me",
        'I got my new phone screen fixed',
      ]) {
        expect(all(t), isEmpty, reason: t);
      }
    });

    test('an accessory, a rental, a bank: no thing, no warranty', () {
      for (final t in [
        'I bought a phone case',
        'laptop çantası aldım',
        'telefon kılıfı aldım',
        'araba lastiği aldım',
        'Havalimanından kiralık araba aldım',
        'Arabanın servis randevusunu aldım',
      ]) {
        expect(
          all(t).where((p) => p.act == AssetAct.thing),
          isEmpty,
          reason: t,
        );
      }
      final bank = one(
        'Garanti kartıyla buzdolabı aldım, ilk taksit 15.01.2027',
      );
      expect(bank.field('warranty'), isNull);
      final rem = one('Arabanın muayenesi 15 Ocak 2027, Garanti kartından öde');
      expect(rem.act, AssetAct.reminder);
    });

    test('a saved name of another class is not the thing', () async {
      await seed('Samsung', 'electronics');
      final fridge = await seed('Beko', 'appliance');
      final p = await ready(
        "Samsung buzdolabının garantisi 2029-01-01'e kadar",
      );
      expect(p.thingId, fridge);
    });

    test("today's day and month is asked, not next year", () {
      expect(one('arabanın muayenesi 23 Aralık').dueDay, isNull);
    });
  });

  group('owners and the gate', () {
    test('another active owner writes nothing', () async {
      final p = one('yeni araba aldım');
      scope = 'b';
      final r = await write(p);
      expect(r.status, StoryWriteStatus.foreignOwner);
      expect(await db.select(db.physicalAssets).get(), isEmpty);
    });

    test('the port refuses another owner', () async {
      expect(() => port.things(ownerB), throwsA(isA<AssetForeignOwner>()));
    });

    test('no port bound: noGate', () async {
      final k = AssetKind(activeOwner: active);
      expect(
        (await k.writer.write(
          one('yeni araba aldım'),
          writeContext(gate, 'a'),
        )).status,
        StoryWriteStatus.noGate,
      );
    });

    test('a thing deleted between check and write: nothing written', () async {
      final car = await seed('Corolla', 'vehicle');
      final p = await ready('yağ değişimi 2027-01-15');
      await (db.update(db.physicalAssets)..where((x) => x.id.equals(car)))
          .write(PhysicalAssetsCompanion(deletedAt: Value(DateTime.utc(2026))));
      final r = await write(p);
      expect(r.status, StoryWriteStatus.rejected);
      expect(await db.select(db.assetReminders).get(), isEmpty);
    });

    test('totals count things and open reminders', () async {
      await seed('Corolla', 'vehicle');
      await write(await ready('yağ değişimi 2027-01-15'));
      final t = await kind.totals.single.read(
        const TotalQuery(ownerRef: ownerA, day: '2026-12-23'),
      );
      expect(t, {'things': 1, 'reminders': 1});
    });
  });

  group('the cost carries the thing (entity link of L2-063)', () {
    test('the directory offers the things as entities of kind thing', () async {
      final car = await seed('Corolla', 'vehicle');
      final d = AssetEntityDirectory(_People(), port: port);
      final all = await d.entitiesOf(ownerA);
      expect(all.map((e) => e.id), ['p1', car]);
      expect(all.last.kind, EntityKind.thing);
    });

    test('with a thing kind the expense links the right thing', () async {
      final car = await seed('Corolla', 'vehicle');
      final d = AssetEntityDirectory(
        _People(),
        port: port,
        kind: EntityKind.place,
      );
      final ex = ExpenseKind(entities: d);
      final p = proposeAll(
        ex,
        inputOf("Corolla'nın bakımına 3000 TL ödedim"),
      ).single;
      final linked = await ex.prepare(p, ownerA) as ExpenseProposal;
      expect(linked.entityRef?.id, car);
    });
  });
}
