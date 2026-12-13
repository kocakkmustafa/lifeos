import 'package:flutter_riverpod/misc.dart';
import 'package:flutter_test/flutter_test.dart' show addTearDown;
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/privacy/consent_store.dart';
import 'package:lifeos/core/privacy/pending_withdrawal.dart';
import 'package:lifeos/domain/consent/consent.dart';

/// "Yeni süreç" benzetimi (LIFE-225): gerçek depodaki süreç içi geri çekme
/// örtüsü, yazım dikişi ve bayrak önbelleği sıfırlanır; disk ve kalıcı bayrak
/// (SharedPreferences) olduğu gibi kalır. Gerçek depoyu kullanan her testin
/// `setUp`ında ve `tearDown`ında çağrılır (statik durum testler arası sızmasın).
void resetConsentProcessState() {
  SecureSettingsConsentStore.debugReset();
  PendingWithdrawalFlag.debugReset();
}

/// Eşzamanlı kapıların (`ConsentLocal`: Sentry kancaları, açılış) göreceği
/// hesap. R3 hesaba bağlıdır (sahip değişimi kararı c127c4d): test, kaydın
/// ait olduğu hesabı burada "oturumdaki hesap" yapar; test sonunda geri alınır.
void useConsentOwner([String? id = 'fixture-user']) {
  final previous = ConsentLocal.ownerId;
  ConsentLocal.ownerId = () => id;
  addTearDown(() => ConsentLocal.ownerId = previous);
}

final _fixtureTime = DateTime.utc(2026, 12, 3, 9);

/// Verilmiş izinlerle bir kayıt görüntüsü. [accountId] hesaba bağlı izinler
/// (R1, R4) için kullanılır; R1 seçimleri [aiScope].
ConsentSnapshot consentFixture({
  Set<ConsentPurpose> granted = const {},
  String? accountId = 'fixture-user',
  Set<AiDataClass> aiScope = const {},
}) {
  var s = ConsentSnapshot.empty;
  for (final p in granted) {
    s = s.withGrant(
      p,
      at: _fixtureTime,
      source: 'test.fixture',
      accountId: p.accountBound ? accountId : null,
      aiScope: p == ConsentPurpose.aiTransfer ? aiScope : const {},
    );
  }
  return s;
}

/// Bir [ProviderContainer] / [ProviderScope] için: verilen izinler kayıtlı,
/// oturumdaki hesap [accountId]. Varsayılan hiçbir izin yok (kapalı-başarısız).
List<Override> consentOverrides({
  Set<ConsentPurpose> granted = const {},
  String? accountId = 'fixture-user',
  Set<AiDataClass> aiScope = const {},
  InMemoryConsentStore? store,
}) => [
  consentStoreProvider.overrideWithValue(
    store ??
        InMemoryConsentStore(
          initial: consentFixture(
            granted: granted,
            accountId: accountId,
            aiScope: aiScope,
          ),
        ),
  ),
  consentAccountIdProvider.overrideWithValue(accountId),
];
