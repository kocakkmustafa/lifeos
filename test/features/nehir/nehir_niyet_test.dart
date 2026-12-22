// LIFE-UX-04 adım B: niyet ayrımı + taslak kuralları (saf birim testleri).
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/features/nehir/nehir_niyet.dart';
import 'package:lifeos/features/nehir/nehir_taslak.dart';

void main() {
  final now = DateTime(2026, 11, 9, 10);

  NehirNiyet niyet(String s) =>
      nehirNiyet(s, now, parseCaptureCandidates(s, now: now));

  group('niyet ayrımı', () {
    test(
      'KAYIT cümleleri soru sayılmaz (parser onları da ayrıştırsa bile)',
      () {
        expect(niyet('yarın 14:00 toplantı'), NehirNiyet.kayit);
        expect(niyet('yarın 14:00 doktor randevum var'), NehirNiyet.kayit);
        expect(niyet('bugün markete 450 TL'), NehirNiyet.kayit);
        expect(niyet('12 Kasım internet faturası 312 TL'), NehirNiyet.kayit);
        // Dönemsiz ve ipucusuz: kayıttır; eksik tarih kartta sorulur.
        expect(niyet('internet faturası 312 TL'), NehirNiyet.kayit);
      },
    );

    test('tam genişlik ？ ve Arapça ؟ soru işareti sayılır', () {
      for (final q in ['保証一覧は？', '有没有保修？', 'ما هي الضمانات؟']) {
        expect(niyet(q), NehirNiyet.hafizaSorusu, reason: q);
      }
    });

    test('hafıza soruları', () {
      expect(
        niyet('önümüzdeki 14 günde faturalarım?'),
        NehirNiyet.hafizaSorusu,
      );
      expect(niyet('önümüzdeki 14 günde faturalarım'), NehirNiyet.hafizaSorusu);
      expect(
        niyet('garantisi yaklaşan cihazım var mı'),
        NehirNiyet.hafizaSorusu,
      );
      // Harcama sorusu tanınır; motor "unsupported" der (kayda dönüşmez).
      expect(niyet('bu ay ne kadar harcadım?'), NehirNiyet.hafizaSorusu);
    });

    test('kapsam dışı soru ve anlaşılmayan metin', () {
      expect(niyet('hava nasıl olacak?'), NehirNiyet.kapsamDisiSoru);
      expect(niyet('yarın ne zaman müsaitim'), NehirNiyet.kapsamDisiSoru);
      expect(niyet('asdfgh'), NehirNiyet.anlasilmadi);
    });
  });

  group('taslak kuralları', () {
    final bugun = DateTime(2026, 11, 9);

    NehirTaslak taslak(String s, {DateTime? secili}) {
      final c = parseCaptureCandidates(s, now: now).single;
      return NehirTaslak(
        id: 1,
        metin: s,
        aday: c,
        varsayilanGun: secili ?? bugun,
      );
    }

    test('ölçüm/finans: tarih yoksa seçili gün ÖNERİLİR, onayda yazılır', () {
      final t = taslak('bugün markete 450 TL', secili: DateTime(2026, 11, 5));
      expect(t.aday.date, isNull);
      expect(t.tarihOneri, isTrue);
      expect(t.yazimGunu, DateTime(2026, 11, 5));
      final c = t.onayAdayi(now)!;
      expect(c.canPersist, isTrue);
      expect(c.date, DateTime(2026, 11, 5));
    });

    test('tarihli belge: ayrıştırılan tarih korunur, seçili günle ezilmez', () {
      final t = taslak('yarın 14:00 toplantı', secili: DateTime(2026, 11, 5));
      expect(t.aday.kind, CandidateKind.appointment);
      expect(t.yazimGunu, DateTime(2026, 11, 10));
      expect(t.onayAdayi(now)!.date, DateTime(2026, 11, 10));
    });

    test('belge tarihi yoksa sorulur: onay adayı yok, seçili gün yazılmaz', () {
      final t = taslak('internet faturası 312 TL');
      expect(t.yazimGunu, isNull);
      expect(t.eksikler, contains('date'));
      expect(t.onaylanabilir, isFalse);
      expect(t.onayAdayi(now), isNull);
      final duzeltilmis = t.kopya(
        aday: t.aday.edited(date: DateTime(2026, 11, 20), at: now),
      );
      expect(duzeltilmis.eksikler, isEmpty);
      expect(duzeltilmis.yazimGunu, DateTime(2026, 11, 20));
    });

    test(
      'düşük güven: kontrol işaretlenmeden ya da düzeltmeden onaylanmaz',
      () {
        final dusuk = CaptureCandidate(
          kind: CandidateKind.expense,
          raw: 'belirsiz 45',
          amount: 45,
          unit: 'tl',
          provenance: SourceProvenance(
            source: CaptureSource.userManual,
            createdAt: now,
            confidence: 0.4,
          ),
        );
        final t = NehirTaslak(
          id: 1,
          metin: 'belirsiz 45',
          aday: dusuk,
          varsayilanGun: bugun,
        );
        expect(t.dusukGuven, isTrue);
        expect(t.onaylanabilir, isFalse);
        expect(t.kopya(kontrolEdildi: true).onaylanabilir, isTrue);
        expect(
          t.kopya(aday: dusuk.edited(amount: 50, at: now)).onaylanabilir,
          isTrue,
          reason: 'düzeltme açık beyandır',
        );
      },
    );
  });
}
