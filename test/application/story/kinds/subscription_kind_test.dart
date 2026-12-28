// L2-073: a subscription and its due date from chat. An expected renewal is
// not a payment; one subscription per name; money and days never guessed
// (requests/L2-062.md section 6). Synthetic values only.
import 'package:drift/drift.dart' show Value;
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/application/story/kinds/expense_kind.dart';
import 'package:lifeos/application/story/kinds/finance_story_words.dart';
import 'package:lifeos/application/story/kinds/kinds_073.dart';
import 'package:lifeos/application/story/kinds/subscription_kind.dart';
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

/// The subscriptions table of the finance family, read the way the
/// subscriptions screen reads it (owner, not deleted).
class _Port implements FinanceSubscriptionPort {
  _Port(this.db);
  final AppDatabase db;

  @override
  Future<List<SubscriptionRecord>> subscriptions(String ownerRef) async => [
    for (final r
        in await (db.select(db.subscriptions)
              ..where((t) => t.ownerRef.equals(ownerRef))
              ..where((t) => t.deletedAt.isNull()))
            .get())
      SubscriptionRecord(
        id: r.id,
        name: r.title,
        amount: Money((r.amount * _scale(r.currency)).round(), r.currency),
        period: r.period,
        nextDate: r.nextChargeDate,
      ),
  ];

  @override
  Future<void> put(
    String ownerRef,
    String recordId,
    SubscriptionRecord row, {
    required bool create,
  }) async {
    final scale = _scale(row.amount.currency);
    final now = DateTime.utc(2026, 12, 24);
    if (create) {
      await db
          .into(db.subscriptions)
          .insert(
            SubscriptionsCompanion.insert(
              id: recordId,
              ownerRef: Value(ownerRef),
              title: row.name,
              amount: row.amount.minor / scale,
              period: Value(row.period),
              nextChargeDate: Value(row.nextDate),
              currency: Value(row.amount.currency),
              createdAt: now,
              updatedAt: now,
            ),
          );
    } else {
      await (db.update(db.subscriptions)
            ..where((t) => t.id.equals(recordId))
            ..where((t) => t.ownerRef.equals(ownerRef)))
          .write(
            SubscriptionsCompanion(
              amount: Value(row.amount.minor / scale),
              period: Value(row.period),
              nextChargeDate: row.nextDate == null
                  ? const Value.absent()
                  : Value(row.nextDate),
              updatedAt: Value(now),
            ),
          );
    }
  }
}

/// (sentence, name words, amount words, minor, currency, period).
const _worded = [
  (
    'Netflix aboneliğim aylık 229 TL',
    'Netflix',
    '229 TL',
    22900,
    'TRY',
    'monthly',
  ),
  (
    "Spotify'a abone oldum aylık 60 TL",
    'Spotify',
    '60 TL',
    6000,
    'TRY',
    'monthly',
  ),
  (
    'YouTube Premium üyeliğim ayda 80 TL',
    'YouTube Premium',
    '80 TL',
    8000,
    'TRY',
    'monthly',
  ),
  (
    'spor salonu üyeliği aylık 1500 TL',
    'spor salonu',
    '1500 TL',
    150000,
    'TRY',
    'monthly',
  ),
  (
    'iCloud aboneliğim yıllık 400 TL',
    'iCloud',
    '400 TL',
    40000,
    'TRY',
    'yearly',
  ),
  (
    'Amazon Prime üyeliğim yıllık 470 TL',
    'Amazon Prime',
    '470 TL',
    47000,
    'TRY',
    'yearly',
  ),
  ('Exxen aboneliği haftalık 50 TL', 'Exxen', '50 TL', 5000, 'TRY', 'weekly'),
  (
    "Blutv'ye abone oldum aylık 100 TL",
    'Blutv',
    '100 TL',
    10000,
    'TRY',
    'monthly',
  ),
  (
    'Disney+ aboneliği aylık 135 TL',
    'Disney+',
    '135 TL',
    13500,
    'TRY',
    'monthly',
  ),
  (
    'gazete aboneliğim 3 ayda bir 300 TL',
    'gazete',
    '300 TL',
    30000,
    'TRY',
    'quarterly',
  ),
  (
    'my Spotify subscription is \$10.99 a month',
    'Spotify',
    '\$10.99',
    1099,
    'USD',
    'monthly',
  ),
  (
    'I subscribed to Netflix for \$15.49 a month',
    'Netflix',
    '\$15.49',
    1549,
    'USD',
    'monthly',
  ),
  ('gym membership \$40 monthly', 'gym', '\$40', 4000, 'USD', 'monthly'),
  (
    'Disney Plus subscription \$8 per month',
    'Disney Plus',
    '\$8',
    800,
    'USD',
    'monthly',
  ),
  (
    'Hulu subscription costs \$18 a month',
    'Hulu',
    '\$18',
    1800,
    'USD',
    'monthly',
  ),
  ('Adobe subscription \$600 a year', 'Adobe', '\$600', 60000, 'USD', 'yearly'),
  (
    'my Xbox Game Pass subscription is \$17 a month',
    'Xbox Game Pass',
    '\$17',
    1700,
    'USD',
    'monthly',
  ),
  (
    'subscription to Audible \$15 a month',
    'Audible',
    '\$15',
    1500,
    'USD',
    'monthly',
  ),
  (
    'Duolingo subscription \$84 per year',
    'Duolingo',
    '\$84',
    8400,
    'USD',
    'yearly',
  ),
  (
    'a cleaning subscription of \$30 every week',
    'cleaning',
    '\$30',
    3000,
    'USD',
    'weekly',
  ),
  (
    'mi suscripción de Netflix cuesta 13 euros al mes',
    'Netflix',
    '13 euros',
    1300,
    'EUR',
    'monthly',
  ),
  (
    'mein Netflix-Abo kostet 13 Euro im Monat',
    'Netflix',
    '13 Euro',
    1300,
    'EUR',
    'monthly',
  ),
];

void main() {
  late AppDatabase db;
  late _Port port;
  late SubscriptionKind kind;
  var active = ownerA;

  setUp(() {
    db = memoryDb();
    port = _Port(db);
    active = ownerA;
    kind = SubscriptionKind(port: port, activeOwner: () => active);
  });
  tearDown(() => db.close());

  List<Proposal> all(String text, {String? profile = 'TRY'}) =>
      proposeAll(kind, inputOf(text, profileCurrency: profile));

  SubscriptionProposal one(String text, {String? profile = 'TRY'}) {
    final ps = all(text, profile: profile);
    expect(ps, hasLength(1), reason: text);
    return ps.single as SubscriptionProposal;
  }

  Future<List<Map<String, Object?>>> movements() async => [
    for (final r in await db.select(db.financeTransactions).get()) r.toJson(),
  ];

  group('every value has its exact words', () {
    for (final (t, name, amount, minor, cur, period) in _worded) {
      test(t, () {
        final input = inputOf(t, profileCurrency: cur);
        final p = one(t, profile: cur);
        expectSourced(p, t, {'name': name, 'amount': amount});
        expect(p.amount, Money(minor, cur));
        expect(p.period, period);
        expect(p.field('period')!.span, isNotNull);
        expect(p.nextDate, isNull, reason: 'no day told, none guessed');
        expect(p.renewal, isFalse);
        expect(kind.validate(p, contextOf(input)), isEmpty);
        expect(checkOf(kind, p, input).canSave(0), isTrue);
      });
    }
  });

  group('the next charge day only from day words', () {
    // Written on 2026-12-23.
    for (final (t, words, day, cur) in [
      (
        'Netflix aboneliğim her ayın 5\'inde yenileniyor aylık 229 TL',
        "ayın 5'inde",
        '2027-01-05',
        'TRY',
      ),
      (
        'Disney+ aboneliği aylık 135 TL yarın yenilenecek',
        'yarın',
        '2026-12-24',
        'TRY',
      ),
      (
        'Netflix subscription \$15.49 a month renews on the 28th',
        'on the 28th',
        '2026-12-28',
        'USD',
      ),
      (
        'Spotify subscription \$10.99 a month due today',
        'today',
        '2026-12-23',
        'USD',
      ),
      (
        'Netflix subscription \$15.49 renews the 23rd of every month',
        'the 23rd of',
        '2026-12-23',
        'USD',
      ),
      (
        'mi suscripción de Spotify cuesta 11 euros al mes y vence el día 2',
        'el día 2',
        '2027-01-02',
        'EUR',
      ),
      (
        'mein Spotify-Abo kostet 11 Euro im Monat und ist am 30. fällig',
        'am 30.',
        '2026-12-30',
        'EUR',
      ),
    ]) {
      test(t, () {
        final p = one(t, profile: cur);
        expectSourced(p, t, {'next': words});
        expect(p.nextDate, day);
        expect(p.field('next')!.conversion, SourceConversion.dayWords);
        expect(
          kind.validate(p, contextOf(inputOf(t, profileCurrency: cur))),
          isEmpty,
        );
      });
    }

    for (final t in [
      'Netflix aboneliğim aylık 229 TL yarın ya da ayın 5\'inde yenilenir',
      'Netflix subscription \$15 a month renews on the 32nd',
      'Netflix aboneliğim aylık 229 TL',
    ]) {
      test('left empty: $t', () {
        final p = one(t, profile: t.contains(r'$') ? 'USD' : 'TRY');
        expect(p.nextDate, isNull);
        expect(p.field('next')!.span, isNull);
      });
    }

    // A whole date, or the next charge named as such, also behind the comma.
    for (final (t, words, day, cur) in [
      (
        'my Netflix subscription is 10 USD a month from December 26 2026',
        'December 26 2026',
        '2026-12-26',
        'USD',
      ),
      (
        'my Netflix subscription is 10 USD a month, next payment today',
        'today',
        '2026-12-23',
        'USD',
      ),
      (
        'my Netflix subscription is 10 USD a month. Next payment tomorrow',
        'tomorrow',
        '2026-12-24',
        'USD',
      ),
      (
        'my Netflix subscription is 10 USD a month, starting January 5, 2027',
        'January 5, 2027',
        '2027-01-05',
        'USD',
      ),
      (
        'my Netflix subscription is 10 USD a month, next payment on the 5th',
        'on the 5th',
        '2027-01-05',
        'USD',
      ),
      (
        "Netflix aboneliğim 26 Aralık 2026'dan itibaren aylık 229 TL",
        '26 Aralık 2026',
        '2026-12-26',
        'TRY',
      ),
      (
        'Netflix aboneliğim aylık 229 TL, sonraki ödeme bugün',
        'bugün',
        '2026-12-23',
        'TRY',
      ),
      (
        'mi suscripción de Netflix cuesta 13 euros al mes desde el 26 de diciembre de 2026',
        '26 de diciembre de 2026',
        '2026-12-26',
        'EUR',
      ),
      (
        'mein Netflix-Abo kostet 13 Euro im Monat ab dem 26. Dezember 2026',
        '26. Dezember 2026',
        '2026-12-26',
        'EUR',
      ),
    ]) {
      test('told beside the subscription: $t', () {
        final p = one(t, profile: cur);
        expectSourced(p, t, {'next': words});
        expect(p.nextDate, day);
        expect(p.period, 'monthly');
      });
    }

    for (final t in [
      'my Netflix subscription is 10 USD a month from December 26',
      'my Netflix subscription is 10 USD a month from December 1 2020',
      'my Netflix subscription is 10 USD a month and my course starts '
          'January 5 2027',
      'my Netflix subscription is 10 USD a month, my course starts '
          'January 5 2027',
      'my Netflix subscription is 10 USD a month, today I went for a run',
      'my Netflix subscription is 10 USD a month from December 26 2026 to '
          'March 1 2027',
      'my Netflix subscription is 10 USD a month from December 32 2026',
      'my Netflix subscription is 10 USD a month, next payment for my car '
          'loan today',
      'my Netflix subscription is 10 USD a month, next payment 5 USD today',
      'my Netflix subscription is 10 USD a month, starting my course on the '
          '5th',
      'my Netflix subscription is 10 USD a month and from January 5 2027 I '
          'work in Berlin',
      'my Netflix subscription is 10 USD a month from January 5 2027 I work '
          'in Berlin',
      "Netflix aboneliğim aylık 229 TL ve 5 Ocak 2027'den itibaren izindeyim",
      'my Netflix subscription renews monthly for 10 USD until March 1 2027',
      'my Netflix subscription is 10 USD a month on the 5th from January 10 '
          '2027',
      'my Netflix subscription is 10 USD a month, first payment made today',
      'Netflix aboneliğim aylık 229 TL, ilk ödeme bugün yapıldı',
      // The person made the payment: the verb stands before the charge.
      'my Netflix subscription is 10 USD a month, I made the first payment '
          'today',
      "my Netflix subscription is 10 USD a month, I've already made my first "
          'payment today',
      'my Netflix subscription is 10 USD a month and we made the first '
          'payment today',
      'Netflix aboneliğim aylık 229 TL, ilk ödemeyi bugün yaptım',
      'Netflix aboneliğim aylık 229 TL, ilk ödemeyi bugün yaptık',
      'Netflix aboneliğim aylık 229 TL, ilk ödeme bugün gerçekleşti',
      'mi suscripción de Netflix cuesta 13 euros al mes, hice el primer pago '
          'hoy',
      'mi suscripción de Netflix cuesta 13 euros al mes, he hecho el primer '
          'pago hoy',
      'mi suscripción de Netflix cuesta 13 euros al mes, realicé el primer '
          'pago hoy',
      'mein Netflix-Abo kostet 13 Euro im Monat, ich habe die erste Zahlung '
          'heute gemacht',
      'mein Netflix-Abo kostet 13 Euro im Monat, die erste Zahlung heute '
          'geleistet',
      'mein Netflix-Abo kostet 13 Euro im Monat, ich habe heute die erste '
          'Zahlung getätigt',
      // The same without a comma: one clause with the subscription.
      'Netflix aboneliğim aylık 229 TL ve ilk ödemeyi bugün yaptık',
      'Netflix aboneliğim aylık 229 TL ve ilk ödeme bugün gerçekleşti',
      'mi suscripción de Netflix cuesta 13 euros al mes y hice el primer '
          'pago hoy',
      'mi suscripción de Netflix cuesta 13 euros al mes y he hecho el primer '
          'pago hoy',
      'mi suscripción de Netflix cuesta 13 euros al mes y realicé el primer '
          'pago hoy',
      'mein Netflix-Abo kostet 13 Euro im Monat und die erste Zahlung heute '
          'geleistet',
      'mein Netflix-Abo kostet 13 Euro im Monat und ich habe die erste '
          'Zahlung heute getätigt',
      'my Netflix subscription is 10 USD a month and I did the first payment '
          'today',
      "Netflix aboneliğim aylık 229 TL, ayın 5'inden itibaren izindeyim",
      'my Netflix subscription is 10 USD a month, starting on the 5th I work '
          'in Berlin',
      'mi suscripción de Netflix cuesta 10 euros al mes, desde el 5 trabajo '
          'en Berlín',
      'my Netflix subscription is 10 USD a month, next payment today for my '
          'car loan',
      'my Netflix subscription renews monthly for 10 USD, from tomorrow I am '
          'on a diet',
      'my Netflix subscription renews monthly and I start my course on '
          'January 5 2027',
      'my Netflix subscription renews monthly for 10 USD because I start my '
          'job on January 5 2027',
      'my Netflix subscription is 10 USD a month because I work in Berlin '
          'from January 5 2027',
      'mi suscripción de Netflix cuesta 10 euros al mes y trabajo en Berlín '
          'desde el 5 de enero de 2027',
      'el alquiler vence el 5 de enero de 2027 y mi suscripción de Netflix '
          'cuesta 10 euros al mes',
      'mi suscripción de Netflix cuesta 10 euros al mes y el alquiler vence '
          'el 5 de enero de 2027',
      "Netflix aboneliğim aylık 229 TL ve kiram 5 Ocak 2027'de yenilenecek",
      'my Netflix subscription is 10 USD a month and my next payment today is '
          'for the car loan',
      'my Netflix subscription is monthly, from January 5 2027 I work 3 days '
          'a week',
      'desde el 5 de enero de 2027 trabajo en Berlín y mi suscripción de '
          'Netflix cuesta 10 euros al mes',
      'mein Netflix-Abo kostet 10 Euro im Monat und verlängert sich am 5. '
          'März',
    ]) {
      test('not the day of its charge, or not sure: $t', () {
        final p = one(t, profile: 'USD');
        expect(p.nextDate, isNull);
        expect(p.moreParts, isEmpty, reason: 'the words are not lost');
      });
    }

    for (final (t, day) in [
      ('my Netflix subscription renews on December 26 2026', '2026-12-26'),
      (
        'my Netflix subscription renews for 10 USD a month on January 5 2027',
        '2027-01-05',
      ),
      ("Netflix aboneliğim 26 Aralık 2026'da yenilenecek", '2026-12-26'),
      (
        'my subscription to Netflix is 10 USD a month from January 5 2027',
        '2027-01-05',
      ),
      (
        'my Netflix subscription is monthly and renews on January 5 2027',
        '2027-01-05',
      ),
      (
        r'my Netflix subscription renews tomorrow for $15. March is a busy '
            'month',
        '2026-12-24',
      ),
      (
        r'my Netflix subscription renews for $10.99 a month on January 5 2027',
        '2027-01-05',
      ),
      (
        'mein Netflix-Abo kostet 10 Euro im Monat und verlängert sich am 5. '
            'März 2027',
        '2027-03-05',
      ),
      (
        'the Netflix subscription I made last month renews tomorrow for 15 '
            'USD a month',
        '2026-12-24',
      ),
      (
        'my Netflix subscription from 2024-03-05 renews tomorrow for 10 USD a '
            'month',
        '2026-12-24',
      ),
      (
        'from January 5 2027 my Netflix subscription is 10 USD a month',
        '2027-01-05',
      ),
      (
        'my Netflix subscription is 10 USD from January 5 2027 every month',
        '2027-01-05',
      ),
    ]) {
      test('the renewal or the start itself: $t', () {
        expect(one(t, profile: 'USD').nextDate, day);
      });
    }

    test('the clause of the charge day is answered with it, words after the '
        'day are not', () {
      const told = 'my Netflix subscription is 10 USD a month, next payment ';
      final whole = one('${told}today', profile: 'USD');
      expect(whole.moreParts, {1});
      expect(whole.withField('name', 'N').moreParts, {1});
      final more = one('${told}today call Ayla', profile: 'USD');
      expect(more.nextDate, isNull, reason: 'not surely the charge');
      expect(more.moreParts, isEmpty);
    });

    test('a day of the month is no amount', () {
      final p = one('Netflix aboneliğim ayın 5\'inde aylık 229 TL');
      expect(p.amount, const Money(22900, 'TRY'));
    });
  });

  group('an expected renewal is not a payment', () {
    for (final (t, name, cur) in [
      ('Netflix yarın yenilenecek 229 TL', 'Netflix', 'TRY'),
      ('Spotify renews tomorrow for \$10.99', 'Spotify', 'USD'),
      ('Netflix se renueva mañana por 13 euros', 'Netflix', 'EUR'),
      ('Netflix verlängert sich morgen für 13 Euro', 'Netflix', 'EUR'),
    ]) {
      test(t, () {
        final input = inputOf(t, profileCurrency: cur);
        final p = one(t, profile: cur);
        expect(p.renewal, isTrue);
        expect(p.name, name);
        expect(p.nextDate, isNotNull);
        // The period is not told: asked, never taken as monthly.
        expect(p.period, isNull);
        expect(
          kind.validate(p, contextOf(input)),
          contains(const FieldProblem('period', 'asked')),
        );
        // Beside the expense kind, only the subscription stays.
        final items = proposeStory(input, [
          ExpenseKind(),
          kind,
        ], now: writtenAt);
        final kinds = [
          for (final i in items)
            for (final a in i.alternatives) a.proposal.kindId,
        ];
        expect(kinds, [subscriptionKind], reason: t);
      });
    }

    test(
      'chosen, it writes a subscription with its day and no movement',
      () async {
        const t = 'Netflix yarın yenilenecek aylık 229 TL';
        final r = await kind.writer.write(
          one(t),
          writeContext(gateOf(db), subscriptionKind),
        );
        expect(r.status, StoryWriteStatus.applied);
        final saved = (await port.subscriptions(ownerA)).single;
        expect(saved.nextDate, '2026-12-24');
        expect(saved.amount, const Money(22900, 'TRY'));
        expect(await movements(), isEmpty);
        expect(await kind.totals.single.read(_q(ownerA)), {
          'subscriptions': 1,
          'TRY/monthly': 22900,
        });
      },
    );

    for (final t in [
      'Netflix aboneliğim için 229 TL ödendi',
      'Spotify charged me \$10.99 for the subscription',
      'pagué 13 euros de la suscripción de Netflix',
      'Netflix-Abo 13 Euro bezahlt',
    ]) {
      test('a charge already made is a payment, no subscription: $t', () {
        expect(all(t, profile: 'TRY'), isEmpty);
      });
    }
  });

  group('a charge already made that comes back', () {
    // The words say that it repeats: the subscription is shown first, the one
    // payment stays one tap away, and no next charge day is made up.
    for (final (t, name, cur) in [
      ('my Netflix subscription renewed for \$15.49', 'Netflix', 'USD'),
      ('Netflix yenilendi 229 TL çekildi', 'Netflix', 'TRY'),
      (
        'Spotify subscription \$10.99 a month, charged my card today',
        'Spotify',
        'USD',
      ),
      ('Netflix aboneliğimi yeniledim aylık 229 TL', 'Netflix', 'TRY'),
      ('Spotify aboneliği aylık 60 TL, bugün karta yansıdı', 'Spotify', 'TRY'),
      ('Spotify subscription \$10.99 a month, billed today', 'Spotify', 'USD'),
      ('iCloud ayda 40 TL çekti', 'iCloud', 'TRY'),
    ]) {
      test(t, () {
        final p = one(t, profile: cur);
        expect(p.paid, isTrue);
        expect(p.name, name);
        expect(p.amount?.currency, cur);
        expect(p.nextDate, isNull);
        final item = proposeStory(
          StoryInput(
            inputId: 'i',
            text: t,
            ownerRef: 'guest',
            writtenAt: DateTime(2026, 12, 14, 12),
            appLanguage: cur == 'TRY' ? 'tr' : 'en',
            profileCurrency: cur,
          ),
          allListedKinds(),
          now: DateTime(2026, 12, 14, 12),
        ).firstWhere((i) => i.proposal.kindId == subscriptionKind);
        expect(
          item.alternatives.map((a) => a.proposal.kindId),
          contains('expense'),
        );
      });
    }

    for (final t in [
      'monthly rent paid \$1200',
      'weekly groceries paid \$90',
      'bus pass \$65 for the month, bought it today',
      'passport renewed for \$130',
      'salary came in, \$3000 a month',
    ]) {
      test('no subscription: $t', () {
        expect(all(t, profile: 'USD'), isEmpty);
      });
    }
  });

  group('not a subscription', () {
    for (final t in [
      'Netflix aboneliğimi iptal ettim',
      'I cancelled my Spotify subscription',
      'should I subscribe to Netflix for \$15 a month?',
      'Netflix aboneliği aylık kaç TL?',
      "I don't want a gym membership for \$40 a month",
      'pasaport yenilenecek',
      'ich habe mein Netflix-Abo gekündigt',
      'no quiero la suscripción de Netflix por 13 euros al mes',
      'Spotify aboneliği belki alırım aylık 60 TL',
      'markete 300 TL harcadım',
    ]) {
      test(t, () => expect(all(t), isEmpty));
    }
  });

  group('review round 1: no wrong value shown as sourced', () {
    for (final t in [
      'spor salonu üyeliğim 6 aylık 3000 TL',
      'Netflix aboneliği 2 ayda bir 400 TL',
      'Netflix aboneliği 12 aylık 2400 TL',
      'Exxen aboneliği 2 haftada bir 50 TL',
    ]) {
      test('a counted period is asked: $t', () {
        final p = one(t);
        expect(p.period, isNull);
        expect(p.amount, isNotNull);
      });
    }

    test('the amount before a period word is no count', () {
      expect(
        one('Netflix subscription \$15 a month', profile: 'USD').period,
        'monthly',
      );
      expect(one('Netflix aboneliğim 229 aylık').period, 'monthly');
    });

    for (final t in [
      'I spent \$15.49 on my Netflix subscription',
      'Netflix-Abo wurde verlängert, 13 Euro',
      'Netflix aboneliğine 229 TL harcadım',
      'gasté 13 euros en la suscripción de Netflix',
      'für das Netflix-Abo 13 Euro ausgegeben',
      'the Netflix subscription cost me \$15 this month',
      'Netflix hat 13 Euro für das Abo abgebucht',
    ]) {
      test('a charge already made is a payment: $t', () {
        expect(all(t, profile: 'TRY'), isEmpty);
      });
    }

    test('a future charge is still a renewal', () {
      expect(
        one(
          'Netflix will be charged tomorrow \$15.49 a month',
          profile: 'USD',
        ).renewal,
        isTrue,
      );
      expect(
        one(
          'Netflix-Abo wird abgebucht morgen 13 Euro im Monat',
          profile: 'EUR',
        ).renewal,
        isTrue,
      );
    });

    for (final (t, name, cur) in [
      ('Netflix subscription for the family \$20 a month', 'Netflix', 'USD'),
      ('Netflix-Abo für die Familie 18 Euro im Monat', 'Netflix', 'EUR'),
      ('I subscribed to Netflix for \$15.49 a month', 'Netflix', 'USD'),
      ('subscription to Audible \$15 a month', 'Audible', 'USD'),
    ]) {
      test('the name before the word wins: $t', () {
        expect(one(t, profile: cur).name, name);
      });
    }

    for (final t in [
      "Netflix'e bugün abone oldum aylık 229 TL",
      'I subscribed to Netflix today for \$15.49 a month',
      'Adobe yearly subscription \$120 renews on the 5th of March',
      'Netflix aboneliğim 5 Mart günü yenilenecek yıllık 999 TL',
      'la suscripción de Netflix se renueva por la mañana 13 euros al mes',
    ]) {
      test('no next day guessed: $t', () {
        final p = one(t, profile: t.contains(r'$') ? 'USD' : 'TRY');
        expect(p.nextDate, isNull);
      });
    }
  });

  group('review round 2: no wrong value shown as sourced', () {
    for (final t in [
      'I got a Hulu subscription a week ago for \$18',
      "I've had my Spotify subscription for a year, it's \$10.99",
      'a cleaning subscription of \$30 twice a month',
      'Netflix aboneliği ayda iki kez 100 TL',
    ]) {
      test('no period from a time or a count: $t', () {
        expect(
          one(t, profile: t.contains(r'$') ? 'USD' : 'TRY').period,
          isNull,
        );
      });
    }

    for (final t in [
      'renové mi suscripción de Netflix por 13 euros al año',
      'Ich habe mein Netflix-Abo für 13 Euro im Monat verlängert',
    ]) {
      test('a charge already made is a payment: $t', () {
        expect(all(t), isEmpty);
      });
    }

    for (final t in [
      'Adobe yearly subscription \$120 renews on the 5th',
      'I subscribed to Adobe on the 5th for \$600 a year',
    ]) {
      test('a day of the month is no next day of a yearly one: $t', () {
        expect(one(t, profile: 'USD').nextDate, isNull);
      });
    }
  });

  group('follow-ups S1 and S4: no next day from a morning or a past day', () {
    for (final (t, cur) in [
      (
        'Guten Morgen, mein Netflix-Abo verlängert sich, 13 Euro im Monat',
        'EUR',
      ),
      (
        'jeden Morgen denke ich daran: mein Netflix-Abo verlängert sich, 13 Euro im Monat',
        'EUR',
      ),
      (
        'esta mañana vi que mi suscripción de Netflix se renueva, 13 euros al mes',
        'EUR',
      ),
      ('my Netflix subscription renewal was today, \$15 a month', 'USD'),
      (
        'the renewal of my Spotify subscription was tomorrow, \$10 a month',
        'USD',
      ),
      (
        'la renovación de mi suscripción de Netflix fue hoy, 13 euros al mes',
        'EUR',
      ),
      (
        'die Verlängerung meines Netflix-Abos war heute, 13 Euro im Monat',
        'EUR',
      ),
    ]) {
      test(t, () => expect(one(t, profile: cur).nextDate, isNull));
    }

    for (final (t, cur) in [
      ('my Netflix subscription renewal happened today, \$15 a month', 'USD'),
      ('Netflix aboneliğimin yenileme günü bugün geçti, aylık 229 TL', 'TRY'),
    ]) {
      test('round 1 of L2-079: $t', () {
        expect(one(t, profile: cur).nextDate, isNull);
      });
    }

    for (final (t, cur) in [
      (
        'my Netflix subscription renews the day after tomorrow, \$15 a month',
        'USD',
      ),
      (
        'mi suscripción de Netflix se renueva pasado mañana, 13 euros al mes',
        'EUR',
      ),
    ]) {
      test('the day after tomorrow is no tomorrow: $t', () {
        expect(one(t, profile: cur).nextDate, isNot('2026-12-24'));
      });
    }

    test('tomorrow and today beside a renewal still give the day', () {
      expect(
        one(
          'mein Netflix-Abo verlängert sich morgen, 13 Euro im Monat',
          profile: 'EUR',
        ).nextDate,
        '2026-12-24',
      );
      expect(
        one(
          'my Netflix subscription renews today, \$15 a month',
          profile: 'USD',
        ).nextDate,
        '2026-12-23',
      );
    });
  });

  group('asked, never guessed', () {
    test('no period: asked', () {
      final p = one('Netflix aboneliğim 229 TL');
      expect(p.period, isNull);
      expect(p.amount, const Money(22900, 'TRY'));
    });
    test('no amount: asked', () {
      expect(one('Netflix aboneliği aylık').amount, isNull);
    });
    test('no currency and no profile currency: asked', () {
      expect(one('Netflix aboneliğim aylık 229', profile: null).amount, isNull);
    });
    test('the profile currency is named as such, never a silent mark', () {
      final p = one('Netflix aboneliğim aylık 229');
      expect(p.amount, const Money(22900, 'TRY'));
      expect(p.field('amount')!.conversion, SourceConversion.profileCurrency);
    });
    test('two amounts: asked', () {
      expect(
        one('Netflix subscription \$10 or \$15 a month', profile: 'USD').amount,
        isNull,
      );
    });
    test('two periods: asked', () {
      expect(
        one(
          'Netflix subscription \$15 a month or \$150 a year',
          profile: 'USD',
        ).period,
        isNull,
      );
    });
    for (final t in [
      'aylık 229 TL abonelik',
      'Netflix ve Spotify aboneliği aylık 300 TL',
      "Ali'nin Netflix aboneliği aylık 229 TL",
      'Netflix and Spotify subscription \$25 a month',
    ]) {
      test('name asked: $t', () {
        final p = one(t, profile: t.contains(r'$') ? 'USD' : 'TRY');
        expect(p.name, isNull);
        expect(
          kind.validate(p, contextOf(inputOf(t))),
          contains(const FieldProblem('name', 'asked')),
        );
      });
    }
  });

  group('one subscription per name; keep or replace', () {
    const t = 'Netflix aboneliğim aylık 229 TL ayın 5\'inde';

    test('the saved one is the same; a second create is refused', () async {
      final gate = gateOf(db);
      await kind.writer.write(one(t), writeContext(gate, subscriptionKind));
      final existing = await kind.existingOn(ownerA, '2026-12-24');
      final again = one('NETFLIX yarın yenilenecek aylık 249 TL');
      expect(kind.same(again, existing.single), isTrue);
      final r = await kind.writer.write(
        again,
        writeContext(gate, subscriptionKind, key: 'story:in2:in2:0:0:1'),
      );
      expect(r.error, 'exists');
      expect(await port.subscriptions(ownerA), hasLength(1));
    });

    test('replace changes amount and day, keeps the saved name', () async {
      final gate = gateOf(db);
      final first = writeContext(gate, subscriptionKind);
      await kind.writer.write(one(t), first);
      final r = await kind.writer.write(
        one('NETFLIX aboneliğim aylık 249 TL yarın yenilenecek'),
        _update(gate, first.recordId),
      );
      expect(r.status, StoryWriteStatus.applied);
      final s = (await port.subscriptions(ownerA)).single;
      expect(s.name, 'Netflix');
      expect(s.amount, const Money(24900, 'TRY'));
      expect(s.nextDate, '2026-12-24');
      expect(await movements(), isEmpty);
    });

    test('replace without a day keeps the saved day', () async {
      final gate = gateOf(db);
      final first = writeContext(gate, subscriptionKind);
      await kind.writer.write(one(t), first);
      await kind.writer.write(
        one('Netflix aboneliğim aylık 249 TL'),
        _update(gate, first.recordId),
      );
      expect((await port.subscriptions(ownerA)).single.nextDate, '2027-01-05');
    });

    test('replace in another currency is refused', () async {
      final gate = gateOf(db);
      final first = writeContext(gate, subscriptionKind);
      await kind.writer.write(one(t), first);
      final r = await kind.writer.write(
        one('Netflix subscription \$15 a month', profile: 'USD'),
        _update(gate, first.recordId),
      );
      expect(r.error, 'currency');
      expect(
        (await port.subscriptions(ownerA)).single.amount,
        const Money(22900, 'TRY'),
      );
    });

    test('a currency changed between check and write stops it', () async {
      final gate = gateOf(db);
      final first = writeContext(gate, subscriptionKind);
      await kind.writer.write(one(t), first);
      final k = SubscriptionKind(
        port: _SwapPort(port),
        activeOwner: () => active,
      );
      final r = await k.writer.write(
        one('Netflix aboneliğim aylık 249 TL'),
        _update(gate, first.recordId),
      );
      expect(r.status, StoryWriteStatus.failed);
      expect(
        (await port.subscriptions(ownerA)).single.amount,
        const Money(22900, 'TRY'),
      );
    });

    test('an update of another subscription is refused', () async {
      final gate = gateOf(db);
      final first = writeContext(gate, subscriptionKind);
      await kind.writer.write(one(t), first);
      final r = await kind.writer.write(
        one('Spotify aboneliğim aylık 60 TL'),
        _update(gate, first.recordId),
      );
      expect(r.error, 'replaces');
    });

    test('a retry of the same write is the same row', () async {
      final gate = gateOf(db);
      final c = writeContext(gate, subscriptionKind);
      await kind.writer.write(one(t), c);
      final r = await kind.writer.write(one(t), c);
      expect(r.status, StoryWriteStatus.duplicate);
      expect(await port.subscriptions(ownerA), hasLength(1));
    });

    test('one saved between check and write stops the write', () async {
      await port.put(
        ownerA,
        'other',
        const SubscriptionRecord(
          id: 'other',
          name: 'netflix',
          amount: Money(100, 'TRY'),
          period: 'monthly',
        ),
        create: true,
      );
      final k = SubscriptionKind(
        port: _LatePort(port),
        activeOwner: () => active,
      );
      final r = await k.writer.write(
        one(t),
        writeContext(gateOf(db), subscriptionKind),
      );
      expect(r.status, StoryWriteStatus.failed);
      expect(await port.subscriptions(ownerA), hasLength(1));
      expect(await journalOf(db), isEmpty);
    });

    test('two proposals of one name are the same thing', () {
      expect(
        kind.sameProposal(one(t), one('netflix yarın yenilenecek 229 TL')),
        isTrue,
      );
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
        expect(await port.subscriptions(ownerA), isEmpty);
        expect(await journalOf(db), isEmpty);

        final saved = await commit.choose(items.single, ownerRefNow: ownerA);
        expect(saved.state, StripItemState.saved);
        expect(await port.subscriptions(ownerA), hasLength(1));
        expect(await journalOf(db), hasLength(1));
        expect(await movements(), isEmpty);
      },
    );
  });

  group('gate, undo, two accounts', () {
    const t = 'Netflix aboneliğim aylık 229 TL';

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
          writeContext(gate, subscriptionKind),
        );
        expect(r.status, StoryWriteStatus.failed);
        expect(await port.subscriptions(ownerA), isEmpty);
        expect(await journalOf(db), isEmpty);
      });
    }

    test(
      'undo by the owner removes it; another owner changes nothing',
      () async {
        final gate = gateOf(db);
        final r = await kind.writer.write(
          one(t),
          writeContext(gate, subscriptionKind),
        );
        expect(
          (await gate.undo(r.journalId!, ownerRef: ownerB)).status,
          UndoStatus.foreignOwner,
        );
        expect(await port.subscriptions(ownerA), hasLength(1));
        expect(
          (await gate.undo(r.journalId!, ownerRef: ownerA)).status,
          UndoStatus.undone,
        );
        expect(await port.subscriptions(ownerA), isEmpty);
        expect(await kind.totals.single.read(_q(ownerA)), {'subscriptions': 0});
      },
    );

    test('undo of a replace brings the saved amount back', () async {
      final gate = gateOf(db);
      final first = writeContext(gate, subscriptionKind);
      await kind.writer.write(one(t), first);
      final r = await kind.writer.write(
        one('Netflix aboneliğim aylık 249 TL'),
        _update(gate, first.recordId),
      );
      await gate.undo(r.journalId!, ownerRef: ownerA);
      expect(
        (await port.subscriptions(ownerA)).single.amount,
        const Money(22900, 'TRY'),
      );
    });

    test("A's story never writes into B's scope", () async {
      active = ownerB;
      final r = await kind.writer.write(
        one(t),
        writeContext(gateOf(db), subscriptionKind),
      );
      expect(r.status, StoryWriteStatus.foreignOwner);
      expect(await journalOf(db), isEmpty);
      expect(await port.subscriptions(ownerA), isEmpty);
      expect(await port.subscriptions(ownerB), isEmpty);
    });

    test(
      "B's subscriptions are never A's: not counted, not the same",
      () async {
        active = ownerB;
        await kind.writer.write(
          one(t),
          writeContext(gateOf(db), subscriptionKind, owner: ownerB),
        );
        expect(await kind.existingOn(ownerA, '2026-12-24'), isEmpty);
        expect(await kind.totals.single.read(_q(ownerA)), {'subscriptions': 0});
      },
    );

    test('totals per currency and period, never summed', () async {
      final gate = gateOf(db);
      await kind.writer.write(one(t), writeContext(gate, subscriptionKind));
      await kind.writer.write(
        one('Spotify subscription \$10.99 a month', profile: 'USD'),
        writeContext(gate, subscriptionKind, key: 'story:in2:in2:0:0:1'),
      );
      await kind.writer.write(
        one('iCloud aboneliğim yıllık 400 TL'),
        writeContext(gate, subscriptionKind, key: 'story:in3:in3:0:0:1'),
      );
      expect(await kind.totals.single.read(_q(ownerA)), {
        'subscriptions': 3,
        'TRY/monthly': 22900,
        'USD/monthly': 1099,
        'TRY/yearly': 40000,
      });
    });

    test('the writer refuses what the validator refuses', () async {
      final r = await kind.writer.write(
        one('Netflix aboneliğim 229 TL'),
        writeContext(gateOf(db), subscriptionKind),
      );
      expect(r.status, StoryWriteStatus.rejected);
      expect(await journalOf(db), isEmpty);
    });

    test('no store bound: no write', () async {
      final r = await SubscriptionKind().writer.write(
        one(t),
        writeContext(gateOf(db), subscriptionKind),
      );
      expect(r.status, StoryWriteStatus.noGate);
    });

    test('one journal row: no words in plain columns', () async {
      await kind.writer.write(
        one(t),
        writeContext(gateOf(db), subscriptionKind),
      );
      final j = await journalOf(db);
      expect(j, hasLength(1));
      expect(j.single['op'], 'create');
      expect(j.single['owner_ref'], ownerA);
      for (final e in j.single.entries) {
        if (e.key == 'inverse_enc') continue;
        expect('${e.value}', isNot(contains('Netflix')), reason: e.key);
        expect(
          '${e.value}',
          isNot(matches(RegExp(r'(?<!\d)(?:229|22900)(?:\.0+)?(?!\d)'))),
          reason: e.key,
        );
      }
    });
  });

  group('off', () {
    test('release off; listed once; replaces the expense on its words', () {
      expect(kind.release, KindRelease.off);
      expect(kinds073().map((k) => k.id), [subscriptionKind]);
      expect(kind.routes, {MessageRoute.plan, MessageRoute.record});
      expect(kind.replaces, {'expense'});
      expect(
        StoryKinds.liveFrom(sliceOn: true, listed: () => [kind]).all,
        isEmpty,
      );
    });

    test('the model path gives no subscription', () {
      final ctx = contextOf(inputOf('Netflix aboneliğim aylık 229 TL'));
      expect(kind.fromModel(const {'kind': subscriptionKind}, 0, ctx), isNull);
    });

    test('an expense of the same story on other words stays', () {
      const t = 'dün markete 300 TL harcadım. Netflix aboneliğim aylık 229 TL';
      final items = proposeStory(inputOf(t), [
        ExpenseKind(),
        kind,
      ], now: writtenAt);
      final kinds = [
        for (final i in items)
          for (final a in i.alternatives) a.proposal.kindId,
      ];
      expect(kinds, containsAll(['expense', subscriptionKind]));
    });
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

int _scale(String currency) {
  var s = 1;
  for (var i = 0; i < minorDigitsOf(currency); i++) {
    s *= 10;
  }
  return s;
}

/// The first read finds nothing (one saved between check and write).
class _LatePort implements FinanceSubscriptionPort {
  _LatePort(this.inner);
  final FinanceSubscriptionPort inner;
  var reads = 0;

  @override
  Future<List<SubscriptionRecord>> subscriptions(String ownerRef) async =>
      reads++ == 0 ? const [] : inner.subscriptions(ownerRef);

  @override
  Future<void> put(
    String ownerRef,
    String recordId,
    SubscriptionRecord row, {
    required bool create,
  }) => inner.put(ownerRef, recordId, row, create: create);
}

/// The second read finds the subscription in another currency.
class _SwapPort implements FinanceSubscriptionPort {
  _SwapPort(this.inner);
  final FinanceSubscriptionPort inner;
  var reads = 0;

  @override
  Future<List<SubscriptionRecord>> subscriptions(String ownerRef) async {
    final s = await inner.subscriptions(ownerRef);
    if (reads++ == 0) return s;
    return [
      for (final x in s)
        SubscriptionRecord(
          id: x.id,
          name: x.name,
          amount: Money(x.amount.minor, 'USD'),
          period: x.period,
          nextDate: x.nextDate,
        ),
    ];
  }

  @override
  Future<void> put(
    String ownerRef,
    String recordId,
    SubscriptionRecord row, {
    required bool create,
  }) => inner.put(ownerRef, recordId, row, create: create);
}

TotalQuery _q(String owner) =>
    TotalQuery(ownerRef: owner, day: '2026-12-24', period: TotalPeriod.month);
