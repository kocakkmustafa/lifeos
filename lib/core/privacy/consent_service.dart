import 'dart:async';

import 'package:lifeos/core/privacy/consent_store.dart';
import 'package:lifeos/core/services/crash_reporting_runtime.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/domain/consent/consent.dart';

/// Sunucudaki rıza kaydı (`ai-gateway` PUT / DELETE). Çağrılar SIRAYLA
/// beklenir: sunucu PUT ile DELETE'in iç içe geçmesini sıralamaz
/// (`docs/AI_GATEWAY.md`); [ConsentService] bunu kuyrukla sağlar.
abstract interface class ConsentRemote {
  /// Kaydı [scope] ile yazar (`normal` içermeli). Hata `ConsentRemoteFailure`
  /// ya da herhangi bir istisna olarak yükselir.
  Future<void> put({
    required String consentVersion,
    required List<String> scope,
  });

  /// Kaydı siler (tekrar çağrılabilir).
  Future<void> delete();
}

/// Sunucu kapalı/yok: hiçbir şey gönderilmez, her çağrı başarısızdır.
class DisabledConsentRemote implements ConsentRemote {
  const DisabledConsentRemote();

  @override
  Future<void> put({
    required String consentVersion,
    required List<String> scope,
  }) => Future.error(const ConsentRemoteFailure('disabled'));

  @override
  Future<void> delete() => Future.error(const ConsentRemoteFailure('disabled'));
}

class ConsentRemoteFailure implements Exception {
  const ConsentRemoteFailure(this.code);
  final String code;
  @override
  String toString() => 'ConsentRemoteFailure($code)';
}

/// Bir iznin kapanması / açılması sonucu özelliklerin yapması gerekenler.
/// Çekirdek yalnız arayüzü bilir; özellik katmanı `lib/app/di`de takılır.
abstract interface class ConsentEffects {
  /// R3: Sentry'yi başlat / kapat (yerel bayrak + yürütücü).
  Future<void> setCrashReporting(bool enabled);

  /// R2 geri çekildi: sağlık platformu eşitlemesi kesilir (içe aktarılmış
  /// veriler silinmez; silme ayrı, kullanıcının kararıdır).
  Future<void> healthWithdrawn();

  /// R4 geri çekildi: açık dış erişim belirteçleri iptal edilir.
  Future<void> externalWithdrawn();
}

/// Çekirdeğin kendi etkileri: R3 bayrağı + Sentry yürütücüsü. Sağlık ve dış
/// erişim etkileri özellik katmanındadır; `lib/app/di`de geri çağrı olarak
/// takılır, takılmadıysa o etki yapılmaz.
class CoreConsentEffects implements ConsentEffects {
  const CoreConsentEffects({this.onHealthWithdrawn, this.onExternalWithdrawn});

  final Future<void> Function()? onHealthWithdrawn;
  final Future<void> Function()? onExternalWithdrawn;

  @override
  Future<void> setCrashReporting(bool enabled) async {
    await HiveService.writeCrashReportingEnabled(enabled);
    // Yerel kayıt zaten yazıldı (ConsentService); yürütücü onu izler.
    await CrashReportingRuntime.apply(enabled);
  }

  @override
  Future<void> healthWithdrawn() async => onHealthWithdrawn?.call();

  @override
  Future<void> externalWithdrawn() async => onExternalWithdrawn?.call();
}

class NoConsentEffects implements ConsentEffects {
  const NoConsentEffects();
  @override
  Future<void> setCrashReporting(bool enabled) async {}
  @override
  Future<void> healthWithdrawn() async {}
  @override
  Future<void> externalWithdrawn() async {}
}

enum ConsentOutcome {
  /// Yerel kayıt yazıldı ve (gerekiyorsa) sunucu eşleşti.
  done,

  /// Hesaba bağlı izin için oturum yok; HİÇBİR ŞEY değişmedi.
  signedOut,

  /// Yerel kayıt saklanamadı; HİÇBİR ŞEY değişmedi (izin açılmaz).
  storageFailed,

  /// Yerel karar kaydedildi ama sunucudaki kayıt eşleşmedi. Geri çekmede yerel
  /// kapı hemen kapanır; sunucu kaydı sonraki denemede silinir. Vermede
  /// sunucu kaydı gelene kadar yapay zekâ görevleri sunucuca reddedilir.
  serverPending,
}

class ConsentResult {
  const ConsentResult(this.outcome, this.snapshot);
  final ConsentOutcome outcome;
  final ConsentSnapshot snapshot;
  bool get changed =>
      outcome == ConsentOutcome.done || outcome == ConsentOutcome.serverPending;
}

/// Ver / geri çek / yeniden rıza ve sunucu eşlemesi. Saf Dart, Riverpod yok;
/// bağımlılıklar kurucudan gelir.
class ConsentService {
  ConsentService({
    required this.store,
    required this.remote,
    required this.effects,
    required this.accountId,
    required this.onSnapshot,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final ConsentStore store;
  final ConsentRemote remote;
  final ConsentEffects effects;

  /// Şu an oturum açmış hesap (yoksa null).
  final String? Function() accountId;

  /// Depo her değiştiğinde (ve açılışta) arayüz durumunu tazeler.
  final void Function(ConsentSnapshot) onSnapshot;
  final DateTime Function() _clock;

  Future<void> _tail = Future<void>.value();

  /// İşleri sıraya dizer: iki rıza işlemi (ve sunucu PUT/DELETE'leri) asla
  /// iç içe geçmez.
  Future<T> _serial<T>(Future<T> Function() job) {
    final done = Completer<T>();
    _tail = _tail.then((_) async {
      try {
        done.complete(await job());
      } catch (e, s) {
        done.completeError(e, s);
      }
    });
    return done.future;
  }

  ConsentSnapshot get snapshot => store.read();

  /// İzni ver. R1'de [aiScope]: `finance` / `relationships` seçimleri.
  Future<ConsentResult> grant(
    ConsentPurpose purpose, {
    required String source,
    Set<AiDataClass> aiScope = const {},
  }) => _serial(() => _decide(purpose, true, source, aiScope));

  /// İzni geri çek. Hesap yokken de çalışır (yerel kapı hemen kapanır).
  Future<ConsentResult> withdraw(
    ConsentPurpose purpose, {
    required String source,
  }) => _serial(() => _decide(purpose, false, source, const {}));

  Future<ConsentResult> _decide(
    ConsentPurpose purpose,
    bool grant,
    String source,
    Set<AiDataClass> aiScope,
  ) async {
    final account = accountId();
    final before = store.read();
    if (grant && purpose.accountBound && account == null) {
      return ConsentResult(ConsentOutcome.signedOut, before);
    }
    final at = _clock();
    final next = grant
        ? before.withGrant(
            purpose,
            at: at,
            source: source,
            accountId: account,
            aiScope: aiScope,
          )
        : before.withWithdrawal(
            purpose,
            at: at,
            source: source,
            accountId: account,
          );
    // Önce YEREL kayıt: kapı hemen doğru duruma gelir (geri çekmede ağ
    // beklenmez). Saklanamıyorsa hiçbir şey değişmez.
    if (!await store.write(next)) {
      return ConsentResult(ConsentOutcome.storageFailed, before);
    }
    onSnapshot(next);

    var serverOk = true;
    if (_needsServerSync(purpose, next, account)) {
      serverOk = await _syncServer(next, account, before: before);
    }
    await _runEffects(purpose, enabled: grant);
    return ConsentResult(
      serverOk ? ConsentOutcome.done : ConsentOutcome.serverPending,
      next,
    );
  }

  /// Sunucudaki yapay zekâ kaydını ilgilendiren değişiklik mi: R1 her zaman;
  /// R2 yalnız R1 açıkken (kapsamı değiştirir). R1 kapalıyken R2 değişimi
  /// sunucuya HİÇ gitmez.
  bool _needsServerSync(
    ConsentPurpose p,
    ConsentSnapshot next,
    String? account,
  ) =>
      p == ConsentPurpose.aiTransfer ||
      (p == ConsentPurpose.health &&
          next.isGranted(ConsentPurpose.aiTransfer, accountId: account));

  Future<void> _runEffects(
    ConsentPurpose purpose, {
    required bool enabled,
  }) async {
    try {
      switch (purpose) {
        case ConsentPurpose.crashReport:
          await effects.setCrashReporting(enabled);
        case ConsentPurpose.health:
          if (!enabled) await effects.healthWithdrawn();
        case ConsentPurpose.externalAccess:
          if (!enabled) await effects.externalWithdrawn();
        case ConsentPurpose.aiTransfer:
          break;
      }
    } catch (_) {
      // Etki hatası kararı geri almaz: yerel kapı zaten kapalı/açık yazıldı.
    }
  }

  /// Sunucudaki kaydı yerel karara eşitler: R1 etkinse PUT, değilse DELETE.
  /// `false`: eşleşmedi; hesap için bekleyen işaret kalıcı yazıldı.
  Future<bool> _syncServer(
    ConsentSnapshot snap,
    String? account, {
    ConsentSnapshot? before,
  }) async {
    if (account == null) {
      // Oturum yok (çıkış ya da süresi dolmuş): sunucu çağrısı yapılamaz. Önceki
      // kaydın hesabı varsa onun için işaret kalıcı yazılır; o hesap oturum
      // açınca [retryPending] sunucu kaydını yerel karara eşitler.
      final owner = before?.entry(ConsentPurpose.aiTransfer)?.accountId;
      if (owner == null) return true;
      await store.writePendingSync(owner);
      return false;
    }
    final scope = snap.serverScopeWire(accountId: account);
    try {
      if (scope.isEmpty) {
        await remote.delete();
      } else {
        await remote.put(
          consentVersion: ConsentPurpose.aiTransfer.textVersion,
          scope: scope,
        );
      }
      if (store.readPendingSync() == account) {
        await store.writePendingSync(null);
      }
      return true;
    } catch (_) {
      await store.writePendingSync(account);
      return false;
    }
  }

  /// Bekleyen sunucu eşlemesini dener (açılışta ve rıza ekranı açılırken).
  /// Yalnız işaretli hesapla oturum açıkken çalışır; yoksa ağ çağrısı YOK.
  Future<bool> retryPending() => _serial(() async {
    final pending = store.readPendingSync();
    final account = accountId();
    if (pending == null || account == null || pending != account) return true;
    return _syncServer(store.read(), account);
  });
}
