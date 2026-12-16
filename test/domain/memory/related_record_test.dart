import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/memory/related_record.dart';

final DateTime now = DateTime.utc(2026, 12, 16, 12);

RelatedRecordCandidate c(
  String id,
  String text, {
  RelatedRecordKind kind = RelatedRecordKind.entry,
  String? categoryId,
  DateTime? at,
  bool sensitive = false,
  bool archived = false,
  bool deleted = false,
}) => RelatedRecordCandidate(
  id: id,
  kind: kind,
  text: text,
  categoryId: categoryId,
  occurredAt: at ?? now.subtract(const Duration(days: 3)),
  isSensitive: sensitive,
  isArchived: archived,
  isDeleted: deleted,
);

List<String> ids(List<RelatedRecordSuggestion> s) => [for (final x in s) x.id];

/// Ortak kelime süzgecini tetiklemeyen ilgisiz dolgu kayıtları.
List<RelatedRecordCandidate> filler(int n) => [
  for (var i = 0; i < n; i++) c('f$i', 'dolgu$i kayit$i'),
];

void main() {
  group('normalizeRelatedTokens', () {
    test('Türkçe katlama: İ I ı ç ğ ö ş ü', () {
      expect(normalizeRelatedTokens('İSTANBUL Işık çiğ ÖĞÜN şüphe'), [
        'istanbul',
        'isik',
        'cig',
        'ogun',
        'suphe',
      ]);
    });

    test('kesme işareti böler, kısa ek atılır', () {
      expect(normalizeRelatedTokens("Ayşe'yle kahve"), ['ayse', 'kahve']);
    });

    test('yalnız sayı olan parçalar atılır', () {
      expect(normalizeRelatedTokens('market 350 TL 2026'), ['market']);
    });

    test('durak kelimeleri atılır (TR ve EN)', () {
      expect(normalizeRelatedTokens('bugün bir koşu ve the run with'), [
        'kosu',
        'run',
      ]);
    });

    test('3 harften kısa parçalar atılır', () {
      expect(normalizeRelatedTokens('ab yoga'), ['yoga']);
    });
  });

  group('suggestRelatedRecords: eşleşme', () {
    test('ortak anlamlı kelime öneri getirir', () {
      final s = suggestRelatedRecords(
        draft: const RelatedRecordDraft(text: 'Bugün Ayşe ile kahve içtim'),
        candidates: [c('a', 'Ayşe doğum günü'), c('b', 'Uyku 7 saat')],
        now: now,
      );
      expect(ids(s), ['a']);
      expect(s.single.matchedTerms, ['ayse']);
      expect(s.single.score, 1);
      expect(s.single.kind, RelatedRecordKind.entry);
    });

    test('ek ön ek eşleşmesi: koşu ~ koşuya (4+ harf)', () {
      final s = suggestRelatedRecords(
        draft: const RelatedRecordDraft(text: 'sabah koşuya çıktım'),
        candidates: [c('a', 'Koşu 5 km')],
        now: now,
      );
      expect(ids(s), ['a']);
    });

    test('3 harflik parça ön ek sayılmaz (yalnız tam eşleşme)', () {
      final s = suggestRelatedRecords(
        draft: const RelatedRecordDraft(text: 'çay'),
        candidates: [c('a', 'çaydanlık aldım'), c('b', 'çay molası')],
        now: now,
      );
      expect(ids(s), ['b']);
    });

    test('yalnız sayı ortaklığı öneri getirmez', () {
      final s = suggestRelatedRecords(
        draft: const RelatedRecordDraft(text: '350 harcadım'),
        candidates: [c('a', 'Fatura 350')],
        now: now,
      );
      expect(s, isEmpty);
    });

    test('yalnız durak kelimesi ortaklığı öneri getirmez', () {
      final s = suggestRelatedRecords(
        draft: const RelatedRecordDraft(text: 'bugün için'),
        candidates: [c('a', 'bugün için not')],
        now: now,
      );
      expect(s, isEmpty);
    });

    test('aynı kategori tek başına öneri sebebi değildir', () {
      final s = suggestRelatedRecords(
        draft: const RelatedRecordDraft(text: 'yüzme', categoryId: 'spor'),
        candidates: [c('a', 'koşu', categoryId: 'spor')],
        now: now,
      );
      expect(s, isEmpty);
    });

    test('boş ya da anlamsız taslak boş döner', () {
      expect(
        suggestRelatedRecords(
          draft: const RelatedRecordDraft(text: '  ve 12 '),
          candidates: [c('a', 've 12')],
          now: now,
        ),
        isEmpty,
      );
    });
  });

  group('suggestRelatedRecords: sıra ve sınır', () {
    test('çok kelime eşleşen önce gelir', () {
      final s = suggestRelatedRecords(
        draft: const RelatedRecordDraft(text: 'Ayşe ile kahve'),
        candidates: [c('one', 'kahve'), c('two', 'Ayşe kahve sohbet')],
        now: now,
      );
      expect(ids(s), ['two', 'one']);
      expect(s.first.matchedTerms, ['ayse', 'kahve']);
    });

    test('eşit skorda aynı kategori önce, sonra yeni olan, sonra id', () {
      final s = suggestRelatedRecords(
        draft: const RelatedRecordDraft(text: 'kahve', categoryId: 'icecek'),
        candidates: [
          c('z_old', 'kahve', at: now.subtract(const Duration(days: 9))),
          c('y_new', 'kahve', at: now.subtract(const Duration(days: 1))),
          c(
            'x_cat',
            'kahve',
            categoryId: 'icecek',
            at: now.subtract(const Duration(days: 20)),
          ),
        ],
        now: now,
      );
      expect(ids(s), ['x_cat', 'y_new', 'z_old']);
      expect(s.first.sameCategory, isTrue);
      expect(s[1].sameCategory, isFalse);
    });

    test('eşit her şeyde id sırası (deterministik)', () {
      final at = now.subtract(const Duration(days: 2));
      final s = suggestRelatedRecords(
        draft: const RelatedRecordDraft(text: 'kahve'),
        candidates: [
          c('b', 'kahve', at: at),
          c('a', 'kahve', at: at),
        ],
        now: now,
      );
      expect(ids(s), ['a', 'b']);
    });

    test('en çok 3 öneri (varsayılan)', () {
      final s = suggestRelatedRecords(
        draft: const RelatedRecordDraft(text: 'kahve'),
        candidates: [
          for (var i = 0; i < 5; i++) c('k$i', 'kahve'),
          ...filler(30),
        ],
        now: now,
      );
      expect(s.length, 3);
      expect(kRelatedRecordDefaultLimit, 3);
    });

    test(
      'ortak kelime süzgeci: adayların %20 fazlasına uyan kelime yok sayılır',
      () {
        // 10 aday; "market" 3'üne uyar (%30) → yok sayılır; "kahve" 1'ine uyar.
        final cands = [
          c('n1', 'market ekmek'),
          c('n2', 'market peynir'),
          c('n3', 'market sabun'),
          c('k', 'kahve'),
          ...filler(6),
        ];
        final s = suggestRelatedRecords(
          draft: const RelatedRecordDraft(text: 'market kahve'),
          candidates: cands,
          now: now,
        );
        expect(ids(s), ['k']);
        expect(s.single.matchedTerms, ['kahve']);
      },
    );

    test('ortak kelime süzgeci tam %20de devrede değildir', () {
      // 10 aday; "kahve" 2'sine uyar (%20, fazlası değil) → sayılır.
      final s = suggestRelatedRecords(
        draft: const RelatedRecordDraft(text: 'kahve'),
        candidates: [c('a', 'kahve'), c('b', 'kahve'), ...filler(8)],
        now: now,
      );
      expect(ids(s), ['a', 'b']);
    });

    test('10 adaydan az iken süzgeç çalışmaz', () {
      final s = suggestRelatedRecords(
        draft: const RelatedRecordDraft(text: 'kahve'),
        candidates: [c('a', 'kahve'), c('b', 'kahve'), c('x', 'su')],
        now: now,
      );
      expect(ids(s), ['a', 'b']);
    });

    test('parametreler değiştirilebilir (limit, en az eşleşme)', () {
      final s = suggestRelatedRecords(
        draft: const RelatedRecordDraft(text: 'Ayşe kahve'),
        candidates: [c('one', 'kahve'), c('two', 'Ayşe kahve')],
        now: now,
        params: const RelatedRecordParams(minMatchedTerms: 2, limit: 1),
      );
      expect(ids(s), ['two']);
    });
  });

  group('suggestRelatedRecords: dışlama', () {
    test('silinmiş kayıt önerilmez', () {
      final s = suggestRelatedRecords(
        draft: const RelatedRecordDraft(text: 'kahve'),
        candidates: [c('a', 'kahve', deleted: true)],
        now: now,
      );
      expect(s, isEmpty);
    });

    test('düzenlenen kaydın kendisi önerilmez', () {
      final s = suggestRelatedRecords(
        draft: const RelatedRecordDraft(text: 'kahve', editingId: 'a'),
        candidates: [c('a', 'kahve'), c('b', 'kahve')],
        now: now,
      );
      expect(ids(s), ['b']);
    });

    test('gelecekteki kayıt önerilmez; tam şimdi olan önerilir', () {
      final s = suggestRelatedRecords(
        draft: const RelatedRecordDraft(text: 'kahve'),
        candidates: [
          c('future', 'kahve', at: now.add(const Duration(minutes: 1))),
          c('nowish', 'kahve', at: now),
        ],
        now: now,
      );
      expect(ids(s), ['nowish']);
    });

    test('hassas kategori varsayılan olarak önerilmez', () {
      final cands = [c('s', 'kahve', sensitive: true)];
      expect(
        suggestRelatedRecords(
          draft: const RelatedRecordDraft(text: 'kahve'),
          candidates: cands,
          now: now,
        ),
        isEmpty,
      );
      expect(
        ids(
          suggestRelatedRecords(
            draft: const RelatedRecordDraft(text: 'kahve'),
            candidates: cands,
            now: now,
            params: const RelatedRecordParams(includeSensitive: true),
          ),
        ),
        ['s'],
      );
    });

    test('arşivli varsayılan olarak önerilmez; bayrakla önerilir', () {
      final cands = [c('ar', 'kahve', archived: true)];
      expect(
        suggestRelatedRecords(
          draft: const RelatedRecordDraft(text: 'kahve'),
          candidates: cands,
          now: now,
        ),
        isEmpty,
      );
      expect(
        ids(
          suggestRelatedRecords(
            draft: const RelatedRecordDraft(text: 'kahve'),
            candidates: cands,
            now: now,
            params: const RelatedRecordParams(includeArchived: true),
          ),
        ),
        ['ar'],
      );
    });

    test('dışlanan aday ortak kelime sayımına girmez', () {
      // 10 aday görünür ama 5'i silinmiş: kalan 5 < 10 → süzgeç yok.
      final s = suggestRelatedRecords(
        draft: const RelatedRecordDraft(text: 'kahve'),
        candidates: [
          c('a', 'kahve'),
          c('b', 'kahve'),
          c('c', 'kahve'),
          for (var i = 0; i < 5; i++) c('d$i', 'kahve', deleted: true),
          c('x', 'su'),
          c('y', 'çay'),
        ],
        now: now,
      );
      expect(ids(s), ['a', 'b', 'c']);
    });

    test('tür bilgisi korunur (varlık, anı)', () {
      final s = suggestRelatedRecords(
        draft: const RelatedRecordDraft(text: 'Ayşe ile yürüyüş'),
        candidates: [
          c('p', 'Ayşe', kind: RelatedRecordKind.entity),
          c(
            'm',
            'yürüyüş sonrası iyi uyuyor',
            kind: RelatedRecordKind.memoryFact,
          ),
        ],
        now: now,
      );
      expect(
        {for (final x in s) x.id: x.kind},
        {'p': RelatedRecordKind.entity, 'm': RelatedRecordKind.memoryFact},
      );
    });
  });

  group('daysAgo: yerel takvim günü', () {
    // Gerçek sınama: TZ=UTC, TZ=Europe/Istanbul ve TZ=Europe/Berlin ile koşulur.
    test('yerel gece yarısını geçen 1 saat 1 gün sayılır', () {
      final localNow = DateTime(2026, 12, 16, 0, 30);
      final localBefore = DateTime(2026, 12, 15, 23, 30);
      final s = suggestRelatedRecords(
        draft: const RelatedRecordDraft(text: 'kahve'),
        candidates: [c('a', 'kahve', at: localBefore.toUtc())],
        now: localNow.toUtc(),
      );
      expect(s.single.daysAgo, 1);
    });

    test('aynı yerel gün 0', () {
      final localNow = DateTime(2026, 12, 16, 23, 30);
      final s = suggestRelatedRecords(
        draft: const RelatedRecordDraft(text: 'kahve'),
        candidates: [
          c('a', 'kahve', at: DateTime(2026, 12, 16, 0, 10).toUtc()),
        ],
        now: localNow.toUtc(),
      );
      expect(s.single.daysAgo, 0);
    });

    test('yaz saati geçişini kapsayan aralık tam gün sayılır', () {
      // Berlin 2026-03-29 ileri geçiş (gün 23 saat); İstanbul'da geçiş yok.
      final localNow = DateTime(2026, 6, 1, 0, 30);
      final s = suggestRelatedRecords(
        draft: const RelatedRecordDraft(text: 'kahve'),
        candidates: [c('a', 'kahve', at: DateTime(2026, 3, 1, 23, 30).toUtc())],
        now: localNow.toUtc(),
      );
      expect(s.single.daysAgo, 92);
    });
  });
}
