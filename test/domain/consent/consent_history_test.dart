// LIFE-224 · hesap başına rıza kaydı ve olay günlüğü (KARAR 3706acf, Q1–Q4).
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/consent/consent.dart';

final _t0 = DateTime.utc(2026, 12, 3, 9);
DateTime _at(int minutes) => _t0.add(Duration(minutes: minutes));

const _crash = ConsentPurpose.crashReport;
const _r1 = ConsentPurpose.aiTransfer;

ConsentSnapshot _grant(
  ConsentSnapshot s,
  ConsentPurpose p,
  String? account,
  int minute, {
  String? source,
}) => s.withGrant(
  p,
  at: _at(minute),
  source: source ?? 'g$minute',
  accountId: account,
);

ConsentSnapshot _withdraw(
  ConsentSnapshot s,
  ConsentPurpose p,
  String? account,
  int minute, {
  String? source,
}) => s.withWithdrawal(
  p,
  at: _at(minute),
  source: source ?? 'w$minute',
  accountId: account,
);

void main() {
  group('A→B→A: hesap başına kayıt, geçmiş ezilmez', () {
    test(
      'A verir, B girer: B için sorulmadı; A dönünce kendi kaydı geçerli',
      () {
        var s = _grant(ConsentSnapshot.empty, _crash, 'a', 1);
        expect(s.isGranted(_crash, accountId: 'a'), isTrue);
        expect(s.status(_crash, accountId: 'b'), ConsentStatus.notAsked);
        expect(s.isGranted(_crash, accountId: 'b'), isFalse);
        s = _grant(s, _crash, 'b', 2);
        expect(s.isGranted(_crash, accountId: 'b'), isTrue);
        expect(s.isGranted(_crash, accountId: 'a'), isTrue, reason: 'A→B→A');
        expect(s.history(_crash, accountId: 'a'), hasLength(1));
        expect(s.history(_crash, accountId: 'b'), hasLength(1));
      },
    );

    test('B geri çekince A etkilenmez; B kapalı kalır', () {
      var s = _grant(ConsentSnapshot.empty, _crash, 'a', 1);
      s = _grant(s, _crash, 'b', 2);
      s = _withdraw(s, _crash, 'b', 3);
      expect(s.status(_crash, accountId: 'b'), ConsentStatus.withdrawn);
      expect(s.isGranted(_crash, accountId: 'a'), isTrue);
    });

    test('R1 kapsamı hesap başına: B\'nin seçimi A\'nınkini değiştirmez', () {
      var s = ConsentSnapshot.empty.withGrant(
        _r1,
        at: _at(1),
        source: 'x',
        accountId: 'a',
        aiScope: {AiDataClass.finance},
      );
      s = s.withGrant(
        _r1,
        at: _at(2),
        source: 'y',
        accountId: 'b',
        aiScope: {AiDataClass.relationships},
      );
      expect(s.serverScopeWire(accountId: 'a'), ['normal', 'finance']);
      expect(s.serverScopeWire(accountId: 'b'), ['normal', 'relationships']);
      expect(s.entry(_r1, accountId: 'a')!.aiScope, {AiDataClass.finance});
    });

    test('oturumsuz (hesap null) hiçbir hesabın kaydını açık göstermez', () {
      final s = _grant(ConsentSnapshot.empty, _crash, 'a', 1);
      expect(s.status(_crash), ConsentStatus.otherAccount);
      expect(s.isGranted(_crash), isFalse);
    });
  });

  group('geçmiş', () {
    test('ver, geri çek, yeniden ver: 3 olay sıralı, entries son karar', () {
      var s = _grant(ConsentSnapshot.empty, _crash, 'a', 1);
      s = _withdraw(s, _crash, 'a', 2);
      s = _grant(s, _crash, 'a', 3);
      expect(s.history(_crash, accountId: 'a').map((e) => e.source), [
        'g1',
        'w2',
        'g3',
      ]);
      expect(s.entries, hasLength(1));
      expect(s.entries.single.source, 'g3');
      expect(s.isGranted(_crash, accountId: 'a'), isTrue);
    });

    test(
      'olay metin ve kapsam sürümünü taşır; eski olay eski sürümünü korur',
      () {
        final old = ConsentEntry(
          purpose: _crash,
          granted: true,
          textVersion: 'crash-v0',
          scopeVersion: 1,
          decidedAt: _at(0),
          source: 'eski',
          accountId: 'a',
        );
        final s = ConsentSnapshot([
          old,
        ]).withGrant(_crash, at: _at(5), source: 'yeni', accountId: 'a');
        final h = s.history(_crash, accountId: 'a');
        expect(h.first.textVersion, 'crash-v0');
        expect(h.last.textVersion, _crash.textVersion);
        expect(h.last.scopeVersion, _crash.scopeVersion);
      },
    );
  });

  group('oturumsuz geri çekme tüm hesaplarda kapatır (Q4)', () {
    test('A ve B verili: oturumsuz geri çekme ikisini de kapatır', () {
      var s = _grant(ConsentSnapshot.empty, _crash, 'a', 1);
      s = _grant(s, _crash, 'b', 2);
      s = _withdraw(s, _crash, null, 3, source: 'signedout');
      expect(s.status(_crash, accountId: 'a'), ConsentStatus.withdrawn);
      expect(s.status(_crash, accountId: 'b'), ConsentStatus.withdrawn);
      expect(s.history(_crash, accountId: 'a').last.source, 'signedout');
      expect(s.history(_crash, accountId: 'b').last.source, 'signedout');
    });

    test(
      'yalnız verili hesaplar için olay eklenir; verili yoksa hesapsız kanıt',
      () {
        var s = _grant(ConsentSnapshot.empty, _crash, 'a', 1);
        s = _withdraw(s, _crash, 'a', 2);
        s = _withdraw(s, _crash, null, 3, source: 'kanit');
        expect(s.history(_crash, accountId: 'a'), hasLength(2));
        expect(s.history(_crash), hasLength(1), reason: 'hesapsız kanıt');
        expect(s.history(_crash).single.source, 'kanit');
      },
    );

    test('başka iznin kaydına dokunmaz', () {
      var s = _grant(ConsentSnapshot.empty, _crash, 'a', 1);
      s = _grant(s, ConsentPurpose.health, 'a', 2);
      s = _withdraw(s, _crash, null, 3);
      expect(s.isGranted(ConsentPurpose.health, accountId: 'a'), isTrue);
    });
  });

  group('boyut sınırı ve korunan olaylar (Q1, T11)', () {
    ConsentSnapshot cycles(
      ConsentSnapshot s,
      ConsentPurpose p,
      String account,
      int n, {
      int base = 0,
    }) {
      for (var i = 0; i < n; i++) {
        s = _grant(s, p, account, base + i * 2, source: '$account-g$i');
        s = _withdraw(s, p, account, base + i * 2 + 1, source: '$account-w$i');
      }
      return s;
    }

    test(
      '(a) çift başına 20 dolunca ilk verme, son verme, son geri çekme KALIR',
      () {
        final s = cycles(ConsentSnapshot.empty, _crash, 'a', 30);
        final h = s.history(_crash, accountId: 'a');
        expect(h, hasLength(ConsentSnapshot.maxPerPair + 3));
        final sources = h.map((e) => e.source).toList();
        expect(sources.first, 'a-g0', reason: 'ilk verme');
        expect(sources, contains('a-g29'), reason: 'son verme');
        expect(sources.last, 'a-w29', reason: 'son geri çekme');
        expect(
          sources,
          isNot(contains('a-w0')),
          reason: 'korunmayan eski düşer',
        );
        expect(sources, isNot(contains('a-g1')));
      },
    );

    test('(a2) son geri çekme verme sonrası olmasa da korunur', () {
      var s = _withdraw(ConsentSnapshot.empty, _crash, 'a', 0, source: 'W');
      for (var i = 1; i <= 40; i++) {
        s = _grant(s, _crash, 'a', i, source: 'g$i');
      }
      final sources = s
          .history(_crash, accountId: 'a')
          .map((e) => e.source)
          .toList();
      expect(sources, contains('W'), reason: 'tek ve son geri çekme');
      expect(sources, contains('g1'), reason: 'ilk verme');
      expect(sources, contains('g40'), reason: 'son verme');
      expect(sources, hasLength(ConsentSnapshot.maxPerPair + 3));
    });

    test(
      '(b) toplam 400 aşılınca korunmayanlar düşer, korunanlar her çiftte kalır',
      () {
        var s = ConsentSnapshot.empty;
        const accounts = ['a', 'b', 'c', 'd', 'e'];
        for (final p in ConsentPurpose.values) {
          for (final acct in accounts) {
            s = cycles(s, p, acct, 30);
          }
        }
        expect(s.log.length, ConsentSnapshot.maxTotal);
        for (final p in ConsentPurpose.values) {
          for (final acct in accounts) {
            final src = s
                .history(p, accountId: acct)
                .map((e) => e.source)
                .toList();
            expect(src.first, '$acct-g0', reason: '${p.code}/$acct ilk verme');
            expect(
              src,
              contains('$acct-g29'),
              reason: '${p.code}/$acct son verme',
            );
            expect(
              src.last,
              '$acct-w29',
              reason: '${p.code}/$acct son geri çekme',
            );
          }
        }
      },
    );

    test('(c) korunanlar yüzünden 400 aşılırsa korunan olay düşürülmez', () {
      var s = ConsentSnapshot.empty;
      for (var i = 0; i < 250; i++) {
        s = _grant(s, _crash, 'u$i', i * 2, source: 'g$i');
        s = _withdraw(s, _crash, 'u$i', i * 2 + 1, source: 'w$i');
      }
      expect(s.log.length, 500, reason: '2 korunan × 250 çift');
      expect(s.history(_crash, accountId: 'u0').map((e) => e.source), [
        'g0',
        'w0',
      ]);
    });
  });

  group('hesap silinince geçmiş silinir (Q1, T12)', () {
    test(
      'purgeAccount yalnız o hesabın TÜM olaylarını siler (korunanlar dahil)',
      () {
        var s = ConsentSnapshot.empty;
        for (var i = 0; i < 30; i++) {
          s = _grant(s, _crash, 'a', i * 2);
          s = _withdraw(s, _crash, 'a', i * 2 + 1);
        }
        s = _grant(s, _crash, 'b', 100);
        s = _withdraw(
          s,
          _crash,
          null,
          101,
          source: 'hesapsiz',
        ); // b'yi de kapatır
        final purged = s.purgeAccount('a');
        expect(purged.history(_crash, accountId: 'a'), isEmpty);
        expect(purged.status(_crash, accountId: 'a'), ConsentStatus.notAsked);
        expect(purged.history(_crash, accountId: 'b'), hasLength(2));
        expect(
          s.history(_crash, accountId: 'a'),
          isNotEmpty,
          reason: 'değişmez',
        );
      },
    );

    test('hesapsız kanıt ve başka hesaplar kalır', () {
      var s = _withdraw(
        ConsentSnapshot.empty,
        _crash,
        null,
        1,
        source: 'kanit',
      );
      s = _grant(s, _crash, 'a', 2);
      s = _grant(s, _crash, 'b', 3);
      final purged = s.purgeAccount('a');
      expect(purged.history(_crash), hasLength(1));
      expect(purged.isGranted(_crash, accountId: 'b'), isTrue);
    });
  });
}
