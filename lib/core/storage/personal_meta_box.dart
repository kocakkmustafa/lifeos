import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/app_meta_export.dart';
import 'package:lifeos/core/storage/guest_data_claim.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/owned_box.dart';
import 'package:lifeos/core/storage/owned_join.dart';

/// YENİ-10 dilim 6: `app_meta.meta` haritasındaki KİŞİSEL içerik anahtarları
/// (hatırlatıcılar, PERMA/SWLS/OKR/alışkanlık kayıtları) düz `app_meta`
/// yerine kendi ŞİFRELİ kutusunda yaşar.
///
/// Kutu `EncryptedBoxOpener` defteriyle açılır (dilim 1, 4, 5 deseni);
/// "şifreli dene, olmazsa düzden göç" YOK (Hive CE yanlış/eksik anahtarla
/// açılan kutuyu sessizce siler). Anahtar = eski üst düzey meta anahtarı,
/// değer = eski değer (biçim değişmez). L2-018: [personalKeys] hesaba ya da
/// misafire aittir (`<scope>::<anahtar>`, [OwnedBox]); kalan anahtarlar
/// cihazındır ve yalın anahtarla durur.
///
/// Düz kalanlar (`app_meta`): şema/göç sürümü, cihaz kimliği, tema/dil, rıza
/// bayrakları (açılışta anahtarsız eşzamanlı okunur, LIFE-224), eşitleme
/// durumu/imleci ve kodlu `syncLogs`.
///
/// Anahtar yokken YAZILMAZ ve SİLİNMEZ: yazma fırlatır, okuma eski düz kopyayı
/// SALT OKUMA verir, göç hiçbir şey yapmaz (veri yerinde kalır, kaybolmaz).
class PersonalMetaBox {
  PersonalMetaBox._();

  static const String boxName = 'app_meta_personal';

  /// Taşınan anahtarlar (eski `app_meta.meta` üst düzey anahtarları).
  static const Set<String> keys = {
    'reminders',
    'permaScores',
    'swlsAssessments',
    'okrCycles',
    'okrObjectives',
    'okrKeyResults',
    'okrHealthChecks',
    'okrMetricLinks',
    'habitLogs',
    'habitStacks',
    // L2-063: the way back from a saved story record to its words.
    'story_origins',
    // YENİ-10g: sağlayıcı kimlik bilgisi defteri (hangi sağlayıcı reddedildi,
    // kimlik bilgisinin bağlı olduğu hesap bağı).
    'providerCredentialDenied',
    'providerCredentialAccountBinding',
    // YENİ-10h: kalan kullanıcı sınıfı anahtarlar (sağlık tercihi/eşitleme
    // zamanı, inceleme istemi kullanım geçmişi, rıza ve geliştirici kancası).
    'hydrationGoalMl',
    'hydrationReminderMin',
    'lastHealthSyncTime',
    'reviewActiveDays',
    'reviewLastPromptAt',
    'reviewPromptCount',
    'gemmaDownloadConsentV1',
    'debugPremiumOverride',
    // L2-151: status rows of the sources per owner (counts, times, access,
    // the person's choice; never a value of a record).
    'source_status',
    // L2-066: bubbles of the story surface the owner closed or used.
    'story_bubbles_closed',
    // L2-055: whether the owner is asked before every story write.
    'story_ask_first',
    // L2-164: the owner's two assistant permissions (save, memory question).
    'assistant_save_allowed',
    'assistant_memory_allowed',
    // L2-224d: what the owner chose to watch week by week.
    'weekly_goals',
    // L2-224a: the personal experiment the owner started and agreed to.
    'experiments',
    // L2-161: undo plans of import runs (journal ids, kinds, days; never a
    // value of a record).
    'import_undo',
    // L2-085: rules the owner chose to learn from a correction.
    'correction_rules',
    // L2-190: the owner's own consent to the outside meaning service.
    'meaning_consent',
    // L2-102: which ritual slots and questions the owner had on which of the
    // last 14 dates, and the owner's off choice (never a word of an answer).
    'ritual_days',
    // L2-225: which ownerless places of the phone the owner wrote (digests).
    'own_marks',
    // L2-103: the food target the person set for themselves.
    'nutrition_targets',
    // L2-103: the person's answer to the sick day question, per day.
    'sick_day_answer',
  };

  /// Keys that belong to an account or the guest; the rest is of the device.
  static const Set<String> personalKeys = {
    'reminders',
    'permaScores',
    'swlsAssessments',
    'okrCycles',
    'okrObjectives',
    'okrKeyResults',
    'okrHealthChecks',
    'okrMetricLinks',
    'habitLogs',
    'habitStacks',
    // L2-063: the way back from a saved story record to its words.
    'story_origins',
    'hydrationGoalMl',
    'hydrationReminderMin',
    'lastHealthSyncTime',
    'source_status',
    'story_bubbles_closed',
    // L2-055: whether the owner is asked before every story write.
    'story_ask_first',
    // L2-164: the owner's two assistant permissions (save, memory question).
    'assistant_save_allowed',
    'assistant_memory_allowed',
    // L2-224d: what the owner chose to watch week by week.
    'weekly_goals',
    // L2-224a: the personal experiment the owner started and agreed to.
    'experiments',
    'import_undo',
    'correction_rules',
    // L2-190: the owner's own consent to the outside meaning service.
    'meaning_consent',
    // L2-102: which ritual slots and questions the owner had on which of the
    // last 14 dates, and the owner's off choice (never a word of an answer).
    'ritual_days',
    // L2-225: which ownerless places of the phone the owner wrote (digests).
    'own_marks',
    // L2-103: the food target the person set for themselves.
    'nutrition_targets',
    // L2-103: the person's answer to the sick day question, per day.
    'sick_day_answer',
  };

  static final store = OwnedBox<dynamic>(
    boxName,
    openEncrypted: _openRegistered,
    claimUnit: 'personalMeta',
    // A key nobody knows is never taken for one of the device.
    isPersonal: (id) => personalKeys.contains(id) || !keys.contains(id),
    combine: OwnedJoin.values,
  );

  /// Export: [value] of box [name] as far as it belongs to [scope].
  static Object? exportable(String name, Object? value, String scope) =>
      name == 'app_meta' && value is Map
      ? AppMetaExport.of(value, scope)
      : value;

  /// Opens the box only with the data key and as a registered box: the same
  /// rule as in [write].
  static Future<Box<dynamic>> _openRegistered() async {
    if (!HiveService.hasDataKey ||
        !await EncryptedBoxOpener.isCommitted(boxName) &&
            await Hive.boxExists(boxName)) {
      throw StateError('Personal meta box is not ready.');
    }
    return _open();
  }

  /// Opens the box when that is safe and says whether it is open now. Never
  /// throws. Runs at every start and after an erase, also on a phone that has
  /// no such box yet: many stores read at once and only ask whether the box is
  /// open. A store calls it again when it finds the box closed.
  static Future<bool> ensureOpen() async {
    if (Hive.isBoxOpen(boxName)) return true;
    try {
      await store.open();
    } catch (e) {
      debugPrint('PersonalMetaBox: not open: ${e.runtimeType}');
    }
    return Hive.isBoxOpen(boxName);
  }

  static Future<Box<dynamic>> _open() =>
      EncryptedBoxOpener.open<dynamic>(boxName);

  /// Eşzamanlı okuma: kişisel anahtarların anlık görüntüsü. Anahtar yeni
  /// kutuda varsa HER ZAMAN o; yoksa (kutu açık değil / göç ertelendi) eski
  /// düz kopya SALT OKUMA. Kişisel anahtarlar yalnız [scope]'un (varsayılan:
  /// şu anki kapsam) değeridir.
  static Map<String, dynamic> read({String? scope}) {
    final owner = scope ?? ScopeService.currentScope();
    final ownsBare = OwnedBox.ownsBare(owner);
    final legacy = HiveService.readAppMeta() ?? const <String, dynamic>{};
    final box = Hive.isBoxOpen(boxName) ? Hive.box<dynamic>(boxName) : null;
    return {
      for (final k in keys)
        if (personalKeys.contains(k) &&
            box != null &&
            box.containsKey(OwnedBox.key(owner, k)))
          k: box.get(OwnedBox.key(owner, k))
        else if (personalKeys.contains(k) && !ownsBare)
          ...const {}
        else if (box != null && box.containsKey(k))
          k: box.get(k)
        else if (legacy[k] != null)
          k: legacy[k],
    };
  }

  /// [data] içindeki kişisel anahtarları yeni kutuya yazar (başka anahtar
  /// yok sayılır; `app_meta`ya HİÇBİR ŞEY yazılmaz). Değeri kutudakiyle aynı
  /// olan anahtar yeniden yazılmaz. Anahtar yoksa ya da kutu şifreli kayıtlı
  /// değilse fırlatır (hiçbir şey yazılmaz).
  /// Kişisel anahtarlar [scope]'a (varsayılan: çağrı anındaki kapsam) yazılır.
  ///
  /// Kutu çağrı anında kapalıysa çağıran kutudaki değeri görmemiştir: başka
  /// bir değer varsa üzerine yazılmaz, fırlatır. Kutu artık açıktır; yeniden
  /// okuyup yazan başarır.
  static Future<void> write(Map<String, dynamic> data, {String? scope}) async {
    final owner = scope ?? ScopeService.currentScope();
    (int, bool) state() => (OwnedBox.moves.value, OwnedBox.ownsBare(owner));
    final called = state();
    final open = Hive.isBoxOpen(boxName);
    final before = {
      for (final k in data.keys) k: open ? store.get(owner, k) : null,
    };
    final entries = {
      for (final e in data.entries)
        if (keys.contains(e.key) && e.value != null) e.key: e.value,
    };
    if (entries.isEmpty) return;
    if (!HiveService.hasDataKey) {
      throw StateError('Personal meta needs the data key; nothing written.');
    }
    // Diskte ama kayıtsız kutu açıcıya verilmez (anahtarsız düz açış siler).
    if (!await EncryptedBoxOpener.isCommitted(boxName) &&
        await Hive.boxExists(boxName)) {
      throw StateError('Personal meta box is unregistered; nothing written.');
    }
    final box = await _open();
    if (!await EncryptedBoxOpener.isCommitted(boxName)) {
      throw StateError('Personal meta box is not encrypted; nothing written.');
    }
    if (!open) {
      for (final e in entries.entries) {
        final stored = personalKeys.contains(e.key)
            ? store.get(owner, e.key)
            : box.get(e.key);
        if (stored != null && !_deepEq(stored, e.value)) {
          throw StateError('Personal meta was not read; nothing written.');
        }
      }
    }
    var wrote = false;
    for (final e in entries.entries) {
      if (personalKeys.contains(e.key)) {
        await store.serial(box, () async {
          final stored = store.get(owner, e.key);
          // Records came to this owner since the caller read: keep them too.
          final joins =
              stored != null &&
              called != state() &&
              !_deepEq(stored, before[e.key]);
          final value = joins
              ? OwnedJoin.values(e.value, stored).joined
              : e.value;
          if (stored == null || !_deepEq(stored, value)) {
            await store.put(owner, e.key, value);
          }
        });
      } else if (!box.containsKey(e.key) || !_deepEq(box.get(e.key), e.value)) {
        await box.put(e.key, e.value);
      } else {
        continue;
      }
      wrote = true;
    }
    if (wrote) await box.flush();
  }

  /// [key]'i yeni kutudan siler; göç ertelenmişse eski düz kopya geri
  /// dirilmesin diye `app_meta`daki kalıntısı da gider. Anahtar yoksa ya da
  /// kutu şifreli kayıtlı değilse fırlatır (hiçbir şey silinmez).
  ///
  /// Kişisel anahtarda yalnız çağrı anındaki kapsamın değeri silinir.
  static Future<void> remove(String key) async {
    final personal = personalKeys.contains(key);
    final scope = ScopeService.currentScope();
    if (!keys.contains(key)) return;
    if (!HiveService.hasDataKey) {
      throw StateError('Personal meta needs the data key; nothing removed.');
    }
    if (!await EncryptedBoxOpener.isCommitted(boxName) &&
        await Hive.boxExists(boxName)) {
      throw StateError('Personal meta box is unregistered; nothing removed.');
    }
    final box = await _open();
    if (!await EncryptedBoxOpener.isCommitted(boxName)) {
      throw StateError('Personal meta box is not encrypted; nothing removed.');
    }
    final ownsBare = !personal || OwnedBox.ownsBare(scope);
    if (personal) await store.leaving(scope, key);
    await box.deleteAll([
      if (personal) OwnedBox.key(scope, key),
      if (ownsBare) key,
    ]);
    await box.flush();
    if (!ownsBare) return;
    final legacy = HiveService.readAppMeta();
    if (legacy != null && legacy.containsKey(key)) {
      final next = Map<String, dynamic>.of(legacy)..remove(key);
      await HiveService.writeAppMeta(next);
    }
  }

  /// Doğrula-sonra-sil göçü (idempotent, anahtar bazında): eski düz değeri
  /// olan her anahtar için şifreli kutuya yaz → geri oku → eşitse VE kutu
  /// defterde şifreli kayıtlıysa eski anahtarı `app_meta`dan sil. Kutuda
  /// anahtar zaten varsa kopyalanmaz ve kutudaki okumada kazanır (yazmalar
  /// yalnız oraya gider); eski düz değer yine de YALNIZ kutudakiyle birebir
  /// eşitse silinir. Eşit olmayan (bayat/farklı) ya da doğrulanamayan
  /// anahtarın eski kopyası KALIR: veri kaybı olmasın diye silinmez, her
  /// açılışta yeniden denenir ve iz bırakılır. Silmeden sonra `app_meta` sıkıştırılır (düz baytlar dosyadan
  /// da gitsin). Taşınacak kopya yoksa ve kutu defterde kayıtlı değilse hiçbir
  /// şey yapılmaz. [readBack] yalnız testte doğrulama başarısızlığını
  /// benzetmek içindir.
  static Future<void> migrateLegacy({
    required Map<String, dynamic>? Function() readMeta,
    required Future<void> Function(Map<String, dynamic> meta) writeMeta,
    required Future<void> Function() compactMeta,
    @visibleForTesting Object? Function(String key)? readBack,
  }) async {
    final meta = readMeta() ?? const <String, dynamic>{};
    final legacy = <String, Object?>{
      for (final k in keys)
        if (meta[k] != null) k: meta[k],
    };
    final registered = await EncryptedBoxOpener.isCommitted(boxName);
    if (!registered && legacy.isEmpty) return;
    final box = await _open();
    if (!await EncryptedBoxOpener.isCommitted(boxName)) return;
    // L2-018: a value that has moved to its owner counts as present.
    final owner = GuestDataClaim.ownerOf(meta) ?? ScopeService.guestScope;
    String present(String k) {
      final owned = OwnedBox.key(owner, k);
      return !box.containsKey(k) && box.containsKey(owned) ? owned : k;
    }

    final verified = <String>[];
    for (final e in legacy.entries) {
      if (!box.containsKey(present(e.key))) {
        await box.put(e.key, e.value);
        await box.flush();
      }
      final back = readBack != null ? readBack(e.key) : box.get(present(e.key));
      if (!_deepEq(back, e.value)) {
        debugPrint(
          'PersonalMetaBox: ${e.key} eşit doğrulanamadı; eski kopya kaldı.',
        );
        continue;
      }
      verified.add(e.key);
    }
    if (verified.isEmpty) return;
    // Read again: another writer may have changed `app_meta` meanwhile.
    final latest = readMeta() ?? const <String, dynamic>{};
    await writeMeta({
      for (final e in latest.entries)
        if (!verified.contains(e.key) || !_deepEq(e.value, meta[e.key]))
          e.key: e.value,
    });
    await compactMeta();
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
    return a == b;
  }
}
