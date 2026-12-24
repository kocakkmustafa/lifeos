import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/guest_data_claim.dart';
import 'package:lifeos/core/storage/scope_key_move.dart';
import 'package:lifeos/core/storage/people_card_keys.dart';

/// LIFE-249: günlük listesi (ana kutudaki `journal_entries`) HESABA bağlıdır.
///
/// Liste `<scope>::journal_entries` anahtarında durur; okuma/yazma/dışa
/// aktarım yalnız geçerli kapsamınkini görür. Eski kapsamsız `journal_entries`
/// anahtarı etkin hesaba bir kez taşınır (yaz, oku, eşitse sil; silme yok).
/// Misafir kaydı yalnız `guest::` altında durur; ilk hesaba taşıma LIFE-247.
class JournalStore {
  JournalStore._();

  static const String baseKey = 'journal_entries';
  static const String flagKey = 'journalScopeAdopted';
  static const String adoptedByKey = 'journalAdoptedBy';

  /// Silmeden korunan (kuruluma ait) sahiplenme işaretleri.
  static const Set<String> metaFlagKeys = {flagKey, adoptedByKey};

  static String key(String scope) => '$scope::$baseKey';

  /// Ana kutu anahtarı günlük listesi mi (kapsamsız eski ya da kapsamlı)?
  static bool isJournalKey(Object? k) {
    final s = k.toString();
    return s == baseKey || s.endsWith('::$baseKey');
  }

  /// Dışa aktarım süzgeci: günlük anahtarı yalnız [scope]'unsa dökülür.
  static bool ownedBy(String scope, Object? k) =>
      !isJournalKey(k) || k.toString() == key(scope);

  /// [scope]'un günlük listesi (ham kopya).
  static List<Map<String, dynamic>> read(Box<dynamic> box, String scope) {
    final raw = box.get(key(scope));
    if (raw is! List) return const [];
    return [
      for (final item in raw)
        if (item is Map) Map<String, dynamic>.from(item),
    ];
  }

  /// İçeriği dolu girişlerin `YYYY-MM-DD` günleri (streak kaynağı).
  static List<String> dateKeys(List<Map<String, dynamic>> entries) {
    final out = <String>{};
    for (final map in entries) {
      if ((map['content'] as String? ?? '').trim().isEmpty) continue;
      final d = DateTime.tryParse(map['date'] as String? ?? '');
      if (d == null) continue;
      out.add(
        '${d.year.toString().padLeft(4, '0')}-'
        '${d.month.toString().padLeft(2, '0')}-'
        '${d.day.toString().padLeft(2, '0')}',
      );
    }
    return out.toList();
  }

  /// Yalnız bu hesabın günlük listesini siler; silinen sayı (0/1).
  static Future<int> deleteScope(Box<dynamic> box, String scope) async {
    if (!box.containsKey(key(scope))) return 0;
    await box.delete(key(scope));
    if (box.containsKey(key(scope))) throw StateError('journal survived');
    return 1;
  }

  static Future<void> _tail = Future<void>.value();

  /// Depo yeniden başlarken yarıda kalmış çağrı yenilerini bekletmesin.
  static void resetQueue() => _tail = Future<void>.value();

  /// Kapsamsız eski günlüğü etkin hesaba bir kez taşır. Hive hazır değilse
  /// hiçbir şey yapılmaz, işaret konmaz. Hedefte farklı kayıt varsa hedef
  /// korunur, eski anahtar silinmez ([ScopeKeyMove.moveKey]). Kapsam, zincirde
  /// kendi sırası gelince (her `await`ten önce) yakalanır.
  static Future<void> adopt({
    String? scope,
    required bool ready,
    required Map<String, dynamic>? Function() readMeta,
    required Future<void> Function(Map<String, dynamic>) writeMeta,
    required Box<dynamic> Function() box,
    required void Function() notify,
  }) {
    // [scope] verilmezse ÇAĞRI ANINDAKİ kapsam yakalanır (LIFE-247).
    final target = scope ?? ScopeService.currentScope();
    final next = _tail.then((_) async {
      if (!ready) return;
      try {
        final meta = readMeta() ?? <String, dynamic>{};
        final scope = target;
        final legacyDone = meta[flagKey] == true;
        const units = [GuestDataClaim.journalUnit];
        if (legacyDone && !GuestDataClaim.mayClaim(meta, scope, units)) return;
        if (!legacyDone) {
          final moved = await ScopeKeyMove.moveKey(box(), baseKey, key(scope));
          final fresh = readMeta() ?? <String, dynamic>{};
          final claimState = fresh[GuestDataClaim.metaKey];
          await writeMeta({
            ...fresh,
            flagKey: true,
            adoptedByKey: scope,
            // Önyükleme göçü oturum geri yüklenmeden, misafir kapsamında
            // koşabilir: yükseltme öncesi günlük misafir verisi DEĞİLDİR;
            // geçici alındığı işaretlenir, ilk gerçek hesap onu alır.
            if (moved && scope == ScopeService.guestScope)
              GuestDataClaim.metaKey: {
                if (claimState is Map) ...Map<String, dynamic>.from(claimState),
                GuestDataClaim.journalLegacyField: true,
              },
          });
        }
        // Misafir günlüğü: karar profil adımında verilir; ana kutu karara
        // girmez (kutuda günlük dışı kapsamlı anahtarlar da var).
        await GuestDataClaim.claim(
          scope: scope,
          unit: GuestDataClaim.journalUnit,
          boxes: [box()],
          onlyBaseKey: baseKey,
          forceMove: GuestDataClaim.journalLegacyInGuest(
            readMeta() ?? <String, dynamic>{},
          ),
          readMeta: readMeta,
          writeMeta: writeMeta,
        );
        notify();
      } catch (e) {
        debugPrint('JournalStore: adoption deferred: $e');
      }
    });
    _tail = next.catchError((Object _) {});
    return next;
  }
}

/// The owner keys of the main box an account erasure removes: the journal
/// and the people cards. Both are tried; the first failure is thrown after.
abstract final class MainBoxOwnerKeys {
  static Future<int> deleteScope(Box<dynamic> box, String scope) async {
    var n = 0;
    Object? failure;
    StackTrace? trace;
    for (final erase in [
      JournalStore.deleteScope,
      PeopleCardKeys.deleteScope,
    ]) {
      try {
        n += await erase(box, scope);
      } catch (e, st) {
        failure ??= e;
        trace ??= st;
      }
    }
    if (failure != null) Error.throwWithStackTrace(failure, trace!);
    return n;
  }
}
