import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';
import 'package:path/path.dart' as p;

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/security/hive_encryption_service.dart';
import 'package:lifeos/core/security/hive_file_key_probe.dart';
import 'package:lifeos/core/security/hive_key_cross_guard.dart';
import 'package:lifeos/core/security/local_data_key_missing.dart';
import 'package:lifeos/core/security/torn_box_repair.dart';

/// LIFE-234: anahtar alınamadığı için kutu açılmadı (düz metin açılış reddedildi).
/// `StateError` alt tipidir; var olan `on StateError`/`throwsStateError`
/// çağıranlar aynen çalışır.
class EncryptedBoxKeyUnavailableException extends StateError {
  EncryptedBoxKeyUnavailableException(super.message, {this.cause});

  /// Anahtar okuma hatası (varsa; örn. `LocalDataKeyMissingException`).
  final Object? cause;
}

/// v2 L-088 + Hive güvenlik dalgası (2026-07-29).
///
/// `HiveService._openAllBoxes` DIŞINDA açılan her kutu bu açıcıdan geçer.
/// Eskiden 15 kutu (kan tahlili `bloodwork_entries` dahil) `encryptionCipher`
/// olmadan açılıyordu — cihazda düz metin tıbbi/kişisel veri.
///
/// ⚠️ KRİTİK Hive CE davranışı (bu dosyanın testinin İLK koşusunda
/// yakalandı): yanlış/eksik cipher'la açılan kutu FIRLATMAZ — Hive
/// "Recovering corrupted box" deyip içeriği SESSİZCE SİLER. Yani
/// "şifreli dene, olmazsa düz metinden göç" deseni üretimde kullanıcı
/// verisini yok ederdi. Bu yüzden yıkıcı deneme YOK; hangi kutunun şifreli
/// olduğu kalıcı bir KAYIT DEFTERİNDE tutulur:
///
///   • Defterde kayıtlı kutu → doğrudan şifreli açılır.
///   • Kayıtsız kutu → ya hiç yok ya ESKİ sürümün düz metni: düz açılır,
///     içerik kopyalanır, disk dosyası silinir, şifreli yeniden yazılır ve
///     deftere işlenir (tek seferlik göç, veri korunur).
///   • `HiveService` kendi şifreli kutularını init sırasında
///     [registerExternallyEncrypted] ile deftere işler — bir feature repo
///     yarış anında aynı kutuyu düz metin açıp Hive'ın "kurtarma" davranışına
///     kurban edemez.
///   • Cipher üretilemiyorsa (keychain arızası, LIFE-234): HİÇBİR kutu açılmaz,
///     [EncryptedBoxKeyUnavailableException] FIRLATIR (StateError alt tipi).
///     Eskiden kayıtsız kutu düz açılırdı; artık açılmaz. Defter kaydı
///     değişmez, anahtar dönünce açılış/göç normal çalışır.
///   • Şifreli her açılış `crashRecovery: false` ile yapılır (F2): checksum
///     uymayan kutuyu Hive sessizce `truncate(0)` etmek yerine HiveError
///     fırlatır — sessiz imha yerine kurtarılabilir hata.
///   • L2-025: anahtar, Hive'a verilmeden ÖNCE salt-okur sınanır
///     ([HiveFileKeyProbe]). Uymayan anahtarla hiçbir dosyaya dokunulmaz:
///     göç başlamaz, boş kutu yaratılmaz, `.hivec`/`.lock` değişmez.
///
/// Defter kutusu kullanıcı verisi içermez (yalnız kutu adı → format/geçiş durumu) ve bu
/// yüzden düz metindir.
class EncryptedBoxOpener {
  EncryptedBoxOpener._();

  static const String _registryBoxName = 'box_cipher_registry';

  /// Test ortamında keychain yoktur; testler buradan sabit cipher enjekte
  /// eder. Üretimde null bırakılır → [HiveEncryptionService] kullanılır.
  @visibleForTesting
  static Future<HiveAesCipher?> Function()? debugCipherProvider;

  /// LIFE-234: anahtar alınamazsa (her tür hata, `LocalDataKeyMissingException`
  /// dahil) ya da sağlayıcı null dönerse FIRLATIR; kutu asla düz metin
  /// açılmaz. Özellik, açılış hazırlığındaki var olan hata/kurtarma yoluna
  /// düşer; anahtar dönünce kutu şifreli açılır/göçer.
  static Future<HiveAesCipher> _cipher() async {
    final HiveAesCipher? cipher;
    try {
      if (debugCipherProvider != null) {
        cipher = await debugCipherProvider!();
      } else {
        // L2-025: depo açıksa onun anahtarı geçerlidir; aynı klasöre iki
        // ayrı anahtarla yazılamaz.
        cipher =
            HiveService.activeCipher ??
            await HiveEncryptionService.getEncryptionCipher(
              // LIFE-243: init ile aynı bileşik kanıt (Hive kutuları + DB
              // çapraz koruma).
              encryptedDataPresent: await HiveKeyCrossGuard.hiveKeyLossEvidence(
                boxDataPresent:
                    await HiveService.encryptedBoxDataPresentOnDisk(),
              ),
            );
      }
    } on LocalDataKeyMissingException catch (e) {
      // LIFE-244: çapraz korumanın kapalı kapısı düz metne dönmez.
      // LIFE-234: tipli hata (StateError alt tipi), neden taşınır.
      throw EncryptedBoxKeyUnavailableException(
        'Encrypted box key is missing; refusing plaintext: $e',
        cause: e,
      );
    } on HiveKeyUnavailableException catch (e) {
      // LIFE-244: anahtar OKUNAMADI; hassas kutu şifresiz açılmaz.
      // LIFE-234: tipli hata (StateError alt tipi), neden taşınır.
      throw EncryptedBoxKeyUnavailableException(
        'Encrypted box key unreadable; refusing plaintext: $e',
        cause: e,
      );
    } catch (e) {
      // LIFE-234: diğer her anahtar hatasında da kutu düz metin açılmaz.
      debugPrint('EncryptedBoxOpener: cipher alınamadı → kutu açılmaz: $e');
      throw EncryptedBoxKeyUnavailableException(
        'Encryption key unavailable; refusing plaintext open.',
        cause: e,
      );
    }
    if (cipher == null) {
      throw EncryptedBoxKeyUnavailableException(
        'Encryption key unavailable; refusing plaintext open.',
      );
    }
    return cipher;
  }

  static Future<Box<dynamic>> _registry() async {
    return Hive.isBoxOpen(_registryBoxName)
        ? Hive.box<dynamic>(_registryBoxName)
        : await Hive.openBox<dynamic>(_registryBoxName, crashRecovery: false);
  }

  /// L2-025: `HiveService` hiçbir kutuyu açmadan ÖNCE çağırır.
  ///
  /// 1. Anahtar diskteki dolu şifreli kutulardan hiçbirini açmıyorsa fırlatır;
  ///    o ana dek hiçbir dosya değişmemiştir.
  /// 2. Son yazımı yarım kalmış defter ve kutular onarılır ([TornBoxRepair]).
  ///    Kopyası yazılamayan (ör. dolu disk) kutuya dokunulmaz: [required]
  ///    içindeyse dosya hatası yükselir, değilse yalnız o özellik beklemede
  ///    kalır, açılış sürer.
  /// 3. Defterde kaydı olmayan ama ilk satırı bu anahtarla yazılmış kutu
  ///    deftere işlenir (defter kaybolmuş ya da son kaydı yarım kalmış).
  static Future<void> prepareStorage(
    String directory,
    HiveAesCipher cipher, {
    Set<String> required = const {},
  }) async {
    final probe = HiveFileKeyProbe(directory);
    if (_keyContradicted(cipher, probe)) {
      throw EncryptedBoxKeyUnavailableException(
        'The key opens none of the encrypted boxes; refusing to start.',
      );
    }
    final ledger = probe.dataFile(_registryBoxName);
    if (ledger != null && !Hive.isBoxOpen(_registryBoxName)) {
      TornBoxRepair.run(ledger, 0, mayBeEmpty: true);
    }
    final proven = [
      for (final name in probe.boxNames())
        if (!name.endsWith('__enc') && _provenBy(cipher, probe, name)) name,
    ];
    TornBoxRepair.deleteOrphanCopies(directory);
    if (proven.isEmpty) return;
    final reg = await _registry();
    for (final name in proven) {
      if (reg.get(name) == null && probe.length('${name}__enc') == 0) {
        await reg.put(name, true);
      }
      if (reg.get(name) != true || Hive.isBoxOpen(name)) continue;
      try {
        TornBoxRepair.run(probe.dataFile(name)!, cipher.calculateKeyCrc());
      } on FileSystemException catch (e) {
        if (required.contains(name)) rethrow;
        debugPrint('EncryptedBoxOpener: "$name" not repaired: ${e.osError}');
      }
    }
    await reg.flush();
  }

  /// Diskteki dolu şifreli kutular bu anahtarı yalanlıyor mu? Biri bile
  /// açılıyorsa hayır. Deftere bakılmaz: o da eksik olabilir. Düz ya da boş
  /// dosya kanıt değildir. Okunamayan dosya, başka bir kutu anahtarı
  /// kanıtlamıyorsa "bilinmiyor" sayılmaz: dosya hatası yükselir.
  static bool _keyContradicted(HiveAesCipher cipher, HiveFileKeyProbe probe) {
    var contradicted = false;
    FileSystemException? unreadable;
    for (final name in probe.boxNames()) {
      if (HiveKeyCrossGuard.isNoKeyEvidence(name)) continue;
      try {
        switch (probe.check(name, cipher)) {
          case HiveKeyProbe.matches:
            return false;
          case HiveKeyProbe.mismatch:
            contradicted = true;
          case HiveKeyProbe.plain || HiveKeyProbe.unknown:
        }
      } on FileSystemException catch (e) {
        unreadable = e;
      }
    }
    if (!contradicted && unreadable != null) throw unreadable;
    return contradicted;
  }

  /// Okunamayan kutu kanıtlanmış sayılmaz ve açılışı durdurmaz; gerekiyorsa
  /// kendi açılışı hatasını verir.
  static bool _provenBy(
    HiveAesCipher cipher,
    HiveFileKeyProbe probe,
    String name,
  ) {
    try {
      return probe.check(name, cipher) == HiveKeyProbe.matches;
    } on FileSystemException catch (e) {
      debugPrint('EncryptedBoxOpener: "$name" not readable: ${e.osError}');
      return false;
    }
  }

  /// `HiveService` gibi kutularını KENDİ açan katmanlar, şifreli açtıkları
  /// kutu adlarını deftere işler — buradan açılma ihtimaline karşı
  /// (boot-sırası yarışı) düz-metin denemesi ve Hive'ın sessiz silmesi
  /// imkânsızlaşır.
  ///
  /// L2-025: taşıması yarım kalmış kutu "tamam" yazılamaz. Yazılırsa sonraki
  /// açılış, verinin tek kopyası olan hazırlık kutusunu bayat sanıp siler
  /// (çağıran asıl kutuyu bu arada boş yaratmıştır). Bütün kutular kapatılıp
  /// [StateError] fırlatılır; açılış yeniden denenince taşıma sürer.
  static Future<void> registerExternallyEncrypted(
    Iterable<String> names,
  ) async {
    final reg = await _registry();
    final probe = _probe(reg);
    for (final name in names) {
      final state = reg.get(name);
      if (state == true) continue;
      if (state == _copying ||
          state == _promoting ||
          (probe != null &&
              probe.length(name) == 0 &&
              probe.length('${name}__enc') > 0)) {
        await Hive.close();
        throw StateError('Migration "$name" is unfinished.');
      }
    }
    for (final name in names) {
      if (reg.get(name) != true) {
        await reg.put(name, true);
      }
    }
  }

  /// YENİ-10c: kutu defterde "şifreli ve tamam" (`true`) olarak kayıtlı mı?
  /// Göç aşamaları (`copying`/`promoting`) ve kayıtsız kutu `false` döner.
  static Future<bool> isCommitted(String name) async =>
      (await _registry()).get(name.toLowerCase()) == true;

  /// Every box name this opener has ever registered — either pre-declared
  /// via [registerExternallyEncrypted] or discovered by [open] itself
  /// (including ones migrated from legacy plaintext). LIFEOS-P0-03: this
  /// registry is the only authoritative, self-maintaining list of "every
  /// box a feature has opened outside HiveService's own direct box
  /// management" — used by a complete-wipe flow so new features are
  /// covered automatically, without a parallel hand-maintained list that
  /// silently drifts out of sync as the app grows (exactly what happened
  /// to `HiveService.clearAllUserData` — see DEFTER L-14x).
  static Future<List<String>> registeredBoxNames() async {
    final reg = await _registry();
    return reg.keys.cast<String>().toList(growable: false);
  }

  /// Called only after an explicit full wipe has deleted both migration files.
  /// Ordinary opens must keep missing-source phases as errors, not empty data.
  static Future<void> completeWipe(Iterable<String> names) async {
    final reg = await _registry();
    for (final name in names) {
      final state = reg.get(name);
      if (state != _copying && state != _promoting) continue;
      if (_opening.containsKey(name) ||
          await Hive.boxExists(name) ||
          await Hive.boxExists('${name}__enc')) {
        throw StateError('Wipe has not removed migration "$name".');
      }
      await reg.put(name, true);
    }
    await reg.flush();
  }

  static const _copying = 'copying';
  static const _promoting = 'promoting';
  static final _opening = <String, Future<dynamic>>{};

  static final _locks = <String, Future<void>>{};
  static const _heldKey = #lifeosEncryptedBoxLocksHeld;

  /// LIFE-252: kutu adı başına tek uçuşlu kilit. Açılış/göç ile tam dışa
  /// aktarımın düz okuması aynı kutuda iç içe geçemez. Aynı zincir (Zone)
  /// içinde yeniden girilebilir; sıra FIFO'dur.
  /// Test dikişi (LIFE-252): kilit doluyken biri kuyruğa girince çağrılır.
  @visibleForTesting
  static void Function(String name)? debugLockWaiting;

  static Future<T> runExclusive<T>(
    String name,
    Future<T> Function() body,
  ) async {
    final key = name.toLowerCase();
    final held = Zone.current[_heldKey] as Set<String>?;
    if (held != null && held.contains(key)) return body();
    final busy = _locks[key];
    if (busy != null) debugLockWaiting?.call(key);
    final previous = busy ?? Future<void>.value();
    final done = Completer<void>();
    final tail = previous.then((_) => done.future);
    _locks[key] = tail;
    await previous;
    try {
      return await runZoned(
        body,
        zoneValues: {
          _heldKey: <String>{...?held, key},
        },
      );
    } finally {
      done.complete();
      if (identical(_locks[key], tail)) _locks.remove(key);
    }
  }

  static bool _holdsLock(String key) =>
      (Zone.current[_heldKey] as Set<String>?)?.contains(key) ?? false;

  static Future<Box<T>> open<T>(String name) {
    // Hive names are case-insensitive. One migration owns a physical box.
    final key = name.toLowerCase();
    // Kilit zaten bu zincirde tutuluyorsa (dışa aktarım) kuyruğa girilmez.
    // (Tutuluyorsa ortak uçuşa da katılmaz: bekleyen açılış kilidi bekler.)
    final held = _holdsLock(key);
    final pending = held ? null : _opening[key];
    if (pending != null) return pending.then((box) => box as Box<T>);
    final started = runExclusive(key, () => _open<T>(key));
    if (held) return started;
    final result = started.whenComplete(() {
      _opening.remove(key);
    });
    _opening[key] = result;
    return result;
  }

  static HiveFileKeyProbe? _probe(Box<dynamic> reg) {
    final path = reg.path;
    return path == null ? null : HiveFileKeyProbe(p.dirname(path));
  }

  /// Yalnız `.lock` kalmış kutu "var" değildir (`Hive.boxExists` öyle sayar ve
  /// açılış onu boş yaratırdı).
  static Future<bool> _dataExists(String name, HiveFileKeyProbe? probe) async =>
      probe == null ? await Hive.boxExists(name) : probe.dataFile(name) != null;

  /// L2-025: [cipher] bu kutuyu açamayacaksa, hiçbir dosyaya dokunmadan
  /// fırlatır. Kutunun kendisi kanıt vermiyorsa (yok, boş, eski düz metin)
  /// diskteki şifreli kutulara bakılır: dolu olanlardan hiçbiri bu anahtarla
  /// yazılmamışsa anahtar yanlıştır; onunla göç ya da yeni kutu, doğru anahtar
  /// geri geldiğinde okunamayan veri demektir.
  static void _refuseWrongKey(
    String name,
    HiveAesCipher cipher,
    Box<dynamic> reg,
    HiveFileKeyProbe probe,
  ) {
    var own = probe.check('${name}__enc', cipher);
    if (reg.get(name) == true) own = probe.check(name, cipher);
    if (own == HiveKeyProbe.matches) return;
    if (own == HiveKeyProbe.mismatch || own == HiveKeyProbe.plain) {
      throw HiveError('Encrypted box "$name" does not open with this key.');
    }
    if (_keyContradicted(cipher, probe)) {
      throw EncryptedBoxKeyUnavailableException(
        'The key opens none of the encrypted boxes; refusing "$name".',
      );
    }
  }

  static Future<Box<T>> _open<T>(String name) async {
    if (Hive.isBoxOpen(name)) return Hive.box<T>(name);
    final reg = await _registry();
    final state = reg.get(name);
    final registered = state == true;
    final stagingName = '${name}__enc';
    // LIFE-234: anahtar yoksa fırlatır; hiçbir kutu düz metin açılmaz.
    final cipher = await _cipher();
    final probe = _probe(reg);
    if (probe != null) _refuseWrongKey(name, cipher, reg, probe);
    final staged = await _dataExists(stagingName, probe);
    var exists = await _dataExists(name, probe);
    // Tam hazırlık kopyasının yanındaki 0 baytlık asıl kutu sonradan boş
    // yaratılmıştır: düz kaynak sayılırsa hazırlık kopyası boşaltılırdı.
    if (exists &&
        !registered &&
        probe != null &&
        probe.length(name) == 0 &&
        probe.length(stagingName) > 0) {
      exists = false;
    }
    if (state == _promoting || (!exists && staged && state != _copying)) {
      return _promote<T>(name, cipher, reg);
    }
    if (registered) {
      final box = await Hive.openBox<T>(
        name,
        encryptionCipher: cipher,
        crashRecovery: false,
      );
      try {
        // A committed primary wins; a stale stage must never overwrite it.
        if (staged) await Hive.deleteBoxFromDisk(stagingName);
        return box;
      } catch (_) {
        await box.close();
        rethrow;
      }
    }
    if (state == _copying && !exists) {
      throw StateError('Migration "$name" lost its plaintext source.');
    }
    if (!exists && !staged) {
      // Persist the format before creating even an empty encrypted file.
      await reg.put(name, true);
      await reg.flush();
      return Hive.openBox<T>(
        name,
        encryptionCipher: cipher,
        crashRecovery: false,
      );
    }
    return _migrateToEncrypted<T>(name, cipher, reg);
  }

  /// Durable states use the existing name slot, so wipe inventory stays valid.
  /// copying: primary is plaintext authority; staging may be incomplete.
  /// promoting: staging is complete; primary may be absent or partially written.
  /// true: primary was flushed/reopened before the registry commit.
  static Future<Box<T>> _migrateToEncrypted<T>(
    String name,
    HiveAesCipher cipher,
    Box<dynamic> reg,
  ) async {
    Box<T>? plain;
    Box<T>? staging;
    try {
      // Never let Hive truncate an unmarked encrypted/corrupt legacy primary.
      plain = await Hive.openBox<T>(name, crashRecovery: false);
      final copy = plain.toMap();
      await reg.put(name, _copying);
      await reg.flush();
      // Düz kaynak esastır; önceki denemenin yarım kalmış kopyası okunmadan
      // atılır (yarım son kayıt açılışı kalıcı olarak düşürürdü).
      await Hive.deleteBoxFromDisk('${name}__enc');
      staging = await Hive.openBox<T>(
        '${name}__enc',
        encryptionCipher: cipher,
        crashRecovery: false,
      );
      await staging.putAll(copy);
      await staging.flush();
      await staging.close();
      staging = null;
      // YENİ-10b: düz kaynak silinmeden önce şifreli kopya diskten yeniden
      // okunup içerik eşitliği doğrulanır (yalnız anahtar sayısı değil).
      await debugAfterStagingClosed?.call(name);
      await _verifyStaging<T>(name, cipher, copy);
      await plain.close();
      plain = null;
      return await _promote<T>(name, cipher, reg);
    } catch (_) {
      if (plain?.isOpen ?? false) await plain!.close();
      if (staging?.isOpen ?? false) await staging!.close();
      rethrow;
    }
  }

  /// Test dikişi: hazırlık kutusu kapandıktan sonra, doğrulamadan önce çağrılır.
  @visibleForTesting
  static Future<void> Function(String name)? debugAfterStagingClosed;

  static Future<void> _verifyStaging<T>(
    String name,
    HiveAesCipher cipher,
    Map<dynamic, T> expected,
  ) async {
    final check = await Hive.openBox<T>(
      '${name}__enc',
      encryptionCipher: cipher,
      crashRecovery: false,
    );
    try {
      if (!_deepEq(check.toMap(), expected)) {
        throw StateError('Migration "$name" staging readback mismatch.');
      }
    } finally {
      await check.close();
    }
  }

  static bool _deepEq(Object? a, Object? b) {
    if (a is Map && b is Map) {
      if (a.length != b.length) return false;
      for (final k in a.keys) {
        if (!b.containsKey(k) || !_deepEq(a[k], b[k])) return false;
      }
      return true;
    }
    if (a is List && b is List) {
      if (a.length != b.length) return false;
      for (var i = 0; i < a.length; i++) {
        if (!_deepEq(a[i], b[i])) return false;
      }
      return true;
    }
    if (a is double && b is double && a.isNaN && b.isNaN) return true;
    if (a == b) return true;
    // `==` tanımlamayan nesneler (TypeAdapter tipleri): ilkel değilse ve aynı
    // tür + aynı toString ise eşit say; ilkellerde katı `==` kalır.
    final primitive =
        a == null ||
        a is num ||
        a is String ||
        a is bool ||
        a is DateTime ||
        a is Map ||
        a is List;
    return !primitive &&
        b != null &&
        a.runtimeType == b.runtimeType &&
        a.toString() == b.toString();
  }

  @visibleForTesting
  static bool deepEqForTest(Object? a, Object? b) => _deepEq(a, b);

  static Future<Box<T>> _promote<T>(
    String name,
    HiveAesCipher cipher,
    Box<dynamic> reg,
  ) async {
    final stagingName = '${name}__enc';
    if (!await _dataExists(stagingName, _probe(reg))) {
      throw StateError('Migration "$name" has no complete staging copy.');
    }
    Box<T>? staging;
    Box<T>? target;
    try {
      // Open/check the complete encrypted copy before deleting any primary.
      staging = await Hive.openBox<T>(
        stagingName,
        encryptionCipher: cipher,
        crashRecovery: false,
      );
      final copy = staging.toMap();
      await reg.put(name, _promoting);
      await reg.flush();
      if (await Hive.boxExists(name)) await Hive.deleteBoxFromDisk(name);
      target = await Hive.openBox<T>(
        name,
        encryptionCipher: cipher,
        crashRecovery: false,
      );
      await target.putAll(copy);
      await target.flush();
      await target.close();
      target = await Hive.openBox<T>(
        name,
        encryptionCipher: cipher,
        crashRecovery: false,
      );
      if (target.length != copy.length ||
          copy.keys.any((key) => !target!.containsKey(key))) {
        throw StateError('Migration "$name" target readback failed.');
      }
      await reg.put(name, true);
      await reg.flush();
      // Keep staging until format and target are committed together.
      await staging.deleteFromDisk();
      staging = null;
      return target;
    } catch (_) {
      if (target?.isOpen ?? false) await target!.close();
      if (staging?.isOpen ?? false) await staging!.close();
      rethrow;
    }
  }
}
