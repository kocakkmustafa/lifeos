// L2-058 (M20) — a subscription told in the quick entry is offered on the
// confirm card with its name, sum and rhythm, and is written only after a yes:
// one row of the subscriptions table, never a money movement. Real start of
// the write gate, in-memory database; invented values, no network.
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/drift_capture_candidate_store.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/features/finance/providers/finance_planning_providers.dart';
import 'package:lifeos/features/nehir/nehir_niyet.dart';
import 'package:lifeos/features/nehir/nehir_taslak.dart';
import 'package:lifeos/features/nehir/nehir_yazim.dart';
import 'package:lifeos/features/today/domain/capture_commit_service.dart';
import 'package:lifeos/features/today/domain/quick_capture_apply_service.dart';

import '../../app/di/story_binding_harness.dart';
import 'nehir_test_harness.dart';

List<CaptureCandidate> _read(String text, DateTime now, {String lang = 'tr'}) =>
    nehirAyir(
      text,
      now,
      dil: lang,
      adayla: (m, d) => parseCaptureCandidates(m, now: now, languageCode: d),
    ).adaylar;

NehirTaslak _draft(CaptureCandidate c, DateTime now, {String id = 'd-1'}) =>
    NehirTaslak(
      id: 1,
      metin: c.raw,
      aday: c,
      varsayilanGun: DateTime(now.year, now.month, now.day),
      kaliciId: id,
    );

void main() {
  final now = DateTime(2026, 12, 24, 21);

  group('the offer', () {
    test('a clear subscription takes the place of the expense', () {
      final c = _read('Netflix aboneliğim aylık 229 TL', now).single;
      expect(c.kind, CandidateKind.subscription);
      expect((c.amount, c.unit), (229, 'TRY'));
      expect(c.status, CandidateStatus.pending);
      // No day is said, so none is made up.
      expect(c.date, isNull);
    });

    test('the day of the month becomes the next charge day', () {
      final c = _read(
        "Spotify üyeliğim aylık 99 TL, ayın 5'inde çekiliyor",
        now,
      ).single;
      expect(c.kind, CandidateKind.subscription);
      expect(c.date, DateTime(2027, 1, 5));
    });

    test('one-off payments and open rhythms offer no subscription', () {
      for (final (lang, text) in const [
        ('tr', 'Netflix 229 TL ödedim'),
        ('tr', 'dün markete 450 TL'),
        ('en', r'Netflix $15.49'),
        ('en', 'Netflix 15.49 a month'),
        ('en', r'cancelled Netflix, $15 a month'),
        ('en', r'do I need a Netflix subscription for $15 a month?'),
      ]) {
        expect(
          _read(text, now, lang: lang).map((c) => c.kind),
          isNot(contains(CandidateKind.subscription)),
          reason: text,
        );
      }
    });
  });

  group('the write', () {
    TestWidgetsFlutterBinding.ensureInitialized();
    final h = StoryBindingHarness();
    setUp(h.setUp);
    tearDown(h.tearDown);

    Future<NehirYazimSonucu> write(
      NehirTaslak t, {
      String owner = storyBindingOwnerA,
    }) => nehirYaz(
      commit: CaptureCommitService(
        store: DriftCaptureCandidateStore(h.db),
        legacy: QuickCaptureApplyService(KayitliYuzey()),
      ),
      ownerRef: owner,
      paraBirimi: () async => 'TRY',
      taslak: t,
      simdi: h.now,
    );
    Future<List<SubscriptionData>> saved() =>
        FinancePlanningRepository(h.db).getSubscriptions();

    test('yes writes one subscription and no movement; a second yes none, and '
        'the same name from another draft is told', () async {
      final c = _read('Netflix aboneliğim aylık 229 TL', h.now).single;
      expect(await saved(), isEmpty);
      expect(await write(_draft(c, h.now)), NehirYazimSonucu.yazildi);
      final s = (await saved()).single;
      expect(
        (s.title, s.amount, s.currency, s.period),
        ('Netflix', 229, 'TRY', 'monthly'),
      );
      expect(await h.db.select(h.db.financeTransactions).get(), isEmpty);

      expect(await write(_draft(c, h.now)), NehirYazimSonucu.tekrar);
      expect(
        await write(_draft(c, h.now, id: 'd-2')),
        NehirYazimSonucu.zatenVar,
      );
      expect(await saved(), hasLength(1));
    });

    test(
      'a corrected sum is the one that is written, with its own currency',
      () async {
        final c = _read(
          r'my Spotify subscription is $10.99 a month',
          h.now,
          lang: 'en',
        ).single.edited(amount: 12.99, at: h.now);
        expect(await write(_draft(c, h.now)), NehirYazimSonucu.yazildi);
        final s = (await saved()).single;
        expect((s.title, s.amount, s.currency), ('Spotify', 12.99, 'USD'));
      },
    );

    test('another owner than the signed-in one gets nothing', () async {
      final c = _read('Netflix aboneliğim aylık 229 TL', h.now).single;
      expect(
        await write(_draft(c, h.now), owner: 'acct:user-b'),
        NehirYazimSonucu.hata,
      );
      expect(await h.db.select(h.db.subscriptions).get(), isEmpty);
    });
  });

  group('the card', () {
    tearDown(() => ScopeService.setCurrentUserId(null));

    testWidgets('shows name, sum with rhythm and the open day; nothing is '
        'written before the yes', (t) async {
      final o = bellekOrtami();
      await pumpNehir(t, o, gercekDepo: true);
      await t.enterText(
        find.byKey(const ValueKey('nehir-girdi')),
        'Netflix aboneliğim aylık 229 TL',
      );
      await t.tap(find.byKey(const ValueKey('nehir-gonder')));
      await settleAsync(t);
      final id = kapsayici(t).read(nehirBekleyenProvider).single.id;
      Finder within(String key, String text) => find.descendant(
        of: find.byKey(ValueKey('$key-$id')),
        matching: find.textContaining(text, findRichText: true),
      );
      expect(within('nehir-onay-ad', 'Netflix'), findsOneWidget);
      expect(within('nehir-onay-tutar', '229'), findsOneWidget);
      expect(find.byKey(ValueKey('nehir-onay-sonraki-$id')), findsOneWidget);
      // It is no record of today.
      expect(find.byKey(ValueKey('nehir-onay-tarih-$id')), findsNothing);
      await t.runAsync(() async {
        expect(await o.db.select(o.db.subscriptions).get(), isEmpty);
      });
    });
  });
}
