import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';

void main() {
  final t0 = DateTime(2026, 11, 8, 9);

  CaptureCandidate candidate({
    CandidateKind kind = CandidateKind.expense,
    String raw = 'kahve 85 tl',
    double? amount = 85,
    DateTime? date,
    String? sourceRef,
    CaptureSource source = CaptureSource.userManual,
    double confidence = 1,
  }) => CaptureCandidate(
    kind: kind,
    raw: raw,
    amount: amount,
    date: date,
    provenance: SourceProvenance(
      source: source,
      sourceRef: sourceRef,
      createdAt: t0,
      confidence: confidence,
    ),
  );

  group('kaynak sözleşmesi', () {
    test('kaynak adları sürümler arası sabit (ana talimat §5.2)', () {
      expect(CaptureSource.values.map((s) => s.wireName), [
        'user_manual',
        'import_csv',
        'healthkit',
        'calendar',
        'photo_ocr',
        'parsed_ai',
      ]);
    });

    test(
      'mevcut CaptureType değerlerinin hepsi bir CandidateKind\'e eşlenir',
      () {
        for (final type in CaptureType.values) {
          final c = CaptureCandidate.fromCapturedEntry(
            CapturedEntry(type: type, raw: 'x'),
            createdAt: t0,
          );
          expect(c.kind.name, type.name, reason: '$type');
        }
      },
    );

    test('belirsiz ayrıştırıcı satırı düşük güvenle işaretlenir', () {
      final c = CaptureCandidate.fromCapturedEntry(
        const CapturedEntry(
          type: CaptureType.expense,
          raw: 'kahve',
          amount: 85,
          confident: false,
        ),
        createdAt: t0,
      );
      expect(
        c.provenance.confidence,
        lessThan(CaptureCandidate.reviewThreshold),
      );
      expect(c.needsReview, isTrue);
    });
  });

  group('onay kapısı', () {
    test('onaysız aday kalıcı kayda yazılamaz', () {
      expect(candidate().canPersist, isFalse);
    });

    test('onay sonrası canPersist true ve userConfirmed işaretlenir', () {
      final c = candidate().confirm(t0);
      expect(c.status, CandidateStatus.confirmed);
      expect(c.provenance.userConfirmed, isTrue);
      expect(c.canPersist, isTrue);
    });

    test('tutarı olmayan gider onaylanamaz; sessiz düzeltme yok', () {
      expect(() => candidate(amount: null).confirm(t0), throwsStateError);
      expect(() => candidate(amount: 0).confirm(t0), throwsStateError);
    });

    test('tarihi belirsiz fatura/randevu/garanti onaylanamaz (senaryo 1)', () {
      for (final kind in [
        CandidateKind.bill,
        CandidateKind.appointment,
        CandidateKind.warranty,
      ]) {
        final c = candidate(kind: kind, amount: null);
        expect(c.missingFields, contains('date'), reason: '$kind');
        expect(c.needsReview, isTrue);
        expect(() => c.confirm(t0), throwsStateError);
      }
      final ok = candidate(
        kind: CandidateKind.bill,
        amount: null,
        date: DateTime(2026, 11, 12),
      ).confirm(t0);
      expect(ok.canPersist, isTrue);
    });

    test('unknown tür hiçbir zaman yazılamaz', () {
      expect(
        () => candidate(kind: CandidateKind.unknown, amount: null).confirm(t0),
        throwsStateError,
      );
    });

    test('reddedilen aday onaylanamaz ve yazılamaz', () {
      final rejected = candidate().reject();
      expect(rejected.canPersist, isFalse);
      expect(() => rejected.confirm(t0), throwsStateError);
    });

    test('düzenleme izi tutar ve onayı sıfırlar', () {
      final confirmed = candidate().confirm(t0);
      final edited = confirmed.edited(amount: 90, at: t0);
      expect(edited.status, CandidateStatus.pending);
      expect(edited.provenance.userConfirmed, isFalse);
      expect(edited.canPersist, isFalse);
      expect(edited.provenance.editHistory.single.field, 'amount');
      expect(edited.provenance.editHistory.single.from, '85.0');
      expect(edited.provenance.editHistory.single.to, '90.0');
    });
  });

  group('inceleme bulguları (bağımsız reviewer)', () {
    test('reddedilen aday düzenlenip dirilemez', () {
      final rejected = candidate().reject();
      expect(() => rejected.edited(amount: 90, at: t0), throwsStateError);
    });

    test('NaN ve sonsuz tutar onaylanamaz', () {
      expect(() => candidate(amount: double.nan).confirm(t0), throwsStateError);
      expect(
        () => candidate(amount: double.infinity).confirm(t0),
        throwsStateError,
      );
      expect(
        () => candidate(amount: double.negativeInfinity).confirm(t0),
        throwsStateError,
      );
    });

    test(
      'su/uyku/adım eksik ya da negatif miktar, ruh hâli 1-5 dışı onaylanamaz',
      () {
        for (final kind in [
          CandidateKind.water,
          CandidateKind.sleep,
          CandidateKind.caffeine,
          CandidateKind.workout,
          CandidateKind.steps,
          CandidateKind.mood,
        ]) {
          expect(
            () => candidate(kind: kind, amount: null).confirm(t0),
            throwsStateError,
            reason: '$kind null',
          );
          expect(
            () => candidate(kind: kind, amount: -5).confirm(t0),
            throwsStateError,
            reason: '$kind -5',
          );
        }
        expect(
          () => candidate(kind: CandidateKind.mood, amount: 99).confirm(t0),
          throwsStateError,
        );
        expect(
          candidate(kind: CandidateKind.mood, amount: 3).confirm(t0).canPersist,
          isTrue,
        );
      },
    );

    test('fatura ve dekont tutarsız onaylanabilir (bilinçli, ADR-0001)', () {
      expect(
        candidate(
          kind: CandidateKind.bill,
          amount: null,
          date: DateTime(2026, 11, 12),
        ).confirm(t0).canPersist,
        isTrue,
      );
      expect(
        candidate(
          kind: CandidateKind.receipt,
          amount: null,
        ).confirm(t0).canPersist,
        isTrue,
      );
    });

    test('onay anı izde saklanır; düzenleme onayı ve onay anını sıfırlar', () {
      final confirmed = candidate().confirm(t0);
      expect(confirmed.provenance.confirmedAt, t0);
      final edited = confirmed.edited(amount: 90, at: t0);
      expect(edited.provenance.confirmedAt, isNull);
    });

    test(
      'doğrudan kurulan confirmed ama onaysız/onay anı yok aday yazılamaz',
      () {
        final noUser = CaptureCandidate(
          kind: CandidateKind.expense,
          raw: 'x',
          amount: 5,
          status: CandidateStatus.confirmed,
          provenance: SourceProvenance(
            source: CaptureSource.userManual,
            createdAt: t0,
            confidence: 1,
          ),
        );
        expect(noUser.canPersist, isFalse);
        final noAt = CaptureCandidate(
          kind: CandidateKind.expense,
          raw: 'x',
          amount: 5,
          status: CandidateStatus.confirmed,
          provenance: SourceProvenance(
            source: CaptureSource.userManual,
            createdAt: t0,
            confidence: 1,
            userConfirmed: true,
          ),
        );
        expect(noAt.canPersist, isFalse);
      },
    );

    test(
      'NaN güven debug\'da kurucuda reddedilir (release\'te needsReview true)',
      () {
        expect(
          () => candidate(confidence: double.nan),
          throwsA(isA<AssertionError>()),
        );
      },
    );

    test('aynı belgenin iki ayrı fotoğrafı (farklı hash): olası ikiz', () {
      final first = candidate(
        kind: CandidateKind.receipt,
        raw: 'dekont foto 1',
        sourceRef: 'sha256:aaa',
        source: CaptureSource.photoOcr,
        date: DateTime(2026, 11, 8),
      ).confirm(t0);
      final second = candidate(
        kind: CandidateKind.receipt,
        raw: 'dekont foto 2 (başka ışık)',
        sourceRef: 'sha256:bbb',
        source: CaptureSource.photoOcr,
        date: DateTime(2026, 11, 8),
      );
      expect(checkDuplicate(second, [first]), DuplicateVerdict.possibleTwin);
    });

    test('boş sourceRef iki farklı belgeyi sert eşlemez', () {
      final first = candidate(
        kind: CandidateKind.receipt,
        sourceRef: '',
        source: CaptureSource.photoOcr,
        amount: 10,
      ).confirm(t0);
      final other = candidate(
        kind: CandidateKind.receipt,
        sourceRef: ' ',
        source: CaptureSource.photoOcr,
        amount: 20,
      );
      expect(checkDuplicate(other, [first]), DuplicateVerdict.none);
    });

    test('aday kendisiyle eşleşmez', () {
      final c = candidate().confirm(t0);
      expect(checkDuplicate(c, [c]), DuplicateVerdict.none);
    });

    test('UTC an ile yerel karşılığı aynı güne düşer', () {
      final utc = DateTime.utc(2026, 11, 12, 22);
      expect(
        candidate(date: utc).fingerprint,
        candidate(date: utc.toLocal()).fingerprint,
      );
    });

    test('Türkçe büyük/küçük harf ve boşluk parmak izini bozmaz', () {
      expect(
        candidate(raw: 'KAHVE   İÇTİM 85').fingerprint,
        candidate(raw: 'kahve içtim 85').fingerprint,
      );
    });
  });

  group('çift yazma (senaryo 2)', () {
    test(
      'aynı dekont (aynı kaynak başvurusu) iki kez: ikinci yazım engellenir',
      () {
        final first = candidate(
          kind: CandidateKind.receipt,
          raw: 'dekont',
          sourceRef: 'sha256:abc',
          source: CaptureSource.photoOcr,
        ).confirm(t0);
        final again = candidate(
          kind: CandidateKind.receipt,
          raw: 'dekont (tekrar yüklendi)',
          sourceRef: 'sha256:abc',
          source: CaptureSource.photoOcr,
        );
        expect(
          checkDuplicate(again, [first]),
          DuplicateVerdict.identicalSource,
        );
      },
    );

    test('aynı başvuru farklı kaynaktan gelirse sert engel yok', () {
      final first = candidate(
        sourceRef: 'x1',
        source: CaptureSource.importCsv,
      ).confirm(t0);
      final other = candidate(sourceRef: 'x1');
      // Kaynak farklı: sert engel yok; içerik aynı: olası ikiz.
      expect(checkDuplicate(other, [first]), DuplicateVerdict.possibleTwin);
    });

    test(
      'kaynak başvurusu olmayan aynı içerik: olası ikiz, karar kullanıcıda',
      () {
        final first = candidate().confirm(t0);
        final again = candidate(raw: 'Kahve   85 TL ');
        expect(again.fingerprint, first.fingerprint);
        expect(checkDuplicate(again, [first]), DuplicateVerdict.possibleTwin);
      },
    );

    test('farklı tutar ya da tarih ikiz sayılmaz', () {
      final first = candidate().confirm(t0);
      expect(
        checkDuplicate(candidate(amount: 90), [first]),
        DuplicateVerdict.none,
      );
      final dated = candidate(date: DateTime(2026, 11, 7)).confirm(t0);
      expect(
        checkDuplicate(candidate(date: DateTime(2026, 11, 8)), [dated]),
        DuplicateVerdict.none,
      );
    });

    test('onaylanmamış ya da reddedilmiş kayıtlar ikiz saymaz', () {
      final pending = candidate();
      final rejected = candidate().reject();
      expect(
        checkDuplicate(candidate(), [pending, rejected]),
        DuplicateVerdict.none,
      );
    });

    test('tarih parmak izi saat dilimi/saatten bağımsızdır', () {
      final a = candidate(date: DateTime(2026, 11, 12, 1));
      final b = candidate(date: DateTime(2026, 11, 12, 23, 59));
      expect(a.fingerprint, b.fingerprint);
    });
  });
}
