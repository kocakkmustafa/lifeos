import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart' show visibleForTesting;

import 'package:lifeos/core/privacy/consent_process_memory.dart';
import 'package:lifeos/core/privacy/consent_queue.dart';
import 'package:lifeos/core/privacy/consent_store.dart';
import 'package:lifeos/core/privacy/crash_reporting_gate.dart';
import 'package:lifeos/core/privacy/health_consent_report.dart';
import 'package:lifeos/core/privacy/pending_purge.dart';
import 'package:lifeos/core/privacy/pending_withdrawal.dart';
import 'package:lifeos/core/services/crash_reporting_runtime.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/domain/consent/consent.dart';

/// Sunucudaki rıza kaydı (`ai-gateway` PUT / DELETE). Çağrılar SIRAYLA
/// beklenir: sunucu PUT ile DELETE'in iç içe geçmesini sıralamaz
/// (`docs/AI_GATEWAY.md`); [ConsentService] bunu kuyrukla sağlar.
///
/// [account] çağrının hangi hesap için yapıldığıdır; oturum o arada başka
/// hesaba geçtiyse çağrı yapılmaz (A'nın kapsamı B'nin kaydına yazılmaz).
abstract interface class ConsentRemote {
  /// Kaydı [scope] ile yazar (`normal` içermeli). Hata `ConsentRemoteFailure`
  /// ya da herhangi bir istisna olarak yükselir.
  Future<void> put({
    required String consentVersion,
    required List<String> scope,
    required String account,
  });

  /// Kaydı siler (tekrar çağrılabilir).
  Future<void> delete({required String account});
}

/// Hesabın kararlarının (izin, metin sürümü, zaman) sunucudaki kaydı: her izin
/// için, içeriksiz. Aynı kararı yeniden göndermek sunucuda bir şey değiştirmez.
abstract interface class ConsentDecisions {
  Future<void> record(
    List<Map<String, Object>> decisions, {
    required String account,
  });
}

/// Sunucu kapalı/yok: hiçbir şey gönderilmez, her çağrı başarısızdır.
class DisabledConsentRemote implements ConsentRemote {
  const DisabledConsentRemote();

  @override
  Future<void> put({
    required String consentVersion,
    required List<String> scope,
    required String account,
  }) => Future.error(const ConsentRemoteFailure('disabled'));

  @override
  Future<void> delete({required String account}) =>
      Future.error(const ConsentRemoteFailure('disabled'));
}

class ConsentRemoteFailure implements Exception {
  const ConsentRemoteFailure(this.code);
  final String code;
  @override
  String toString() => 'ConsentRemoteFailure($code)';
}

/// İstek gönderildi ama yanıtı görülmedi (zaman aşımı, kopan bağlantı): sunucu
/// onu SONRADAN işleyebilir.
class ConsentRemoteOutcomeUnknown extends ConsentRemoteFailure {
  const ConsentRemoteOutcomeUnknown() : super('outcome_unknown');
}

/// Bir iznin kapanması / açılması sonucu özelliklerin yapması gerekenler.
/// Çekirdek yalnız arayüzü bilir; özellik katmanı `lib/app/di`de takılır.
abstract interface class ConsentEffects {
  /// R3: Sentry'yi başlat / kapat (yerel bayrak + yürütücü).
  Future<void> setCrashReporting(bool enabled);

  /// R2 geri çekildi: sağlık platformu eşitlemesi kesilir (içe aktarılmış
  /// veriler silinmez; silme ayrı, kullanıcının kararıdır).
  Future<void> healthWithdrawn();

  /// R4 geri çekildi: açık dış erişim belirteçleri iptal edilir. Sunucuya
  /// gidebildiği için YAVAŞ olabilir; diğer kararları bekletmez.
  Future<void> externalWithdrawn();
}

/// Çekirdeğin kendi etkileri: R3 bayrağı + Sentry yürütücüsü. Sağlık ve dış
/// erişim etkileri özellik katmanındadır; `lib/app/di`de geri çağrı olarak
/// takılır, takılmadıysa o etki yapılmaz.
class CoreConsentEffects implements ConsentEffects {
  const CoreConsentEffects({
    this.onHealthWithdrawn,
    this.onExternalWithdrawn,
    @visibleForTesting this.writeFlag,
  });

  final Future<void> Function()? onHealthWithdrawn;
  final Future<void> Function()? onExternalWithdrawn;

  /// Yalnız testler: bayrak yazımı hatasını simüle etmek için. Üretimde null
  /// (`HiveService.writeCrashReportingEnabled`).
  final Future<void> Function(bool)? writeFlag;

  @override
  Future<void> setCrashReporting(bool enabled) async {
    try {
      // Bayrak cihaz genelidir, izin hesabındır: başka hesabın KAYITLI izni
      // sürüyorsa bayrak kalır (bu hesabın kapısı kendi kaydıyla kapalıdır).
      final keep =
          !enabled &&
          HiveService.readCrashReportingEnabled() &&
          ConsentLocal.crashConsentedElsewhere();
      await (writeFlag ?? HiveService.writeCrashReportingEnabled)(
        enabled || keep,
      );
    } finally {
      // Bayrak yazımı atsa bile yürütücü (yerel kayıt zaten yazıldı) çağrılır:
      // kapatırken native işleyici açık KALMAZ.
      // `enabled` değil, çağrı ANINDAKİ kapı uygulanır: verme saklanırken
      // oturum A→B/çıkışa döndüyse Sentry yeni sahipte açık kalmaz (Codex P1).
      // `enabled &&`: kapatma isteği (bayrak/kayıt yazımı atsa bile) her
      // koşulda kapatır; yalnız AÇMA güncel sahibe bağlanır.
      await CrashReportingRuntime.apply(enabled && crashReportingAllowed());
    }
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

  /// VERME kaydı saklanamadı; HİÇBİR ŞEY değişmedi (izin açılmaz).
  storageFailed,

  /// Yerel karar kaydedildi ama sunucudaki kayıt eşleşmedi. Geri çekmede yerel
  /// kapı hemen kapanır; sunucu kaydı sonraki denemede eşitlenir. Vermede
  /// sunucu kaydı gelene kadar yapay zekâ görevleri sunucuca reddedilir.
  serverPending,

  /// GERİ ÇEKME kaydı saklanamadı ama izin bellekte kapatıldı, etkiler ve
  /// sunucu eşlemesi denendi. Yeniden açılışta içeriksiz bayrak (LIFE-225)
  /// verili izinleri kapalı tutar; bayrak da yazılamadıysa (disk dolu) kayıt
  /// eski haliyle görünebilir. Her iki durumda kullanıcıya söylenmeli.
  withdrawnUnsaved,
}

class ConsentResult {
  const ConsentResult(this.outcome, this.snapshot);
  final ConsentOutcome outcome;
  final ConsentSnapshot snapshot;
  bool get changed =>
      outcome == ConsentOutcome.done ||
      outcome == ConsentOutcome.serverPending ||
      outcome == ConsentOutcome.withdrawnUnsaved;
}

class _Local {
  const _Local(this.before, this.next, {required this.saved});
  final ConsentSnapshot before, next;
  final bool saved;
}

/// Ver / geri çek / yeniden rıza ve sunucu eşlemesi. Saf Dart, Riverpod yok;
/// bağımlılıklar kurucudan gelir.
///
/// İki AYRI kuyruk (süreç genelinde, servis yeniden kurulsa da sıfırlanmaz):
///  * yerel kuyruk: kayıt yazımı + etkiler. Kısa sürer; geri çekme sunucuyu
///    ASLA beklemez (yerel kapı hemen kapanır).
///  * sunucu kuyruğu: PUT / DELETE sırayla; çalışırken GÜNCEL kaydı okur.
class ConsentService {
  ConsentService({
    required this.store,
    required this.remote,
    required this.effects,
    required this.accountId,
    required this.onSnapshot,
    this.decisions,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final ConsentStore store;
  final ConsentRemote remote;
  final ConsentEffects effects;

  /// `null`: bu yapıda karar kaydı gönderilmez (testler, sunucusuz yapı).
  final ConsentDecisions? decisions;

  /// Şu an oturum açmış hesap (yoksa null).
  final String? Function() accountId;

  /// Depo her değiştiğinde arayüz durumunu tazeler.
  final void Function(ConsentSnapshot) onSnapshot;
  final DateTime Function() _clock;

  /// Yalnız testler: kuyrukları sıfırlar. Kuyruk süreç geneli olduğundan,
  /// bittiği (kapanmış) bir `testWidgets` bölgesinde tamamlanmış gelecek bir
  /// sonraki testin bölgesinde ilerlemez; widget testleri her testte sıfırlar.
  @visibleForTesting
  static void debugResetQueues() {
    ConsentQueue.records.reset();
    ConsentQueue.server.reset();
    ConsentQueue.synced.reset();
    ConsentProcessMemory.clear();
  }

  /// İz saklanamazsa bellekte "belirsiz" kalır: depodaki eski iz "eşit"
  /// saydırmaz.
  Future<bool> _mark(String account, String value, int generation) async {
    var ok = false;
    try {
      ok = await store.writeSyncedScope(account, value);
    } catch (_) {
      // Atan yazım "saklanamadı"dır.
    }
    if (ok) {
      ConsentProcessMemory.markSaved(account);
    } else {
      ConsentProcessMemory.markUnsaved(
        account,
        late: value == _unanswered || _settling(value) != null,
        generation: generation,
      );
    }
    return ok;
  }

  /// Güncel kayıt: geri çekme kararı depoya YAZILAMADIYSA, depo bellekteki
  /// (kapalı) hâli verir (örtü, LIFE-225). Sonraki kararlar ve sunucu eşlemesi
  /// diskteki eski "verildi" kaydını değil bunu esas alır; yoksa başka bir izin
  /// değişikliği kapıyı kullanıcı eylemi olmadan yeniden açardı. Tek kaynak
  /// depodur: Sentry kapıları ve arayüz de aynı kapalı kararı görür.
  ConsentSnapshot _current() => store.read();

  /// [account] için son doğrulanan sunucu kapsamı. Kayıt hiç yoksa ama bu
  /// hesabın yerelde bir R1 kararı varsa durum BELİRSİZDİR (`?`): eşitleme
  /// haritası bozuk/okunamıyorsa geri çekme DELETE'siz "eşit" sayılmaz.
  String _confirmed(String account, ConsentSnapshot snap) {
    if (ConsentProcessMemory.isUnsaved(account)) return _unknown;
    final raw = store.readSyncedScope(account);
    if (raw != null) {
      final key = _settling(raw)?.$2 ?? raw;
      // A scope the server took for another text is no consent there today:
      // unknown, so it is sent again (or taken back).
      return key.isEmpty || key.startsWith('?') || key.startsWith(_textMark)
          ? key
          : _unknown;
    }
    return snap.entry(ConsentPurpose.aiTransfer, accountId: account) != null
        ? _unknown
        : '';
  }

  /// The server keeps a scope for one exact text, so the note says which.
  static final _textMark = '${ConsentPurpose.aiTransfer.textVersion}/';

  /// What is noted once the server has [scope]; empty: no consent there.
  static String _scopeKey(List<String> scope) =>
      scope.isEmpty ? '' : '$_textMark${scope.join(',')}';

  /// Eşitleme işaretleri (kapsam listesi olmayan değerler).
  static const _unknown = '?';

  /// Son isteğin yanıtı hiç görülmedi: sunucu onu SONRADAN işleyebilir.
  static const _unanswered = '?late';

  /// Yanıtsız bir istekten sonra yapılan eşitleme `~<ms>:<kapsam>` olarak
  /// yazılır: eşit sayılır, ama [_lateWindow] geçince bir kez daha gönderilir.
  /// Yoksa geç işlenen eski DELETE yeni izni, geç işlenen eski PUT geri
  /// çekmeyi sunucuda sessizce ezerdi (sunucu sırayı düzeltemez).
  static const _lateWindow = Duration(minutes: 10);

  static (int, String)? _settling(String raw) {
    final colon = raw.indexOf(':');
    if (!raw.startsWith('~') || colon < 0) return null;
    final ms = int.tryParse(raw.substring(1, colon));
    return ms == null ? null : (ms, raw.substring(colon + 1));
  }

  bool _resendDue(String account) {
    final s = _settling(store.readSyncedScope(account) ?? '');
    if (s == null) return false;
    final age = _clock().millisecondsSinceEpoch - s.$1;
    // Negatif: saat geri alınmış; bekleme ölçülemez, hemen gönderilir.
    return age < 0 || age >= _lateWindow.inMilliseconds;
  }

  static Future<T> _local<T>(Future<T> Function() job) =>
      ConsentQueue.records.run(job);

  static Future<T> _server<T>(Future<T> Function() job) =>
      ConsentQueue.server.run(job);

  ConsentSnapshot get snapshot => _current();

  /// İzni ver. R1'de [aiScope]: `finance` / `relationships` seçimleri.
  /// [addToScope]: R1 zaten açıksa seçim kayıttakine EKLENİR (sıra gelince
  /// okunur; art arda iki dokunuş birbirini ezmez).
  /// [reportLater]: answers as soon as the decision stands on the device; the
  /// server learns of it afterwards. Not for R1 and R6, whose answer says
  /// whether the server agreed.
  Future<ConsentResult> grant(
    ConsentPurpose purpose, {
    required String source,
    Set<AiDataClass> aiScope = const {},
    bool addToScope = false,
    bool reportLater = false,
  }) async => (await _decide(
    purpose,
    true,
    source,
    (open) => addToScope ? {...?open, ...aiScope} : aiScope,
    reportLater: reportLater,
  ))!;

  /// AÇIK R1 izninde tek bir sınıfı seçer / bırakır. Sıra gelince kayıttaki
  /// kapsamdan türetilir. `null`: R1 artık açık değil (ör. hemen önce geri
  /// çekildi); hiçbir şey değişmedi, kapsam dokunuşu izni yeniden AÇMAZ.
  Future<ConsentResult?> setAiScope(
    AiDataClass dataClass,
    bool selected, {
    required String source,
  }) => _decide(ConsentPurpose.aiTransfer, true, source, (open) {
    if (open == null) return null;
    return selected ? {...open, dataClass} : ({...open}..remove(dataClass));
  });

  /// İzni geri çek. Hesap yokken de çalışır (yerel kapı hemen kapanır).
  Future<ConsentResult> withdraw(
    ConsentPurpose purpose, {
    required String source,
  }) async => (await _decide(purpose, false, source, (_) => const {}))!;

  /// [scope]: sıra gelince, bu hesabın AÇIK iznindeki kapsamla (açık değilse
  /// null) çağrılır; null dönerse karar uygulanmaz.
  Future<ConsentResult?> _decide(
    ConsentPurpose purpose,
    bool grant,
    String source,
    Set<AiDataClass>? Function(Set<AiDataClass>? open) scope, {
    bool reportLater = false,
  }) async {
    final account = accountId();
    final generation = ConsentProcessMemory.generation;
    // Yerel bölüm: yaz + (geri çekmede) bellek kapısını hemen kapat + hızlı
    // etkiler. Sunucuyu BEKLEMEZ.
    final r = await _local<Object?>(() async {
      final before = _current();
      if (generation != ConsentProcessMemory.generation) {
        // Sıra beklerken cihaz tamamen silindi: silinen hesabın kararı temiz
        // depoya yazılmaz.
        return ConsentResult(ConsentOutcome.signedOut, before);
      }
      // Okunamayan depoda [before] boş görünür: ondan türetilen kayıt
      // yazılırsa diskteki bütün kararları ezerdi (L2-023).
      final readable = store.isReadable;
      final signedOut = purpose.accountBound && account == null;
      if (grant && !readable && !signedOut) {
        return ConsentResult(ConsentOutcome.storageFailed, before);
      }
      final aiScope = scope(
        before.isGranted(purpose, accountId: account)
            ? before.entry(purpose, accountId: account)!.aiScope
            : null,
      );
      if (aiScope == null) return null;
      if (grant && signedOut) {
        return ConsentResult(ConsentOutcome.signedOut, before);
      }
      final at = _clock();
      var next = grant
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
      // Geri çekme: niyet ÖNCE. Depo kararı bellekte tutar (`read()` görür:
      // kapı yazım bitmeden kapanır) ve yeniden açılış için içeriksiz bayrak
      // yazar; yazım başarılı olursa ikisi de silinir. Yazım hata verse,
      // asılsa ya da süreç yazımda ölse bile kapanma kalır.
      if (!grant) await store.holdPendingWithdrawal(next);
      // Depo bu arada açıldıysa: disk + bekleyen geri çekme birlikte okunur.
      if (!readable) next = _current();
      var saved = false;
      try {
        saved = (readable || store.isReadable) && await store.write(next);
      } catch (_) {
        // Atan yazım "saklanamadı"dır: verme açılmaz, geri çekme örtüde kalır.
      }
      if (!saved && grant) {
        // Verme saklanamıyorsa izin açılmaz.
        return ConsentResult(ConsentOutcome.storageFailed, before);
      }
      if (!grant) onSnapshot(next);
      await _runEffects(purpose, account, enabled: grant, slow: false);
      // Verme: arayüz durumu etkilerden SONRA (ayar anahtarı bayrağı görsün).
      onSnapshot(next);
      return _Local(before, next, saved: saved);
    });
    if (r is! _Local) return r as ConsentResult?;
    final local = r;
    if (reportLater) {
      if (account != null) unawaited(_sendDecisions(account));
      return ConsentResult(ConsentOutcome.done, local.next);
    }

    // Yavaş etki (R4: sunucuya iptal) ve sunucu eşlemesi kuyrukların DIŞINDA.
    if (!grant) {
      await _runEffects(purpose, account, enabled: false, slow: true);
    }

    var serverOk = true;
    if (purpose == ConsentPurpose.aiTransfer ||
        purpose == ConsentPurpose.aiHealth) {
      // Kayıt saklanamadıysa (geri çekme) sunucuya YİNE de geri çekilmiş durum
      // gider (depo örtüsü, LIFE-225), diskteki eski kayıt değil.
      serverOk = await _syncAfterChange(local.before, account);
    }
    // Yalnız R4'te sonuca girer: orada sunucu bu kayıt olmadan hiçbir bağlantı
    // açmaz. Diğerlerinde kanıttır; ulaşmazsa sonraki açılışta yeniden gider.
    // Kapıyı kapatan DELETE'i bekletmemek için ondan sonra.
    if (account != null) {
      final recorded = await _sendDecisions(account);
      // R5 too: what was counted goes only with the record on the server.
      if (purpose == ConsentPurpose.externalAccess ||
          purpose == ConsentPurpose.usageCount) {
        serverOk = recorded;
      }
    }
    final outcome = !local.saved
        ? ConsentOutcome.withdrawnUnsaved
        : serverOk
        ? ConsentOutcome.done
        : ConsentOutcome.serverPending;
    return ConsentResult(outcome, local.next);
  }

  Future<void> _runEffects(
    ConsentPurpose purpose,
    String? account, {
    required bool enabled,
    required bool slow,
  }) async {
    // Etkiler cihaz genelidir. Karar sırada beklerken oturum, aynı izni AÇIK
    // olan başka bir hesaba geçtiyse eski hesabın geri çekmesi onunkini
    // kapatmaz; eski hesabın kapısı kendi kaydıyla zaten kapalıdır. Dış
    // erişim ayrıdır: belirteçler hesap taşımaz, atlanan iptal açık kalırdı.
    final now = accountId();
    if (!enabled &&
        purpose != ConsentPurpose.externalAccess &&
        now != account &&
        _current().isGranted(purpose, accountId: now)) {
      return;
    }
    try {
      switch (purpose) {
        case ConsentPurpose.crashReport:
          if (!slow) await effects.setCrashReporting(enabled);
        case ConsentPurpose.health:
          if (!slow && !enabled) await effects.healthWithdrawn();
        case ConsentPurpose.externalAccess:
          if (slow && !enabled) await effects.externalWithdrawn();
        case ConsentPurpose.aiTransfer:
        case ConsentPurpose.aiHealth:
        // R5: the server removes the marks with the withdrawal record.
        case ConsentPurpose.usageCount:
          break;
      }
    } catch (_) {
      // Etki hatası kararı geri almaz: yerel kapı zaten kapalı/açık yazıldı.
    }
  }

  /// Karardan sonra sunucuyu eşitler. İlgili hesaplar: oturumdaki hesap ve
  /// kararın verildiği andaki R1 kaydının hesabı. Oturumdaki hesap için hemen
  /// eşitlenir; diğeri (oturum kapalı ya da başka hesap) eşit değilse BEKLİYOR
  /// sayılır, o hesap oturum açınca [retryPending] eşitler.
  Future<bool> _syncAfterChange(ConsentSnapshot before, String? current) async {
    // Oturumdaki hesap + R1 kaydı olan TÜM hesaplar (hesap başına kayıt,
    // LIFE-224): oturumsuz geri çekme birden çok hesabı kapatabilir.
    final accounts = <String>{
      ?current,
      ...before.accountIds({ConsentPurpose.aiTransfer}),
      ..._current().accountIds({ConsentPurpose.aiTransfer}),
    };
    var ok = true;
    for (final a in accounts) {
      if (a == current) {
        ok = await _reconcile(a) && ok;
      } else if (!_inSync(a, _current())) {
        ok = false;
      }
    }
    return ok;
  }

  bool _inSync(String account, ConsentSnapshot snap) =>
      _scopeKey(snap.serverScopeWire(accountId: account)) ==
      _confirmed(account, snap);

  /// [account] için sunucudaki kaydı GÜNCEL yerel karara eşitler (sunucu
  /// kuyruğunda, çalışırken okur). Eşitse ağa gitmez. İstekten ÖNCE `?late`
  /// (yanıtsız) yazılır: istek gitmiş ama sonucu görülmediyse ya da uygulama
  /// arada öldüyse sonraki deneme yeniden eşitler. İz saklanamıyorsa PUT
  /// gitmez: sonraki geri çekme sunucuda kayıt olduğunu bilemezdi.
  Future<bool> _reconcile(String account) => _server<bool>(() async {
    if (accountId() != account) return false;
    final generation = ConsentProcessMemory.generation;
    final snap = _current();
    if (!store.isReadable) {
      // Diskteki izin ve iz okunamaz: PUT ya da "eşit" yok. Bellekteki açık geri
      // çekme yine bildirilir; iz saklanamadığından sonraki deneme yineler.
      if (snap.entry(ConsentPurpose.aiTransfer, accountId: account)?.granted ==
          false) {
        // Yanıtsız kalan DELETE sonradan işlenip yeni izni silebilir: depo
        // açılınca giden kayıt bunu bilir ve bir kez daha gönderilir.
        final before = ConsentProcessMemory.isLate(account);
        void note({required bool late}) => ConsentProcessMemory.markUnsaved(
          account,
          late: late,
          generation: generation,
        );
        note(late: true);
        // Hesap bu arada silindiyse notu da gitmiştir: geri yazılmaz.
        void settled() {
          if (ConsentProcessMemory.isUnsaved(account)) note(late: before);
        }

        try {
          await remote.delete(account: account);
          settled();
        } on ConsentRemoteOutcomeUnknown {
          // `late` kalır; depo açılınca yeniden denenir.
        } catch (_) {
          settled();
        }
      }
      return false;
    }
    var want = snap.serverScopeWire(accountId: account);
    var wantKey = _scopeKey(want);
    final resend = _resendDue(account);
    if (wantKey == _confirmed(account, snap) && !resend) return true;
    // Yanıtsız istek hâlâ yolda olabilir mi (yeniden gönderimde artık değil).
    final raw = store.readSyncedScope(account) ?? '';
    final settling =
        ConsentProcessMemory.isLate(account) ||
        (!resend && (raw == _unanswered || _settling(raw) != null));
    // Yanıt gelene dek "yanıtsız": uygulama istek yoldayken kapanırsa sonraki
    // açılış bunu bilir.
    final marked = await _local<bool?>(() async {
      // Hesap tam bu arada silindiyse kimliği iz olarak geri yazılmaz.
      if (generation != ConsentProcessMemory.generation || !_isKnown(account)) {
        return null;
      }
      // Sıra beklerken karar değişmiş olabilir: güncel olan gider.
      want = _current().serverScopeWire(accountId: account);
      wantKey = _scopeKey(want);
      return _mark(account, _unanswered, generation);
    });
    if (marked == null) return false;
    if (!marked && want.isNotEmpty) return false;
    try {
      if (want.isEmpty) {
        await remote.delete(account: account);
      } else {
        await remote.put(
          consentVersion: ConsentPurpose.aiTransfer.textVersion,
          scope: want,
          account: account,
        );
      }
      await _recordSynced(
        account,
        settling ? '~${_clock().millisecondsSinceEpoch}:$wantKey' : wantKey,
        generation,
      );
      return true;
    } on ConsentRemoteOutcomeUnknown {
      await _recordSynced(account, _unanswered, generation);
      return false;
    } catch (_) {
      // Sunucu bu isteği reddetti (yolda değil); önceki yanıtsız istek sürer.
      if (!settling) await _recordSynced(account, _unknown, generation);
      return false;
    }
  });

  /// Yanıttan sonraki iz. Hesap bu arada silindiyse (`?` izi de gitmiştir)
  /// yazılmaz: silinen hesabın kimliği cihaza geri dönmez.
  Future<void> _recordSynced(String account, String value, int generation) =>
      _local<void>(() async {
        if (store.readSyncedScope(account) == null) return;
        await _mark(account, value, generation);
      });

  bool _isKnown(String account) =>
      store.readSyncedScope(account) != null ||
      _current().entry(ConsentPurpose.aiTransfer, accountId: account) != null;

  /// [account] hesabının kararlarını sunucudaki kayda ekler. Hesapsız (cihazda
  /// kalan) kararlar ASLA gitmez: hesap açmak bir izin uydurmaz. Sunucu
  /// kuyruğunda koşar ve o anki kaydı okur; bu süreçte aynısı ulaştıysa ağ yok.
  ///
  /// The decisions of R6 go in a call of their own: a server that does not know
  /// this purpose yet refuses the whole call, and the others must arrive all
  /// the same. It is tried again at every later decision and start.
  Future<bool> _sendDecisions(String account) async {
    final port = decisions;
    if (port == null) return true;
    try {
      return await _sendTo(port, account);
    } catch (_) {
      return false;
    } finally {
      _repeatWhileWaiting(account);
    }
  }

  Timer? _again;
  int _failed = 0;
  bool _disposed = false;

  /// Ends the repeats; the next service of the app takes over ([retryPending]).
  void dispose() {
    _disposed = true;
    _again?.cancel();
  }

  /// A health consent the server does not have yet is sent again by itself,
  /// after 15 s, then after pauses that double up to 16 minutes. What is sent
  /// is the record as it stands then: a withdrawal made meanwhile goes along.
  /// Signed out: it waits for the next sign-in ([retryPending]).
  void _repeatWhileWaiting(String account) {
    _again?.cancel();
    _again = null;
    if (_disposed) return;
    if (accountId() != account ||
        !HealthConsentReport.waits(account, store: store)) {
      _failed = 0;
      return;
    }
    _again = Timer(Duration(seconds: 15 << _failed), () {
      if (accountId() == account) unawaited(_sendDecisions(account));
    });
    if (_failed < 6) _failed++;
  }

  Future<bool> _sendTo(ConsentDecisions port, String account) {
    return _server<bool>(() async {
      if (accountId() != account) return false;
      final generation = ConsentProcessMemory.generation;
      List<Map<String, Object>> mine({required bool newer}) => [
        for (final e in _current().log)
          if (e.accountId == account &&
              (e.purpose == ConsentPurpose.aiHealth) == newer)
            consentDecisionWire(e),
      ];
      final parts = [mine(newer: false), mine(newer: true)];
      final known = ConsentProcessMemory.sent(account)?.split('\n');
      final arrived = known?.length == 2 ? known! : ['', ''];
      final ok = [true, true];
      for (var i = 0; i < 2; i++) {
        final key = jsonEncode(parts[i]);
        if (parts[i].isEmpty || arrived[i] == key) continue;
        // The session or the device may have changed during the first call.
        if (accountId() != account ||
            generation != ConsentProcessMemory.generation) {
          ok[i] = false;
          continue;
        }
        try {
          await port.record(parts[i], account: account);
          arrived[i] = key;
        } catch (_) {
          ok[i] = false; // Sonraki karar, açılış ya da oturum yeniden dener.
        }
        if (ok[i] && _current().log.any((e) => e.accountId == account)) {
          ConsentProcessMemory.markSent(
            account,
            arrived.join('\n'),
            generation: generation,
          );
        }
      }
      return ok.first;
    });
  }

  /// Hesap silinince o hesabın rıza geçmişini (tüm olaylar + eşitleme kaydı)
  /// siler; başka hesapların ve hesapsız kanıtların olayları kalır (LIFE-224).
  /// Yerel kuyrukta, kararlarla sıralı. `false`: silme doğrulanamadı; hesap
  /// (yalnız SHA-256 özetiyle) kalıcı yeniden deneme kuyruğuna girer ve sonraki
  /// açılışta [retryPendingPurges] yeniden dener (LIFE-232).
  Future<bool> purgeAccount(String account) => _local<bool>(() async {
    // Bekleyen (yazılamamış) geri çekme depodadır (LIFE-225 örtüsü): silme onu
    // da diske işler, kapı yeniden AÇILMAZ.
    var ok = false;
    try {
      ok = await store.purgeAccount(account);
    } catch (_) {
      ok = false;
    }
    if (ok) {
      ConsentProcessMemory.forget(account);
      await PendingPurgeQueue.remove(PendingPurgeQueue.digest(account));
    } else {
      await PendingPurgeQueue.add(account, at: _clock());
    }
    _closeCrashReportingWithoutConsent();
    onSnapshot(_current());
    return ok;
  });

  /// Crash reporting follows the stored consent also after an erase, without
  /// waiting for a sign-out. Only ever closes: while the signed-in account's
  /// consent holds it stays as it is. The erase does not wait for the close.
  static void _closeCrashReportingWithoutConsent() {
    if (crashReportingAllowed()) return;
    unawaited(CrashReportingRuntime.apply(false));
  }

  /// L2-173: the records of the guest are erased, so their health consent is
  /// taken back with them; the decisions stay as proof. Pinned to the guest,
  /// whoever is signed in by then, and nothing goes to the server. Never
  /// agreed: no decision is made up. False: not stored (or the record can not
  /// be read); the consent is closed all the same and the caller says so.
  Future<bool> withdrawGuestHealth({required String source}) =>
      _local<bool>(() async {
        if (!store.isReadable) return false;
        final before = _current();
        final entry = before.entry(ConsentPurpose.health);
        if (entry == null) return true;
        var next = before;
        if (entry.granted) {
          next = before.withWithdrawal(
            ConsentPurpose.health,
            at: _clock(),
            source: source,
          );
          await store.holdPendingWithdrawal(next);
        }
        // Also when it is closed already: an earlier try may not have been
        // stored.
        var saved = false;
        try {
          saved = await store.write(next);
        } catch (_) {
          // Stays closed in the store's memory and by the start's mark.
        }
        onSnapshot(_current());
        return saved;
      });

  /// Tamamlanamayan hesap silmelerini yeniden dener (açılışta, depo açıldıktan
  /// sonra). Döner: hâlâ bekleyen silme sayısı. Depo okunamıyorsa hiçbir şey
  /// silinmiş sayılmaz; kayıtta izi olmayan hesap (zaten silinmiş) kuyruktan
  /// düşer, ama okunamayan ham kayıt varsa düşmez (hesabı taşıyor olabilir).
  Future<int> retryPendingPurges() => _local<int>(() async {
    final stamps = await PendingPurgeQueue.pendingStamps();
    final pending = stamps.keys;
    if (pending.isEmpty) return 0;
    final known = store.knownAccounts();
    if (known == null) return pending.length;
    var left = 0;
    for (final d in pending) {
      final matches = [
        for (final a in known)
          if (PendingPurgeQueue.digest(a) == d) a,
      ];
      if (matches.isEmpty) {
        if (store.hasUnreadableRecords) {
          left++;
        } else {
          await PendingPurgeQueue.remove(d);
        }
        continue;
      }
      var ok = true;
      final queuedAt = stamps[d];
      for (final a in matches) {
        try {
          // Kuyruğa alındıktan SONRA aynı hesap yeniden rıza verdiyse o yeni
          // olaylar silinmez (sessiz rıza kaybı + sunucuyla ayrışma olurdu);
          // yalnız damgadan ESKİ olaylar gider. Damgasız (eski biçim) girdi ya
          // da yeni olayı olmayan hesap: tam silme (önceki davranış).
          final fresh = queuedAt == null
              ? const <ConsentEntry>[]
              : [
                  for (final e in store.read().log)
                    // Açılış kapatması kullanıcının yeni kararı değildir.
                    if (e.accountId == a &&
                        e.source != PendingWithdrawalFlag.recoverySource &&
                        e.decidedAt.isAfter(queuedAt))
                      e,
                ];
          if (fresh.isEmpty) {
            ok = await store.purgeAccount(a) && ok;
            ConsentProcessMemory.forget(a);
          } else {
            // Eşitleme kaydı da kalır: yeni karara aittir.
            final keep = [
              for (final e in store.read().log)
                if (e.accountId != a || e.decidedAt.isAfter(queuedAt!)) e,
            ];
            ok = await store.write(ConsentSnapshot(keep)) && ok;
          }
        } catch (_) {
          ok = false;
        }
      }
      // `purgeAccount` ile aynı: yazılamamış geri çekme depo örtüsündedir
      // (LIFE-225); depo silmesi `read()` üzerinden onu da işler, kapı yeniden
      // AÇILMAZ.
      if (ok) {
        await PendingPurgeQueue.remove(d);
      } else {
        left++;
      }
    }
    _closeCrashReportingWithoutConsent();
    onSnapshot(_current());
    return left;
  });

  /// Sunucu kaydını oturumdaki hesap için yerel karara eşitler (açılışta, oturum
  /// açılınca, rıza merkezi açılınca). Zaten eşitse ağ çağrısı YOK.
  Future<bool> retryPending() async {
    final account = accountId();
    if (account == null) return true;
    final synced = await _reconcile(account);
    await _sendDecisions(account);
    return synced;
  }

  /// Brings the signed-in account's decisions to the server's record; true
  /// when it has them. No call when they are there already.
  Future<bool> sendDecisions() async {
    final account = accountId();
    return account != null && await _sendDecisions(account);
  }
}
