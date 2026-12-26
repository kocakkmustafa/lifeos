/// LIFE-099c2b3 — tek yazma kapısının izci Hive yürütücüsü (`StoreKind.hive`).
///
/// Hedef adresleme: `target = '<kutu>/<kapsam>/<kimlik>'`. Kutu mantıksal
/// izci kutularından biridir: `trackers`, `tracker_entries`, `tracker_plans`
/// ve (LIFE-099c2d) yaşam tarzı kutusu `lifestyle`; (L2-041) seri gün durumu
/// `streak_days` ve günlük listesi `journal` (kimlik [journalListId] ile
/// başlar, kapsam başına tek liste; değer
/// `{'entries': [...]}` olarak taşınır, kutuda liste olarak durur) (iç kutu eşlemesi
/// `HiveService`tedir; `lifestyle` mezar taşı denetimine tabi değildir). Kutu/anahtar ayrımı
/// [HiveDataExecutor.parseTarget] ile yapılır; anahtar ilk `/` ile kapsam ve
/// kimliğe bölünür. Kapsam ya da kimlik boşsa [FormatException] atılır.
///
/// Hesap eşlemesi (hive tarafı): kapsam HEDEFTEN gelir, o anki oturumdan
/// DEĞİL. Plan hedefi yazarken kapsamı içine gömer; hesap değişse bile
/// Recovery/telafi geri yazımı ÖZGÜN hesabın kaydına gider, yeni oturumun
/// aynı kimlikli kaydına dokunmaz.
///
/// Değer: harita OLDUĞU GİBİ yazılır ve okunur (localSync* alanları dahil;
/// ayıklama yok). Kalıcı silinmiş kimliğe yazma `HiveService` tarafından
/// reddedilir ([PermanentlyErasedRecord], bir Exception: kapı hatayı
/// WriteResult'a çevirir).
///
/// Kapsam dışı: `StoreKind.hive` ama kutusu dört kutudan (üç izci + yaşam tarzı) biri olmayan
/// hedefler, başka depolar ve günlük/adım yöntemleri [others] yürütücüsüne
/// gider. Bu dilimde uygulamaya BAĞLI DEĞİLDİR.
library;

import 'package:flutter/foundation.dart';

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/repositories/hive_data_executor.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/store_executor.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

class TrackerHiveExecutor implements StoreExecutor {
  // Özel alan, kurucu adı `others` (brief); adlandırılmış özel parametre yok.
  // ignore: prefer_initializing_formals
  TrackerHiveExecutor({required StoreExecutor others}) : _others = others;

  final StoreExecutor _others;

  /// Yalnız test: izci olmayan depoların gittiği yürütücü.
  @visibleForTesting
  StoreExecutor get others => _others;

  /// İzin kümesi: yalnız bu dört mantıksal kutu (üç izci + yaşam tarzı).
  static const Set<String> trackerBoxes = {
    'trackers',
    'tracker_entries',
    'tracker_plans',
    'lifestyle', // LIFE-099c2d: yaşam tarzı kutusu (LifestyleGateWriter)
    'streak_days', // L2-041: seri gün durumu (StreakGateWriter)
    journalBox, // L2-041: günlük listesi (JournalGateWriter)
    'tombstones', // L2-080: deletion mark of a plan, one write with it
  };

  /// L2-041 — günlük listesinin mantıksal kutusu ve tek kimliği.
  static const String journalBox = 'journal';
  static const String journalListId = 'journal_entries';

  static Map<String, Object?>? _journalRead(String scope) {
    final list = readJournalListInScope(scope);
    return list == null ? null : {'entries': list};
  }

  static List<Map<String, dynamic>> _journalEntries(Map<String, Object?> p) {
    final raw = p['entries'];
    if (raw is! List) {
      throw const FormatException('günlük yükü {entries: [...]} olmalı');
    }
    return [
      for (final item in raw)
        if (item is Map)
          Map<String, dynamic>.from(item)
        else
          throw const FormatException('günlük girişi harita olmalı'),
    ];
  }

  /// `'<kutu>/<kapsam>/<kimlik>'` hedefini üretir.
  static String target(String box, String scope, String id) =>
      '$box/$scope/$id';

  /// Hedef bu yürütücünün mü: depo hive ve kutu izci kutusu. Biçim bozuksa
  /// ya da kutu izci değilse null. Kutu izciyse ve kapsam/kimlik bozuksa
  /// FormatException.
  static (String box, String scope, String id)? _route(
    StoreKind store,
    String target,
  ) {
    if (store != StoreKind.hive) return null;
    final String box;
    final String key;
    (box, key) = HiveDataExecutor.parseTarget(target);
    if (!trackerBoxes.contains(box)) return null;
    final i = key.indexOf('/');
    if (i <= 0 || i == key.length - 1) {
      throw FormatException('izci hedefi "kutu/kapsam/kimlik" olmalı: $target');
    }
    final scope = key.substring(0, i);
    final id = key.substring(i + 1);
    // `HiveService._scopedKey` = '<kapsam>::<kimlik>': '::' içeren iki farklı
    // hedef aynı anahtara düşmesin.
    if (scope.contains('::') || id.contains('::')) {
      throw FormatException('izci hedefinde "::" olamaz: $target');
    }
    // Gerçek Hive anahtarı '<kapsam>::<kimlik>' parseTarget'ın denetlediği
    // 'kapsam/kimlik'ten 1 karakter uzundur; 255'i aşarsa put HiveError
    // (Error) atar ve günlük intent'te kalır. Burada FormatException ver.
    if ('$scope::$id'.length > 255) {
      throw const FormatException('izci hedefi anahtarı 255 karakteri aşıyor');
    }
    // Günlük listesi: kapsam başına tek liste; kimlik `journal_entries…`
    // (yazıcı sahibi ekler), kutudaki anahtarı kapsam belirler.
    if (box == journalBox && !id.startsWith(journalListId)) {
      throw const FormatException(
        'günlük hedefi kimliği $journalListId ile başlar',
      );
    }
    return (box, scope, id);
  }

  @override
  Future<Map<String, Object?>?> read(StoreKind store, String target) async {
    final r = _route(store, target);
    if (r == null) return _others.read(store, target);
    if (r.$1 == journalBox) return _journalRead(r.$2);
    final m = HiveService.readTrackerRecordInScope(r.$1, r.$2, r.$3);
    return m == null ? null : Map<String, Object?>.from(m);
  }

  @override
  Future<void> write(
    StoreKind store,
    String target,
    Map<String, Object?> payload,
  ) async {
    final r = _route(store, target);
    if (r == null) return _others.write(store, target, payload);
    if (r.$1 == journalBox) {
      return putJournalListInScope(r.$2, _journalEntries(payload));
    }
    await HiveService.putTrackerRecordInScope(
      r.$1,
      r.$2,
      r.$3,
      Map<String, dynamic>.from(payload),
    );
  }

  @override
  Future<void> delete(StoreKind store, String target) async {
    final r = _route(store, target);
    if (r == null) return _others.delete(store, target);
    if (r.$1 == journalBox) return deleteJournalListInScope(r.$2);
    // NOT: bu adım mezar taşı YAZMAZ (eski yol writeTombstone'u ayrı yazar).
    // delete'i kapıya bağlayan dilim mezar taşını da kapsamalı; yoksa
    // senkron silmeyi iletemez / eski cihaz kaydı geri getirebilir.
    await HiveService.deleteTrackerRecordInScope(r.$1, r.$2, r.$3);
  }

  @override
  Future<void> putJournal(JournalEntry entry) => _others.putJournal(entry);
  @override
  Future<JournalEntry?> getJournal(String journalId) =>
      _others.getJournal(journalId);
  @override
  Future<List<JournalEntry>> journalByStatus(JournalStatus status) =>
      _others.journalByStatus(status);
  @override
  Future<bool> isStepDone(String idempotencyKey, int stepNo) =>
      _others.isStepDone(idempotencyKey, stepNo);
  @override
  Future<void> markStepDone(String idempotencyKey, int stepNo) =>
      _others.markStepDone(idempotencyKey, stepNo);
}
