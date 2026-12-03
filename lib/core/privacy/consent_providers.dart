import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/privacy/consent_service.dart';
import 'package:lifeos/core/privacy/crash_reporting_gate.dart';
import 'package:lifeos/core/services/crash_reporting_runtime.dart';
import 'package:lifeos/core/privacy/consent_store.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/domain/consent/ai_task_consent.dart';
import 'package:lifeos/domain/consent/consent.dart';

final consentStoreProvider = Provider<ConsentStore>(
  (ref) => const SecureSettingsConsentStore(),
);

/// Arayüzün izlediği güncel izin kayıtları. Tek yazıcı [ConsentService]dir
/// (`onSnapshot`); başka kod bu durumu doğrudan değiştirmez.
final consentSnapshotProvider =
    NotifierProvider<ConsentSnapshotNotifier, ConsentSnapshot>(
      ConsentSnapshotNotifier.new,
    );

class ConsentSnapshotNotifier extends Notifier<ConsentSnapshot> {
  @override
  ConsentSnapshot build() {
    // Sahip değişimi (c127c4d): hesap değişince R2/R3 kapısı yeni hesaba göre
    // yeniden değerlendirilir; çökme raporu yürütücüsü (Sentry) de buna uyar.
    ref.listen<String?>(consentAccountIdProvider, (prev, next) {
      if (prev == next) return;
      unawaited(CrashReportingRuntime.apply(crashReportingAllowed()));
    });
    return ref.read(consentStoreProvider).read();
  }

  void replace(ConsentSnapshot next) => state = next;
}

/// Şu an oturum açmış hesabın kimliği (yoksa null).
final consentAccountIdProvider = Provider<String?>(
  (ref) => ref.watch(authUserProvider).asData?.value?.id,
);

/// Sunucu rıza kaydı. Varsayılan KAPALI; gerçek gerçekleştirme
/// `lib/app/di/consent_providers.dart`ta takılır.
final consentRemoteProvider = Provider<ConsentRemote>(
  (ref) => const DisabledConsentRemote(),
);

/// İzin sonuçları. Varsayılan yalnız çökme raporu etkisini yapar; sağlık ve
/// dış erişim etkileri `lib/app/di/consent_providers.dart`ta takılır.
final consentEffectsProvider = Provider<ConsentEffects>(
  (ref) => const CoreConsentEffects(),
);

final consentServiceProvider = Provider<ConsentService>((ref) {
  return ConsentService(
    store: ref.watch(consentStoreProvider),
    remote: ref.watch(consentRemoteProvider),
    effects: ref.watch(consentEffectsProvider),
    accountId: () => ref.read(consentAccountIdProvider),
    onSnapshot: (s) => ref.read(consentSnapshotProvider.notifier).replace(s),
  );
});

/// Bir yapay zekâ görevi açık mı, kapalıysa neden ve nasıl verilir.
/// [task] görevin tel adıdır (`AiTextTask.wire`).
final aiTaskAvailabilityProvider = Provider.family<AiTaskAvailability, String>((
  ref,
  task,
) {
  return aiTaskAvailability(
    ref.watch(consentSnapshotProvider),
    task,
    accountId: ref.watch(consentAccountIdProvider),
  );
});
