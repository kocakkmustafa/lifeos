/// LIFE-099c2b1 — kalıcı silme kancası. Kayıt kalıcı silinince, kapının günlüğündeki
/// o kayda ait ters bilgi, kayıt kimliği ve olay zamanı da silinir (L2-031). Çekirdek/özellik katmanı
/// günlük deposunu BİLMEZ; kompozisyon kökü (`lib/app/di`) işleyiciyi bağlar.
/// İşleyici yoksa (test, erken açılış) sessiz geçer; hata silmeyi düşürmez.
library;

import 'dart:async';

import 'package:flutter/foundation.dart';

import 'package:lifeos/core/services/account_switch_barrier.dart';
import 'package:lifeos/core/services/scope_service.dart';

typedef RecordErasureHandler = Future<void> Function(String recordId);

/// L2-039: erasure of [recordId] of one owner (`'guest'` or `'acct:<scope>'`).
typedef RecordOwnedErasureHandler =
    Future<void> Function(String recordId, String ownerRef);

abstract final class RecordErasureHook {
  /// Kompozisyon kökü tarafından bağlanır; null = kapı henüz açılmadı.
  static RecordErasureHandler? handler;

  /// Kompozisyon kökü atar (`writeGateLock` + `recordEraseLockKey`); null =
  /// kilit yok, gövde doğrudan çalışır. Çekirdek domain'e bağımlı olmaz.
  static Future<T> Function<T>(Iterable<String> ids, Future<T> Function() body)?
  locker;

  /// [erased] bu sarmalın içinde çalışır; Recovery aynı kayıt için araya
  /// girip ters bilgiyi işleyemez. Kayıt silme adımı (LIFE-099c2c1) AYRI bir
  /// kilit tutuşudur (kapı commit'i `erase:<kimlik>` anahtarını kendisi alır);
  /// iki adım arasındaki aralığı kalıcı silme işareti korur (yeniden yazım
  /// reddedilir). The lock is re-entrant for the body's own call chain: a gate
  /// write of the same record inside [body] (the mood screen's day cell) does
  /// not wait for its own holder.
  ///
  /// YENİ-66a: gövde hesap değişimi bariyerini tutar; bariyere kilitten ÖNCE
  /// girilir. YENİ-66b: kapı commit'i de bariyeri kilitten önce tutar (aynı
  /// sıra; guard gövdesindeki commit bariyerde iç içe sayılır ve aynı
  /// kimliğin `erase:` kilidini tutanın zincirinde yeniden kullanır). Recovery
  /// kilidi bariyersiz tutar: gövdesi guard çağırmamalı (çağırırsa geçiş
  /// bariyer süresi kadar gecikir ve silme interrupted döner).
  static Future<T> guard<T>(Iterable<String> ids, Future<T> Function() body) {
    final l = locker;
    return AccountSwitchBarrier.hold<T>(
      () => l == null ? body() : l<T>(ids, body),
    );
  }

  /// Kompozisyon kökü atar: verilen kimliklerden günlükte hâlâ izi (kimliği ya
  /// da ters bilgisi) duranlar. null = süzgeç yok (hepsi sayılır).
  static Future<Set<String>> Function(Iterable<String> ids)? pendingFilter;

  /// [ids] içinde günlük izi hâlâ duran kimlikler. Süzgeç yoksa ya da
  /// fırlatırsa güvenli yön: hepsi (süpürme eskisi gibi tam çalışır).
  static Future<Set<String>> pending(Iterable<String> ids) async {
    final f = pendingFilter;
    if (f == null) return ids.toSet();
    try {
      return await f(ids);
    } catch (_) {
      return ids.toSet();
    }
  }

  /// L2-039: bound by the composition root; wins over [handler]. Empties
  /// only the journal rows of the erasing owner (and rows without an owner),
  /// so one account's erasure of an id that another account also uses (a
  /// lifestyle day `lf_<date>`) never empties the other's undo data.
  static RecordOwnedErasureHandler? ownedHandler;

  /// Owner key of the active scope (same form as `ownerRefForScope`).
  static String currentOwnerRef() =>
      ownerRefOfScope(ScopeService.currentScope());

  /// Owner key of [scope] (`'guest'` or `'acct:<scope>'`).
  static String ownerRefOfScope(String scope) =>
      scope == ScopeService.guestScope ? 'guest' : 'acct:$scope';

  /// Kayıt kalıcı silindikten sonra çağrılır. Asla fırlatmaz. [ownerRef]:
  /// owner of the erased record; null = the active scope's (the erasing
  /// callers run inside [guard], which holds the account switch).
  /// [keepCopy]: the record went on in another one (two days joined), only
  /// its undo data goes; the protected copy stays.
  static Future<void> erased(
    String recordId, {
    String? ownerRef,
    bool keepCopy = false,
  }) async {
    final owned = ownedHandler;
    final h = handler;
    final owner = ownerRef ?? currentOwnerRef();
    try {
      if (owned != null) {
        await owned(recordId, owner);
      } else {
        await h?.call(recordId);
      }
    } catch (_) {
      // Ters bilgi temizliği silmeyi engellemez; saklama süresi yine boşaltır.
    }
    if (!keepCopy) await forgotten(recordId, ownerRef: owner);
  }

  /// Bound by the composition root: takes an erased record out of the
  /// protected copy of the old store (L2-045).
  static RecordOwnedErasureHandler? copyHandler;

  /// Bound by the composition root with [copyHandler]: writes down that the
  /// copy will have to lose these records of an owner.
  static Future<void> Function(Iterable<String> ids, String ownerRef)? copyNote;

  /// Called right BEFORE a record goes for good, so that an erasure cut
  /// between the record and its copy is finished at the next start. A record
  /// that stands then, or was written or deleted since, keeps its copy.
  /// [ownerRef] as in [erased]. Never throws.
  static Future<void> erasing(Iterable<String> ids, {String? ownerRef}) async {
    try {
      await copyNote?.call(ids, ownerRef ?? currentOwnerRef());
    } catch (e) {
      debugPrint('record_copy_note: ${e.runtimeType}');
    }
  }

  static const _erasure = #recordErasure;

  /// [erasing], then [write], which takes the record out of its store or puts
  /// there what stands without the erased part (an earlier mood, the rest of
  /// a day). The journal rows [write] makes of [ids] belong to the erasure:
  /// they are no later write of the person. [erased] or [forgotten] follow.
  static Future<T> duringErasure<T>(
    Iterable<String> ids,
    Future<T> Function() write, {
    String? ownerRef,
  }) async {
    final owner = ownerRef ?? currentOwnerRef();
    await erasing(ids, ownerRef: owner);
    return runZoned(
      write,
      zoneValues: {
        _erasure: {
          if (Zone.current[_erasure] case final Set<String> outer) ...outer,
          for (final id in ids) '$owner|$id',
        },
      },
    );
  }

  /// Whether the running write is part of the erasure of [id].
  static bool belongsToErasure(String id, String ownerRef) =>
      switch (Zone.current[_erasure]) {
        final Set<String> ids => ids.contains('$ownerRef|$id'),
        _ => false,
      };

  /// Bound by the composition root, for a list whose journal rows name the
  /// list and not its entry: the write [journalId] took the entry [id] out,
  /// and can still be undone. Without it the copy keeps the entry.
  static Future<void> Function(String id, String ownerRef, String journalId)?
  takenNote;

  /// Bound with [takenNote]: these entries are (about to be) in the list again.
  static Future<void> Function(Set<String> ids, String ownerRef)? standsNote;

  /// [takenNote]; never throws.
  static Future<void> taken(String id, String ownerRef, String journalId) =>
      _told(() async => takenNote?.call(id, ownerRef, journalId));

  /// [standsNote]; never throws.
  static Future<void> stands(Set<String> ids, String ownerRef) =>
      _told(() async => standsNote?.call(ids, ownerRef));

  /// Bound by the composition root, for a store that deletes past the gate:
  /// no journal row tells of it. [place]: `hive/<box>` or `drift/<table>`.
  static Future<void> Function(String place, String id, String ownerRef)?
  leftNote;

  /// Bound with [leftNote]: the record is there again.
  static Future<void> Function(String place, String id, String ownerRef)?
  backNote;

  /// Called right BEFORE the person's ordinary deletion takes the record [id]
  /// out of such a store. Its copy waits for the undo time like every other.
  /// Not for a move, a repair or a restore: what these miss is lost, not
  /// deleted, and its copy stays. Never throws.
  static Future<void> left(String place, String id, String ownerRef) =>
      _told(() async => leftNote?.call(place, id, ownerRef));

  /// Called after the record [id] was written there. Never throws.
  static Future<void> back(String place, String id, String ownerRef) =>
      _told(() async => backNote?.call(place, id, ownerRef));

  static Future<void> _told(Future<void> Function() body) async {
    try {
      await body();
    } catch (e) {
      debugPrint('record_copy_note: ${e.runtimeType}');
    }
  }

  /// For what is erased for good without undo data of its own (the sentence a
  /// record was told in, a remembered fact): only the copy is cleaned.
  /// [erased] calls it itself. Never throws.
  static Future<void> forgotten(String id, {required String ownerRef}) async {
    try {
      await copyHandler?.call(id, ownerRef);
    } catch (e) {
      debugPrint('record_copy_forget: ${e.runtimeType}');
    }
  }
}
