import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/domain/consent/ai_task_consent.dart';
import 'package:lifeos/domain/consent/consent.dart';

final _t = DateTime.utc(2026, 12, 3, 9);
const _acct = 'user-a';

ConsentSnapshot _with({
  bool r1 = false,
  Set<AiDataClass> scope = const {},
  bool r2 = false,
}) {
  var s = ConsentSnapshot.empty;
  if (r1) {
    s = s.withGrant(
      ConsentPurpose.aiTransfer,
      at: _t,
      source: 'x',
      accountId: _acct,
      aiScope: scope,
    );
  }
  if (r2) {
    s = s.withGrant(
      ConsentPurpose.aiHealth,
      at: _t,
      source: 'x',
      accountId: _acct,
    );
  }
  return s;
}

AiTaskAvailability _a(ConsentSnapshot s, String task) =>
    aiTaskAvailability(s, task, accountId: _acct);

void main() {
  const extraction = [
    'journal_extract',
    'metrics_extract',
    'narrative_extract',
  ];

  test('hiç izin yokken her görev kapalı ve neden R1', () {
    for (final t in aiTaskFloor.keys) {
      final a = _a(ConsentSnapshot.empty, t);
      expect(a.available, isFalse, reason: t);
      expect(a.missing, contains(ConsentRequirement.aiTransfer), reason: t);
    }
  });

  test('yalnız R1: sohbet (ask) açık, üç çıkarım görevi kapalı', () {
    final s = _with(r1: true);
    expect(_a(s, 'ask').available, isTrue);
    for (final t in extraction) {
      final a = _a(s, t);
      expect(a.available, isFalse, reason: t);
      expect(a.missing, {
        ConsentRequirement.health,
        ConsentRequirement.finance,
      });
      expect(a.needsHealthAndFinance, isTrue);
    }
  });

  test(
    'R1 + yalnız sağlık (R6): iki çıkarım görevi de kapalı, eksik yalnız finans',
    () {
      final s = _with(r1: true, r2: true);
      for (final t in ['journal_extract', 'metrics_extract']) {
        final a = _a(s, t);
        expect(a.available, isFalse, reason: t);
        expect(a.missing, {ConsentRequirement.finance});
        expect(a.purposesToGrant, {ConsentPurpose.aiTransfer});
        expect(a.needsHealthAndFinance, isTrue);
      }
    },
  );

  test(
    'R1 + yalnız finans seçimi: kapalı, eksik yalnız sağlık, verilecek izin R6',
    () {
      final s = _with(r1: true, scope: {AiDataClass.finance});
      final a = _a(s, 'journal_extract');
      expect(a.available, isFalse);
      expect(a.missing, {ConsentRequirement.health});
      expect(a.purposesToGrant, {ConsentPurpose.aiHealth});
    },
  );

  test('yalnız R6 (R1 yok): çıkarım kapalı, eksik R1 ve finans', () {
    final s = _with(r2: true);
    final a = _a(s, 'metrics_extract');
    expect(a.missing, {
      ConsentRequirement.aiTransfer,
      ConsentRequirement.finance,
    });
    expect(a.purposesToGrant, {ConsentPurpose.aiTransfer});
  });

  test('R1 + finans + R6: üç çıkarım görevi ve ask açık', () {
    final s = _with(r1: true, scope: {AiDataClass.finance}, r2: true);
    for (final t in aiTaskFloor.keys) {
      expect(_a(s, t).available, isTrue, reason: t);
      expect(_a(s, t).missing, isEmpty, reason: t);
    }
  });

  test('R6 geri çekilince çıkarım kapanır, ask açık kalır', () {
    final s = _with(r1: true, scope: {AiDataClass.finance}, r2: true)
        .withWithdrawal(
          ConsentPurpose.aiHealth,
          at: _t,
          source: 'y',
          accountId: _acct,
        );
    expect(_a(s, 'journal_extract').missing, {ConsentRequirement.health});
    expect(_a(s, 'ask').available, isTrue);
  });

  test('R1 metni eskiyse (yeniden rıza) her görev kapalı', () {
    final s = ConsentSnapshot([
      ConsentEntry(
        purpose: ConsentPurpose.aiTransfer,
        granted: true,
        textVersion: 'ai-text-v1',
        scopeVersion: 1,
        decidedAt: _t,
        source: 'x',
        accountId: _acct,
      ),
    ]);
    for (final t in aiTaskFloor.keys) {
      expect(_a(s, t).missing, contains(ConsentRequirement.aiTransfer));
    }
  });

  test('başka hesabın R1 kaydı bu hesapta görevi açmaz', () {
    final s = _with(r1: true);
    expect(
      aiTaskAvailability(s, 'ask', accountId: 'user-b').available,
      isFalse,
    );
    expect(aiTaskAvailability(s, 'ask').available, isFalse);
  });

  test('bilinmeyen görev kapalı-başarısız', () {
    final a = _a(
      _with(r1: true, scope: {AiDataClass.finance}, r2: true),
      'yeni',
    );
    expect(a.known, isFalse);
    expect(a.available, isFalse);
  });
}
