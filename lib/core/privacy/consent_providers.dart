import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/privacy/consent_service.dart';
import 'package:lifeos/core/privacy/crash_reporting_gate.dart';
import 'package:lifeos/core/services/crash_reporting_runtime.dart';
import 'package:lifeos/core/privacy/consent_store.dart';
import 'package:lifeos/core/privacy/pending_withdrawal.dart';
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
  ConsentSnapshot build() => ref.read(consentStoreProvider).read();

  void replace(ConsentSnapshot next) => state = next;
}

/// Açılışta bekleyen geri çekme bayrağı izinleri kapattıysa tek seferlik bilgi
/// durumu (YENİ-55). Arayüz okur, gösterince `acknowledge()` çağırır.
final pendingWithdrawalNoticeProvider =
    NotifierProvider<PendingWithdrawalNoticeNotifier, PendingWithdrawalNotice>(
      PendingWithdrawalNoticeNotifier.new,
    );

class PendingWithdrawalNoticeNotifier
    extends Notifier<PendingWithdrawalNotice> {
  @override
  PendingWithdrawalNotice build() => PendingWithdrawalFlag.notice;

  void acknowledge() {
    PendingWithdrawalFlag.acknowledgeNotice();
    state = PendingWithdrawalNotice.none;
  }
}

/// Şu an oturum açmış hesabın kimliği (yoksa null).
final consentAccountIdProvider = Provider<String?>(
  (ref) => ref.watch(authUserProvider).asData?.value?.id,
);

/// Sahip değişimi eşitleyicisi (karar c127c4d): oturumdaki hesap değişince
/// (çıkış, başka hesapla giriş, açılışta oturumun yüklenmesi) çökme raporu
/// yürütücüsü (Sentry, native işleyiciler) yeni sahibin R3 kaydına göre yeniden
/// uygulanır. Uygulama ömrünce canlıdır (otomatik yok edilmez) ve
/// `consentSnapshotProvider` yenilenmesinden etkilenmez; uygulama kökü
/// (`app.dart`) izleyerek canlı tutar (izleyicisiz sağlayıcıda dinleyici işlemez).
final crashOwnerSyncProvider = Provider<void>((ref) {
  ref.listen<String?>(consentAccountIdProvider, (previous, next) {
    if (previous == next) return;
    unawaited(CrashReportingRuntime.apply(crashReportingAllowed()));
  });
});

/// Sunucu rıza kaydı. Varsayılan KAPALI; gerçek gerçekleştirme
/// `lib/app/di/consent_providers.dart`ta takılır.
final consentRemoteProvider = Provider<ConsentRemote>(
  (ref) => const DisabledConsentRemote(),
);

/// Kararların sunucudaki kaydı. Varsayılan yok; gerçeği
/// `lib/app/di/consent_providers.dart`ta takılır.
final consentDecisionsProvider = Provider<ConsentDecisions?>((ref) => null);

/// İzin sonuçları. Varsayılan yalnız çökme raporu etkisini yapar; sağlık ve
/// dış erişim etkileri `lib/app/di/consent_providers.dart`ta takılır.
final consentEffectsProvider = Provider<ConsentEffects>(
  (ref) => const CoreConsentEffects(),
);

final consentServiceProvider = Provider<ConsentService>((ref) {
  final service = ConsentService(
    store: ref.watch(consentStoreProvider),
    remote: ref.watch(consentRemoteProvider),
    effects: ref.watch(consentEffectsProvider),
    decisions: ref.watch(consentDecisionsProvider),
    accountId: () => ref.read(consentAccountIdProvider),
    onSnapshot: (s) => ref.read(consentSnapshotProvider.notifier).replace(s),
  );
  ref.onDispose(service.dispose);
  return service;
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
