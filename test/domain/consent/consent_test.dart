import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/consent/consent.dart';

final _t0 = DateTime.utc(2026, 12, 3, 9);
final _t1 = DateTime.utc(2026, 12, 4, 9);

/// Aynı izin için metni değişmiş (eski sürümlü) bir "verildi" kaydı.
ConsentEntry _stale(
  ConsentPurpose p, {
  String? accountId,
  Set<AiDataClass> aiScope = const {},
  bool oldScope = false,
}) => ConsentEntry(
  purpose: p,
  granted: true,
  textVersion: oldScope ? p.textVersion : '${p.textVersion}-eski',
  scopeVersion: oldScope ? p.scopeVersion - 1 : p.scopeVersion,
  decidedAt: _t0,
  source: 'test',
  accountId: accountId,
  aiScope: aiScope,
);

void main() {
  const acct = 'user-a';

  group('dört izin × (ver, geri çek, yeniden rıza)', () {
    for (final p in ConsentPurpose.values) {
      final account = p.accountBound ? acct : null;

      test(
        '${p.code} ver: yalnız o izin açılır, kayıt metin/zaman/ekran taşır',
        () {
          final s = ConsentSnapshot.empty.withGrant(
            p,
            at: _t0.add(const Duration(hours: 3)),
            source: 'settings.privacy',
            accountId: account,
          );
          expect(s.status(p, accountId: account), ConsentStatus.granted);
          for (final other in ConsentPurpose.values.where((o) => o != p)) {
            expect(
              s.status(other, accountId: account),
              ConsentStatus.notAsked,
              reason: '${p.code} verilince ${other.code} açılmamalı',
            );
          }
          final e = s.entry(p, accountId: account)!;
          expect(e.textVersion, p.textVersion);
          expect(e.scopeVersion, p.scopeVersion);
          expect(e.source, 'settings.privacy');
          expect(e.accountId, account);
          expect(e.decidedAt.isUtc, isTrue);
          expect(e.decidedAt, _t0.add(const Duration(hours: 3)));
        },
      );

      test('${p.code} geri çek: kapalı, kayıt kanıt olarak durur', () {
        final s = ConsentSnapshot.empty
            .withGrant(p, at: _t0, source: 'a', accountId: account)
            .withWithdrawal(p, at: _t1, source: 'b', accountId: account);
        expect(s.status(p, accountId: account), ConsentStatus.withdrawn);
        expect(s.isGranted(p, accountId: account), isFalse);
        expect(s.entry(p, accountId: account)!.granted, isFalse);
        expect(s.entry(p, accountId: account)!.decidedAt, _t1);
        expect(s.entry(p, accountId: account)!.source, 'b');
      });

      test('${p.code} hiç sorulmadan geri çek de kayıt yazar (kapalı)', () {
        final s = ConsentSnapshot.empty.withWithdrawal(
          p,
          at: _t0,
          source: 'a',
          accountId: account,
        );
        expect(s.status(p, accountId: account), ConsentStatus.withdrawn);
      });

      test(
        '${p.code} metin sürümü değişince yeniden rıza ister, kapalıdır',
        () {
          final s = ConsentSnapshot([_stale(p, accountId: account)]);
          expect(s.status(p, accountId: account), ConsentStatus.needsReconsent);
          expect(s.isGranted(p, accountId: account), isFalse);
          // Yeniden rıza: güncel sürüme yazılır, açılır.
          final again = s.withGrant(
            p,
            at: _t1,
            source: 'again',
            accountId: account,
          );
          expect(again.status(p, accountId: account), ConsentStatus.granted);
          expect(
            again.entry(p, accountId: account)!.textVersion,
            p.textVersion,
          );
          expect(again.entry(p, accountId: account)!.decidedAt, _t1);
        },
      );

      test('${p.code} kapsam sürümü değişince de yeniden rıza ister', () {
        final s = ConsentSnapshot([
          _stale(p, accountId: account, oldScope: true),
        ]);
        expect(s.status(p, accountId: account), ConsentStatus.needsReconsent);
      });

      test(
        '${p.code} geri çekilmiş iznin metni değişirse yeniden rıza sorulmaz',
        () {
          final old = ConsentEntry(
            purpose: p,
            granted: false,
            textVersion: 'eski',
            scopeVersion: p.scopeVersion,
            decidedAt: _t0,
            source: 'x',
            accountId: account,
          );
          expect(
            ConsentSnapshot([old]).status(p, accountId: account),
            ConsentStatus.withdrawn,
          );
        },
      );
    }
  });

  group('hesap bağı', () {
    test(
      'her izin verildiği hesabındır (c127c4d); yalnız R2 hesapsız da verilir (L2-173)',
      () {
        var s = ConsentSnapshot.empty;
        for (final p in ConsentPurpose.values) {
          expect(p.accountBound, p != ConsentPurpose.health, reason: p.code);
          s = s.withGrant(p, at: _t0, source: 'x', accountId: acct);
        }
        for (final p in ConsentPurpose.values) {
          expect(
            s.status(p, accountId: acct),
            ConsentStatus.granted,
            reason: p.code,
          );
          // Yeni sahip: kapı kapalı; bu hesap için hiç sorulmadı (A'nın kaydı
          // B'yi etkilemez, LIFE-224).
          expect(
            s.status(p, accountId: 'user-b'),
            ConsentStatus.notAsked,
            reason: p.code,
          );
          expect(s.isGranted(p, accountId: 'user-b'), isFalse, reason: p.code);
          // Hesapsız (çıkış yapılmış): kapalı.
          expect(
            s.status(p),
            p.accountBound
                ? ConsentStatus.otherAccount
                : ConsentStatus.notAsked,
            reason: p.code,
          );
          expect(s.isGranted(p), isFalse, reason: p.code);
        }
      },
    );

    test('kayıtlar silinmez: eski sahip dönünce R2/R3 yeniden geçerli', () {
      final s = ConsentSnapshot.empty
          .withGrant(
            ConsentPurpose.health,
            at: _t0,
            source: 'x',
            accountId: acct,
          )
          .withGrant(
            ConsentPurpose.crashReport,
            at: _t0,
            source: 'x',
            accountId: acct,
          );
      expect(s.isGranted(ConsentPurpose.health, accountId: 'user-b'), isFalse);
      expect(
        s.entry(ConsentPurpose.health, accountId: acct)!.granted,
        isTrue,
        reason: 'silinmedi',
      );
      expect(s.isGranted(ConsentPurpose.health, accountId: acct), isTrue);
      expect(s.isGranted(ConsentPurpose.crashReport, accountId: acct), isTrue);
    });

    test(
      'hesaba bağlı kayıtta hesap yoksa ve sorguda da hesap yoksa AÇIK sayılmaz',
      () {
        final s = ConsentSnapshot([
          ConsentEntry(
            purpose: ConsentPurpose.aiTransfer,
            granted: true,
            textVersion: ConsentPurpose.aiTransfer.textVersion,
            scopeVersion: ConsentPurpose.aiTransfer.scopeVersion,
            decidedAt: _t0,
            source: 'x',
          ),
        ]);
        expect(s.status(ConsentPurpose.aiTransfer), ConsentStatus.otherAccount);
        expect(s.isGranted(ConsentPurpose.aiTransfer), isFalse);
        expect(
          s.isGranted(ConsentPurpose.aiTransfer, accountId: 'user-a'),
          isFalse,
        );
      },
    );

    test('B hesabı verince A hesabının kaydı EZİLMEZ (LIFE-224, T2)', () {
      final s = ConsentSnapshot.empty
          .withGrant(
            ConsentPurpose.aiTransfer,
            at: _t0,
            source: 'x',
            accountId: acct,
          )
          .withGrant(
            ConsentPurpose.aiTransfer,
            at: _t1,
            source: 'y',
            accountId: 'user-b',
          );
      expect(
        s.isGranted(ConsentPurpose.aiTransfer, accountId: 'user-b'),
        isTrue,
      );
      // A dönünce kendi kaydı geçerli (A→B→A).
      expect(s.isGranted(ConsentPurpose.aiTransfer, accountId: acct), isTrue);
      expect(
        s.history(ConsentPurpose.aiTransfer, accountId: acct),
        hasLength(1),
      );
      expect(
        s.history(ConsentPurpose.aiTransfer, accountId: 'user-b'),
        hasLength(1),
      );
    });
  });

  group('sunucu kapsamı (R1 + R6 + seçimler)', () {
    ConsentSnapshot r1({Set<AiDataClass> scope = const {}}) =>
        ConsentSnapshot.empty.withGrant(
          ConsentPurpose.aiTransfer,
          at: _t0,
          source: 'x',
          accountId: acct,
          aiScope: scope,
        );

    test('R1 kapalıysa kapsam boş (R6 tek başına hiçbir şey açmaz)', () {
      final s = ConsentSnapshot.empty.withGrant(
        ConsentPurpose.aiHealth,
        at: _t0,
        source: 'x',
      );
      expect(s.effectiveAiScope(accountId: acct), isEmpty);
      expect(s.serverScopeWire(accountId: acct), isEmpty);
    });

    test('L2-173: R2 yapay zekâya hiçbir şey açmaz; eski R2 ne R2 ne R6 '
        'sayılır', () {
      final typed = r1().withGrant(
        ConsentPurpose.health,
        at: _t0,
        source: 'x',
        accountId: acct,
      );
      expect(typed.serverScopeWire(accountId: acct), ['normal']);
      final old = ConsentSnapshot([
        ...r1().log,
        ConsentEntry(
          purpose: ConsentPurpose.health,
          granted: true,
          textVersion: 'health-v1',
          scopeVersion: 1,
          decidedAt: _t0,
          source: 'x',
          accountId: acct,
        ),
      ]);
      expect(old.serverScopeWire(accountId: acct), ['normal']);
      expect(
        old.status(ConsentPurpose.health, accountId: acct),
        ConsentStatus.needsReconsent,
      );
      expect(
        old.status(ConsentPurpose.aiHealth, accountId: acct),
        ConsentStatus.notAsked,
      );
    });

    test('yalnız R1: yalnız normal', () {
      expect(r1().serverScopeWire(accountId: acct), ['normal']);
    });

    test('R1 + finans seçimi + ilişki seçimi, sunucu sırasıyla', () {
      final s = r1(scope: {AiDataClass.relationships, AiDataClass.finance});
      expect(s.serverScopeWire(accountId: acct), [
        'normal',
        'finance',
        'relationships',
      ]);
    });

    test('sağlık yalnız R1 ve R6 birlikte verilince kapsama girer', () {
      final s = r1().withGrant(
        ConsentPurpose.aiHealth,
        at: _t0,
        source: 'x',
        accountId: acct,
      );
      expect(s.serverScopeWire(accountId: acct), ['normal', 'health']);
    });

    test('R6 geri çekilince sağlık kapsamdan düşer, R1 sürer', () {
      final s = r1(scope: {AiDataClass.finance})
          .withGrant(
            ConsentPurpose.aiHealth,
            at: _t0,
            source: 'x',
            accountId: acct,
          )
          .withWithdrawal(
            ConsentPurpose.aiHealth,
            at: _t1,
            source: 'y',
            accountId: acct,
          );
      expect(s.serverScopeWire(accountId: acct), ['normal', 'finance']);
    });

    test(
      'R1 aiScope yalnız finance/relationships kabul eder; health/normal yok sayılır',
      () {
        final s = r1(scope: {AiDataClass.health, AiDataClass.normal});
        expect(
          s.entry(ConsentPurpose.aiTransfer, accountId: acct)!.aiScope,
          isEmpty,
        );
        expect(s.serverScopeWire(accountId: acct), ['normal']);
      },
    );

    test('R1 dışındaki izinler aiScope taşımaz', () {
      final s = ConsentSnapshot.empty.withGrant(
        ConsentPurpose.aiHealth,
        at: _t0,
        source: 'x',
        aiScope: {AiDataClass.finance},
      );
      expect(s.entry(ConsentPurpose.aiHealth)!.aiScope, isEmpty);
    });
    // (hesapsız kayıt: entry(health) null hesaba bakar)

    test('R1 metni değişince kapsam boşalır (yeniden rıza)', () {
      final s = ConsentSnapshot([
        _stale(ConsentPurpose.aiTransfer, accountId: acct),
      ]);
      expect(s.serverScopeWire(accountId: acct), isEmpty);
    });
  });

  group('L2-173: hesapsız kişinin R2 kaydı', () {
    ConsentSnapshot guest() => ConsentSnapshot.empty.withGrant(
      ConsentPurpose.health,
      at: _t0,
      source: 'x',
    );

    test('yalnız onun için geçer; platform okumasını açmaz', () {
      final s = guest();
      expect(s.isGranted(ConsentPurpose.health), isTrue);
      expect(
        s.status(ConsentPurpose.health, accountId: acct),
        ConsentStatus.notAsked,
      );
      expect(s.healthPlatformGranted(null), isFalse);
      expect(s.healthPlatformGranted(acct), isFalse);
    });

    test('hesapsız geri çekme onun kaydını kapatır, hesabınkine dokunmaz', () {
      final s = guest()
          .withGrant(
            ConsentPurpose.health,
            at: _t0,
            source: 'x',
            accountId: acct,
          )
          .withWithdrawal(ConsentPurpose.health, at: _t1, source: 'y');
      expect(s.isGranted(ConsentPurpose.health), isFalse);
      expect(s.isGranted(ConsentPurpose.health, accountId: acct), isTrue);
      expect(s.healthPlatformGranted(acct), isTrue);
    });

    test('hesabın geri çekmesi hesapsız kaydı kapatmaz', () {
      final s = guest()
          .withGrant(
            ConsentPurpose.health,
            at: _t0,
            source: 'x',
            accountId: acct,
          )
          .withWithdrawal(
            ConsentPurpose.health,
            at: _t1,
            source: 'y',
            accountId: acct,
          );
      expect(s.isGranted(ConsentPurpose.health), isTrue);
      expect(s.isGranted(ConsentPurpose.health, accountId: acct), isFalse);
    });
  });

  test('anlık görüntü eşitliği (günlük sırası) ve entries sırası', () {
    final a = ConsentSnapshot.empty
        .withGrant(ConsentPurpose.crashReport, at: _t0, source: 'x')
        .withGrant(
          ConsentPurpose.health,
          at: _t0,
          source: 'x',
          accountId: acct,
        );
    final b = ConsentSnapshot.empty
        .withGrant(ConsentPurpose.crashReport, at: _t0, source: 'x')
        .withGrant(
          ConsentPurpose.health,
          at: _t0,
          source: 'x',
          accountId: acct,
        );
    final reversed = ConsentSnapshot.empty
        .withGrant(ConsentPurpose.health, at: _t0, source: 'x', accountId: acct)
        .withGrant(ConsentPurpose.crashReport, at: _t0, source: 'x');
    expect(a, b);
    expect(a.hashCode, b.hashCode);
    expect(a, isNot(reversed), reason: 'günlük eklenme sırasını taşır');
    expect(a.entries.map((e) => e.purpose), [
      ConsentPurpose.health,
      ConsentPurpose.crashReport,
    ]);
  });
}
