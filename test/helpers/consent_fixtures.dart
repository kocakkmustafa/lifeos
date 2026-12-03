import 'package:flutter_riverpod/misc.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/privacy/consent_store.dart';
import 'package:lifeos/domain/consent/consent.dart';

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
