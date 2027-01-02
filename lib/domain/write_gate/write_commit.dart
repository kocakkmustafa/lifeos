/// `commit` ve geri alma mantığı (Dayanak LIFE-099 §2).
///
/// Sıra: (1) günlük `intent` (önceki değerler opak `inverseEnc` içinde),
/// (2) adımlar idempotencyKey+adımNo ile idempotent, (3) `applied`. Adım
/// hatasında ters plan uygulanır, günlük `rolledBack` (telafi de patlarsa
/// `failed`). `Error` (ör. süreç çökmesi benzetimi) yakalanmaz: yarım kalan
/// `intent` satırını `Recovery.run` kapatır. Recovery yalnız `journal:` ve
/// kayıt silme kilidini alır (`rec:` hedef kilidini almaz); araya yeni
/// yazım girmişse geri alma o hedefe dokunmaz (koşullu geri alma, aşağıda).
/// Sürdürme yalnız günlüğe birebir uyan planla yapılır; uymayan plan çalışmaz,
/// günlük plansız geri alınır.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:lifeos/domain/write_gate/inverse_cipher.dart';
import 'package:lifeos/domain/write_gate/item_list_undo.dart';
import 'package:lifeos/domain/write_gate/confirmed_entry_hook.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart'
    show UndoResult, UndoStatus;
import 'package:lifeos/domain/write_gate/store_executor.dart';
import 'package:lifeos/domain/write_gate/undo_versions.dart';
import 'package:lifeos/domain/write_gate/write_gate.dart';
import 'package:lifeos/domain/write_gate/write_lock.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// Opak ters-bilgi: adım başına {stepNo, store, target, prior, written}.
/// Önceki değer yalnız burada durur. Bu işlev düz kodlamadır; yürütücü bir
/// [InverseCipher] taşıyorsa commit bu baytı yazmadan önce mühürler (AES-GCM,
/// LIFE-099c1). `written` = planın bu hedefe yazdığı durumun parmak izi
/// (write için yük, delete için null). `written` alanı YOKSA (eski satır)
/// geri alma eski davranışı sürdürür: koşulsuz `prior` geri yazılır.
Uint8List encodeInverse(List<Map<String, Object?>> entries) =>
    Uint8List.fromList(utf8.encode(jsonEncode(entries)));

/// Her biçim hatası FormatException olarak atılır (Error sızmaz); tüm girdiler
/// yan etkiden ÖNCE doğrulanır.
List<Map<String, Object?>> decodeInverse(Uint8List bytes) {
  if (bytes.isEmpty) return [];
  try {
    final out = <Map<String, Object?>>[];
    for (final e in jsonDecode(utf8.decode(bytes)) as List) {
      final m = Map<String, Object?>.from(e as Map);
      StoreKind.values.byName(m['store']! as String);
      m['target']! as String;
      final p = m['prior'];
      if (p != null) m['prior'] = Map<String, Object?>.from(p as Map);
      final w = m['written'];
      if (w != null) m['written'] = Map<String, Object?>.from(w as Map);
      final items = m['items'];
      if (items != null) items as String;
      out.add(m);
    }
    return out;
  } on FormatException {
    rethrow;
  } on Object catch (e) {
    throw FormatException('bozuk inverseEnc: ${e.runtimeType}');
  }
}

/// Geri alma, hedefin şimdiki durumu ne `prior` ne de planın yazdığı durum
/// olduğunda atılır: araya başka bir yazım girmiştir, o hedefe dokunulmaz.
/// Ön denetimde depo okunamadı (geçici hata). Araya girme DEĞİLDİR: çağıranlar
/// günlük satırına dokunmaz (intent/compensating kalır, yeniden denenir).
class StoreReadFailure implements Exception {
  const StoreReadFailure();
  @override
  String toString() => 'StoreReadFailure';
}

class RollbackInterference implements Exception {
  final List<String> targets;
  const RollbackInterference(this.targets);
  @override
  String toString() => 'RollbackInterference: ${targets.join(', ')}';
}

bool _deepEq(Object? a, Object? b) {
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

/// Durum karşılaştırması: iki zarfta da int `revision` ve `recordedAt` varsa
/// (id ile birlikte) bunlar yeter: depo yükü normalize etse bile (ör. alan
/// sırası/ek alan) parmak izi sağlam kalır. Yoksa (ör. brain yükü) tam eşitlik.
bool _sameState(Map<String, Object?>? a, Map<String, Object?>? b) {
  if (a == null || b == null) return a == null && b == null;
  if (a['revision'] is int &&
      a['recordedAt'] is int &&
      b['revision'] is int &&
      b['recordedAt'] is int) {
    return a['revision'] == b['revision'] &&
        a['recordedAt'] == b['recordedAt'] &&
        a['id'] == b['id'];
  }
  return _deepEq(a, b);
}

/// Günlükteki ters bilgiyi açar ve çözer (LIFE-099c1): yürütücü bir
/// [InverseCipher] taşıyorsa mühür açılır (anahtar yoksa
/// [InverseKeyUnavailableException], geçici). Boş bayt + adımlı plan =
/// saklama süresi dolmuş/silinmiş: sessizce geri alınmış sayılmaz (intent
/// satırında ters bilgi hep dolu; Recovery etkilenmez) → FormatException.
Future<List<Map<String, Object?>>> _openInverse(
  StoreExecutor ex,
  JournalEntry j,
) async {
  var bytes = j.inverseEnc;
  final cipher = inverseCipherOf(ex);
  if (bytes.isEmpty && j.stepCount > 0) {
    throw const FormatException('geri alınamaz: ters bilgi yok');
  }
  if (cipher != null && bytes.isNotEmpty) {
    bytes = await cipher.open(
      bytes,
      journalId: j.journalId,
      schemaVersion: j.schemaVersion,
    );
  }
  return decodeInverse(bytes);
}

enum _TargetState { prior, written, interfered }

/// L2-156 ([ItemListUndo]): the items of [field] in [m], by id.
Map<Object?, Object?> _itemsById(Map<String, Object?>? m, String field) {
  final list = m?[field];
  return {
    if (list is List)
      for (final x in list)
        if (x is Map && x['id'] != null) x['id']: x,
  };
}

/// The ids a write changed (added, changed or taken out) in [field], each
/// with its state in [current].
Map<Object?, _TargetState> _itemStates(
  Map<String, Object?> e,
  Map<String, Object?>? current,
) {
  final field = e['items']! as String;
  final p = _itemsById(e['prior'] as Map<String, Object?>?, field);
  final w = _itemsById(e['written'] as Map<String, Object?>?, field);
  final c = _itemsById(current, field);
  return {
    for (final id in {...p.keys, ...w.keys})
      if (!_deepEq(p[id], w[id]))
        id: _deepEq(c[id], p[id])
            ? _TargetState.prior
            : _deepEq(c[id], w[id])
            ? _TargetState.written
            : _TargetState.interfered,
  };
}

/// One state for an item-wise entry: interfered if one item is, prior if
/// every item is back, else written.
_TargetState _itemsState(Map<String, Object?> e, Map<String, Object?>? now) {
  final states = _itemStates(e, now).values;
  if (states.contains(_TargetState.interfered)) return _TargetState.interfered;
  if (states.every((s) => s == _TargetState.prior)) return _TargetState.prior;
  return _TargetState.written;
}

/// What an item-wise entry puts back: the list as it is now with each item
/// the write changed (and that still stands as written) set back to its
/// prior value in place (taken out if it had none; put back at the end if
/// the write had taken it out). Null: the record had no value before and
/// no item is left (deleted).
Map<String, Object?>? _revertItems(
  Map<String, Object?> e,
  Map<String, Object?>? current,
) {
  final field = e['items']! as String;
  final p = _itemsById(e['prior'] as Map<String, Object?>?, field);
  final ids = {
    for (final s in _itemStates(e, current).entries)
      if (s.value == _TargetState.written) s.key,
  };
  final out = <Object?>[];
  final placed = <Object?>{};
  final list = current?[field];
  for (final x in list is List ? list : const []) {
    final id = x is Map ? x['id'] : null;
    if (id == null || !ids.contains(id)) {
      out.add(x);
    } else if (p[id] != null) {
      out.add(p[id]);
      placed.add(id);
    }
  }
  for (final id in ids) {
    if (!placed.contains(id) && p[id] != null) out.add(p[id]);
  }
  if (e['prior'] == null && out.isEmpty) return null;
  return {...?current, field: out};
}

/// Girdiyi sınıflar (yalnız `written` alanı olan girdiler; yoksa eski satır:
/// koşulsuz `written` sayılır). `prior` önce denenir (adım uygulanmamış ya da
/// zaten geri alınmış).
/// [stamps]: fields a written state may differ in ([UndoVersions]).
Future<_TargetState> _classify(
  StoreExecutor ex,
  Map<String, Object?> e, {
  Set<String> stamps = const {},
}) async {
  if (!e.containsKey('written')) return _TargetState.written;
  final store = StoreKind.values.byName(e['store']! as String);
  final Map<String, Object?>? current;
  try {
    current = await ex.read(store, e['target']! as String);
  } on Exception {
    throw const StoreReadFailure();
  }
  if (e['items'] is String) return _itemsState(e, current);
  if (_sameState(current, e['prior'] as Map<String, Object?>?)) {
    return _TargetState.prior;
  }
  if (_sameState(current, e['written'] as Map<String, Object?>?)) {
    return _TargetState.written;
  }
  final written = e['written'] as Map<String, Object?>?;
  if (stamps.isNotEmpty && current != null && written != null) {
    // A version read back from a sync names its empty fields too.
    Map<String, Object?> plain(Map<String, Object?> m) =>
        {...m}..removeWhere((field, v) => v == null || stamps.contains(field));
    if (_sameState(plain(current), plain(written))) return _TargetState.written;
  }
  return _TargetState.interfered;
}

/// Ortak ön denetim (geri alma ve satırı sürdüren ileri tamamlama): TÜM
/// hedefleri okuyup sınıflar; araya girilmiş hedeflerin listesini döner
/// (boş = temiz). Hep-ya-hiç: tek hedef bile araya girilmişse çağıranlar
/// HİÇBİR hedefe yazmaz.
/// Sınırlar (belgeli): (1) Recovery `rec:` hedef kilidini almaz, okuma ile
/// yazma arasında başka bir commit'in yazımı girebilir (TOCTOU); kalıcı silme
/// ise kayıt silme kilidiyle serileşir (LIFE-099 c2b2). (2) Drift parmak izi revision+recordedAt+id'dir:
/// aynı ms'de sil+yeniden oluştur (revision 1) ayırt edilemez. (3) brain yükü
/// yalnız {kind, localDay}'dir; aynı değeri yazan araya giren yazım ayırt
/// edilemez, bu yüzden denetim hedefler arası hep-ya-hiçtir.
/// Ters bilgisi boş adımlı satırda ileri tamamlama YOKTUR: `runSteps(resume)`
/// satırı kalıcı failed yapar (`eraseRecordTrace` sonrası yeniden yazım yok).
Future<List<String>> inverseConflicts(StoreExecutor ex, JournalEntry j) async {
  final bad = <String>[];
  // Ters bilgisi boş satırda parmak izi yok: burada denetim yok. Sürdürmede
  // boş ters bilgili adımlı satır `runSteps`te 'ters bilgi silinmiş' ile
  // durur; ileri tamamlanmaz.
  if (j.inverseEnc.isEmpty) return bad;
  for (final e in await _openInverse(ex, j)) {
    if (await _classify(ex, e) == _TargetState.interfered) {
      bad.add('${e['store']}/${e['target']}');
    }
  }
  return bad;
}

/// Günlükteki opak ters-bilgiden geri alır (plan gerekmez). Önce TÜM hedefler
/// okunup sınıflanır; biri bile araya girilmişse (şimdiki durum ne `prior` ne
/// `written`) HİÇBİR hedefe yazılmaz, [RollbackInterference] atılır (satır
/// `failed`). Hepsi temizse `prior` durumundakiler atlanır, `written`
/// durumundakiler son adım önce geri yazılır. `written` alanı olmayan eski
/// satırda koşulsuz eski davranış. Bozuk bilgi FormatException atar.
Future<void> rollbackFromInverse(StoreExecutor ex, JournalEntry j) async {
  final entries = (await _openInverse(ex, j)).reversed.toList();
  final states = [for (final e in entries) await _classify(ex, e)];
  final bad = [
    for (var i = 0; i < entries.length; i++)
      if (states[i] == _TargetState.interfered)
        '${entries[i]['store']}/${entries[i]['target']}',
  ];
  if (bad.isNotEmpty) throw RollbackInterference(bad);
  for (var i = 0; i < entries.length; i++) {
    if (states[i] == _TargetState.prior) continue;
    final store = StoreKind.values.byName(entries[i]['store']! as String);
    final target = entries[i]['target']! as String;
    final prior = entries[i]['items'] is String
        ? _revertItems(entries[i], await ex.read(store, target))
        : entries[i]['prior'] as Map<String, Object?>?;
    if (prior == null) {
      await ex.delete(store, target);
    } else {
      await ex.write(store, target, prior);
    }
  }
}

Future<void> _applyStep(StoreExecutor ex, WritePlan plan, WriteStep s) async {
  if (await ex.isStepDone(plan.idempotencyKey, s.stepNo)) return;
  if (s.op == WriteOp.delete) {
    await ex.delete(s.store, s.target);
  } else {
    await ex.write(s.store, s.target, s.payload);
  }
  await ex.markStepDone(plan.idempotencyKey, s.stepNo);
}

/// Telafi: önce `compensating` yazılır (Recovery bu durumdaki satırı HER
/// ZAMAN geri alır, ileri tamamlamaz), sonra geri alınır, sonra `rolledBack`.
Future<void> compensate(StoreExecutor ex, JournalEntry stale) async {
  // Recovery satırı listelemeyle başta okur; araya kalıcı silme girmiş olabilir.
  // Geri almadan önce satır yeniden okunur: ters bilgi silinmişse (boş +
  // adımlı) depoya HİÇBİR ŞEY yazılmaz, satır kalıcı failed olur (silinmiş
  // veri `prior` ile dirilmez). Satır yoksa (günlük satırı silinmez; yalnız
  // bayt boşaltılır) dokunulmaz: bayat satırla yeniden oluşturup geri almayız.
  // Recovery çağrısında bu yol kayıt silme kilidi altındadır (LIFE-099 c2b2);
  // silme + kanca aynı kilitle serileştiği için yeniden okuma ile geri alma
  // arasına kalıcı silme giremez.
  final j = await ex.getJournal(stale.journalId);
  if (j == null) {
    throw const FormatException('geri alınamaz: günlük satırı yok');
  }
  if (j.inverseEnc.isEmpty && j.stepCount > 0) {
    await ex.putJournal(j.copyWith(status: JournalStatus.failed));
    throw const FormatException('geri alınamaz: ters bilgi silinmiş');
  }
  await ex.putJournal(j.copyWith(status: JournalStatus.compensating));
  await rollbackFromInverse(ex, j);
  await ex.putJournal(j.copyWith(status: JournalStatus.rolledBack));
}

Future<WriteResult> _rollback(
  StoreExecutor ex,
  WritePlan plan,
  JournalEntry intent, {
  String error = 'adım hatası',
}) async {
  try {
    await compensate(ex, intent);
    return WriteResult(
      status: WriteStatus.rolledBack,
      journalId: intent.journalId,
      error: error,
    );
  } on InverseKeyUnavailableException {
    // Geçici anahtar hatası: satır compensating kalır, sonra yeniden denenir.
    return WriteResult(
      status: WriteStatus.failed,
      journalId: intent.journalId,
      error: 'anahtar yok',
    );
  } on StoreReadFailure {
    // Geri alma ön denetiminde okuma hatası: satır (compensating) kalır,
    // Recovery sonra geri alır.
    return WriteResult(
      status: WriteStatus.failed,
      journalId: intent.journalId,
      error: 'okuma hatası',
    );
  } on Exception {
    try {
      await ex.putJournal(intent.copyWith(status: JournalStatus.failed));
    } on Exception {
      // Günlük deposu da yazılamıyor: satır olduğu gibi (intent/compensating)
      // kalır; dürüst `failed` sonucu yine de döner. Kilit commitPlan'ın
      // finally'sinde bırakılır; sonradan Recovery bu satırı işler.
    }
    return WriteResult(
      status: WriteStatus.failed,
      journalId: intent.journalId,
      error: 'telafi hatası',
    );
  }
}

/// Günlüğün ters bilgisi ile planın adımları birebir uyuşuyor mu: aynı sayıda
/// ve sırada; her çiftte stepNo, depo ve hedef aynı; girdide `written` anahtarı
/// VAR ve planın yazacağı durumla (write: yük, delete: null) derin eşit.
/// `written` anahtarı olmayan eski satır doğrulanamaz: uyuşmaz sayılır. Bozuk
/// ters bilgi FormatException atar. Ters bilgi mühürlüyse [_openInverse] ile
/// açılır (LIFE-099c1; anahtar yoksa [InverseKeyUnavailableException],
/// geçici). Ters bilgisi boş adımlı satır doğrulanamaz: FormatException
/// (`_openInverse`) → kalıcı failed; silinmiş/süresi dolmuş veri yeniden
/// yazılmaz.
Future<bool> _planMatchesIntent(
  StoreExecutor ex,
  WritePlan plan,
  JournalEntry intent,
) async {
  final entries = await _openInverse(ex, intent);
  if (entries.length != plan.steps.length) return false;
  for (var i = 0; i < entries.length; i++) {
    final e = entries[i];
    final s = plan.steps[i];
    if (e['stepNo'] != s.stepNo ||
        e['store'] != s.store.name ||
        e['target'] != s.target ||
        !e.containsKey('written')) {
      return false;
    }
    final expected = s.op == WriteOp.delete ? null : s.payload;
    if (!_deepEq(e['written'], expected)) return false;
  }
  return true;
}

/// Planı ileri doğru tamamlar (commit ve Recovery ortak yolu). `resume` true
/// ise (mevcut `intent` satırı sürdürülüyor: Recovery planlı yol ve commit
/// sürdürme) önce plan günlükle [_planMatchesIntent] ile doğrulanır: sürdürme
/// yalnız günlüğe birebir uyan planla olur; uymazsa (ör. çökme sonrası taze
/// üretilmiş, farklı zaman damgalı plan) yeni plan HİÇ yürütülmez, özgün günlük
/// plansız (opak ters bilgiden) geri alınır: `rolledBack`. Sonra adımlardan
/// ÖNCE [inverseConflicts] denetimi yapılır; araya girilmiş
/// hedef varsa (ya da denetim okunamazsa/bozuksa) hiçbir şey yazılmadan satır
/// `failed` olur. Yeni intent'te (resume=false) denetim yok: ön koşul zaten
/// kilit içinde denetlenmiştir.
///
/// YENİDEN DENEME SİNYALİ: çökme sonrası aynı idempotency anahtarıyla meşru
/// yeniden deneme, plan yeniden üretildiği için genellikle yalnız zaman
/// damgasıyla (recordedAt) farklıdır; bu artık uyuşmazlık sayılır ve
/// `rolledBack` + error 'plan günlükle uyuşmuyor' döner. Günlük kalıcı
/// `rolledBack` olduğundan aynı anahtarla sonraki denemeler `duplicate`
/// `rolledBack` alır. Çağıran bunu, işi YENİ bir idempotency anahtarıyla
/// yeniden gönderme sinyali saymalıdır. (`written` anahtarı olmayan eski
/// satır da doğrulanamadığı için bu yolla geri alınır.)
Future<WriteResult> runSteps(
  StoreExecutor ex,
  WritePlan plan,
  JournalEntry intent, {
  bool resume = false,
}) async {
  if (resume) {
    String? why; // null = temiz
    var mismatch = false;
    try {
      // Ters bilgi silinmiş (kalıcı silme) adımlı satır: silinmiş kaydı
      // YENİDEN YAZMAYIZ; satır kalıcı failed (plan denetiminden ÖNCE: boş
      // ters bilgide geri alma da yok).
      if (intent.inverseEnc.isEmpty && intent.stepCount > 0) {
        why = 'ters bilgi silinmiş';
      } else if (!await _planMatchesIntent(ex, plan, intent)) {
        mismatch = true;
      } else if ((await inverseConflicts(ex, intent)).isNotEmpty) {
        why = 'araya yazım girdi';
      }
    } on StoreReadFailure {
      // Geçici depo hatası: satıra DOKUNULMAZ (intent kalır, sonraki açılışta
      // Recovery yeniden dener); hiçbir şey yazılmadı.
      return WriteResult(
        status: WriteStatus.failed,
        journalId: intent.journalId,
        error: 'okuma hatası',
      );
    } on InverseKeyUnavailableException {
      // Geçici anahtar hatası (LIFE-099c1): satıra DOKUNULMAZ, intent kalır.
      return WriteResult(
        status: WriteStatus.failed,
        journalId: intent.journalId,
        error: 'anahtar yok',
      );
    } on Exception {
      // Bozuk ters bilgi (FormatException) kalıcıdır: yeniden denemek işe
      // yaramaz, satır failed (önceki davranış korunur).
      why = 'bozuk ters bilgi';
    }
    if (mismatch) {
      // Yeni plan yürütülmez; özgün günlük plansız, opak ters bilgiden geri
      // alınır (koşullu, hep-ya-hiç).
      return _rollback(ex, plan, intent, error: 'plan günlükle uyuşmuyor');
    }
    if (why != null) {
      // Araya girmede A'nın daha önce yazdığı kısmi adımlar BİLİNÇLİ olarak
      // korunur (telafi yok): geri almak araya giren yazımı ezebilir.
      try {
        await ex.putJournal(intent.copyWith(status: JournalStatus.failed));
      } on Exception {
        // satır intent kalır; dürüst failed yine döner
      }
      return WriteResult(
        status: WriteStatus.failed,
        journalId: intent.journalId,
        error: why,
      );
    }
  }
  try {
    for (final s in plan.steps) {
      await _applyStep(ex, plan, s);
    }
    // `applied` işaretleme de hata yoluna dahildir: başarısızsa iki depo
    // yazımı kalıcı bırakılmaz, telafi (çağıran kilidi içinde) çalışır.
    await ex.putJournal(intent.copyWith(status: JournalStatus.applied));
  } on Exception {
    return _rollback(ex, plan, intent);
  }
  return WriteResult(status: WriteStatus.applied, journalId: intent.journalId);
}

/// Kilit anahtarları: günlük kimliği (aynı idempotencyKey) ve her adımın
/// hedefi (aynı kayıt). Sıralı alım KeyedFifoLock içindedir. `erase:` anahtarı
/// kalıcı silmeyle (silme + ters bilgi boşaltma) commit'i serileştirir; silinmiş
/// içerikli ters bilgi günlüğe yazılıp kayıt yeniden oluşturulamaz. A commit
/// inside a guard body of the same record (its own call chain) does not wait
/// for that body: the lock is re-entrant there.
Set<String> _lockKeys(WritePlan plan) => {
  ...journalEraseLockKeys(plan.journal.recordId),
  'journal:${plan.journal.journalId}',
  for (final s in plan.steps) 'rec:${s.store.name}/${s.target}',
};

/// Kilitli commit. Yarım kalmış (`intent`) satırla aynı anahtarla yeniden
/// çağrıda plan günlükle uyuşmazsa sonuç `rolledBack` ('plan günlükle
/// uyuşmuyor') olur; sonraki denemeler `duplicate rolledBack` alır ve çağıran
/// bunu YENİ idempotency anahtarıyla yeniden gönderme sinyali sayar
/// (bkz. [runSteps]). Notlar: (a) `Recovery.run` satır başına `journal:<id>` + kayıt silme kilidini alır
/// (`rec:` hedef kilidini ALMAZ) ve satırı kilitte yeniden okur; telafi/işaret
/// yazılamayıp satırı intent/compensating kalmış bir commit'in ardından aynı
/// hedefe başka bir commit başarılı olabilir. Bu yüzden geri alma koşulludur
/// (bkz. [rollbackFromInverse]): hedef `prior` ya da planın yazdığı durumda
/// değilse Recovery ona dokunmaz, satır `failed` olur; yeni yazım ezilmez.
/// (b) delete'te revizyon/varlık, ownerRef/kind denetimi YOKTUR (bilinçli:
/// silme idempotenttir; plan yalnız türün sözlükte ve sahibin boş olmadığını
/// denetler). (c) Saat geri alınırsa (yeni recordedAt < saklı) update
/// reddedilir; eşitlik kabul edilir. (d) YENİ-66b: commit'in tamamı hesap
/// değişimi bariyerini tutar ([WriteGateBarrier]; kilitten ÖNCE): süren commit
/// bitmeden kapsam değişmez, kapı kapalıyken gelen commit geçiş uygulanınca
/// başlar. Plan hedefleri kapsamı açıkça taşıdığından bekleyen commit planın
/// kapsamına yazar (etkin hesaba değil). Recovery bariyere girmez.
Future<WriteResult> commitPlan(WritePlan plan, StoreExecutor ex) {
  Future<WriteResult> locked() => writeGateLock.synchronized(
    _lockKeys(plan),
    () => _commitLocked(plan, ex),
  );
  final hold = WriteGateBarrier.hold;
  return (hold == null ? locked() : hold<WriteResult>(locked)).then((r) {
    ConfirmedEntryHook.afterCommit(plan.journal, r);
    return r;
  });
}

/// Kilit içinde: depodaki güncel revizyon planın beklediğiyle uyuşmalı
/// (create: kayıt yok; update: revizyon eşit). Uyuşmazsa hiçbir şey yazılmaz.
Future<WriteResult?> _preconditionConflict(
  WritePlan plan,
  StoreExecutor ex,
) async {
  final op = plan.journal.op;
  if (op == WriteOp.delete) return null;
  final drift = plan.steps.where((s) => s.store == StoreKind.drift);
  if (drift.isEmpty) {
    // Hive-yalnız plan (planHive): yalnız create var olan kaydı ezemez.
    // update/delete davranışı değişmez (revizyon denetimi yok).
    final hive = plan.steps.where((s) => s.store == StoreKind.hive).toList();
    if (op == WriteOp.create && hive.length == 1) {
      final existing = await ex.read(StoreKind.hive, hive.first.target);
      if (existing != null) {
        return WriteResult(
          status: WriteStatus.rejected,
          journalId: plan.journal.journalId,
          error: 'çakışma',
        );
      }
    }
    return null;
  }
  final current = await ex.read(StoreKind.drift, drift.first.target);
  final bool ok;
  if (op == WriteOp.create) {
    ok = current == null;
  } else {
    final rev = current?['revision'];
    // Kimlik/sahip/tür saklı zarfla aynı kalmalı (validateTransition'ın
    // identityChanged kuralı; saklı zarf gerçek önceki zarftır).
    final next = drift.first.payload;
    final storedAt = current?['recordedAt'];
    final nextAt = next['recordedAt'];
    final notOlder = storedAt is! int || (nextAt is int && nextAt >= storedAt);
    final sameIdentity =
        notOlder &&
        current != null &&
        current['id'] == next['id'] &&
        current['ownerRef'] == next['ownerRef'] &&
        current['kind'] == next['kind'];
    ok = rev is int && rev == plan.expectedRevision && sameIdentity;
  }
  if (ok) return null;
  return WriteResult(
    status: WriteStatus.rejected,
    journalId: plan.journal.journalId,
    error: 'çakışma',
  );
}

/// `error` of a write whose idempotency key was used for another record.
const kKeyOfOtherRecord = 'anahtar başka kayıtta';

/// `error` of a write whose idempotency key was used by another owner.
const kKeyOfOtherOwner = 'anahtar başka sahipte';

/// `error` of a write refused because a cut write of the same record could
/// not be resolved (key missing, store unreadable): nothing was written.
const kOpenStepOfRecord = 'kayıtta açık adım';

/// Under the record's lock (`recordEraseLockKey`, also taken by Recovery):
/// every `intent` or `compensating` row of the plan's record is rolled back
/// like Recovery does without a plan (conditional on the target still being
/// as that write left it; an interfered target makes the row `failed` and
/// writes nothing). Null: none left open. A row that stays open (key or
/// store not readable now) refuses this write.
Future<WriteResult?> _resolveOpenRowsOf(
  StoreExecutor ex,
  String recordId,
  String selfId,
  String ownerRef,
) async {
  if (recordId.isEmpty) return null;
  final ids = recordIdsOfJournal(recordId);
  final List<JournalEntry> open;
  try {
    open = [
      for (final st in const [JournalStatus.intent, JournalStatus.compensating])
        for (final j in await ex.journalByStatus(st))
          // Only the writer's own rows and rows without an owner: a row of
          // another owner (an id every account uses, `lf_<date>`) is left to
          // Recovery and never blocks this write.
          if (recordIdsOfJournal(j.recordId).any(ids.contains) &&
              j.journalId != selfId &&
              (j.ownerRef == ownerRef || j.ownerRef.isEmpty))
            j,
    ];
  } on Exception {
    return WriteResult(
      status: WriteStatus.failed,
      journalId: selfId,
      error: 'okuma hatası',
    );
  }
  for (final o in open) {
    // A cut write that also changed records this write holds no lock of:
    // Recovery rolls it back under all of them, and this write, made from
    // the state before that, must not stand over it.
    if (!ids.containsAll(recordIdsOfJournal(o.recordId))) {
      return WriteResult(
        status: WriteStatus.rejected,
        journalId: selfId,
        error: kOpenStepOfRecord,
      );
    }
    try {
      await compensate(ex, o);
    } on InverseKeyUnavailableException {
      // stays open: refused below
    } on StoreReadFailure {
      // stays open: refused below
    } on Exception {
      // Interfered or erased: like Recovery, the row ends `failed`.
      final fresh = await ex.getJournal(o.journalId);
      if (fresh != null &&
          (fresh.status == JournalStatus.intent ||
              fresh.status == JournalStatus.compensating)) {
        await ex.putJournal(fresh.copyWith(status: JournalStatus.failed));
      }
    }
    final now = await ex.getJournal(o.journalId);
    // A row without an owner that stays open does not refuse the write.
    if (o.ownerRef.isNotEmpty &&
        now != null &&
        (now.status == JournalStatus.intent ||
            now.status == JournalStatus.compensating)) {
      return WriteResult(
        status: WriteStatus.rejected,
        journalId: selfId,
        error: kOpenStepOfRecord,
      );
    }
  }
  return null;
}

/// `error` of a write whose key names a row whose record was permanently
/// erased: no duplicate (the record is gone), the caller writes the old way.
const kKeyOfErasedTrace = 'anahtar silinmiş izde';

String? _keyClash(JournalEntry existing, WritePlan plan) {
  if (existing.recordId.isNotEmpty &&
      existing.recordId != plan.journal.recordId) {
    return kKeyOfOtherRecord;
  }
  if (plan.journal.ownerRef.isNotEmpty &&
      existing.ownerRef != plan.journal.ownerRef) {
    return kKeyOfOtherOwner;
  }
  if (existing.recordId.isEmpty && existing.stepCount > 0) {
    return kKeyOfErasedTrace;
  }
  return null;
}

Future<WriteResult> _commitLocked(
  WritePlan plan,
  StoreExecutor ex, {
  bool checkPrecondition = true,
}) async {
  final id = plan.journal.journalId;
  final existing = await ex.getJournal(id);
  if (existing != null) {
    // L2-039 (W1): a caller's key names one record of one owner. A finished
    // row of another record or owner, or of an erased record, is no
    // duplicate of this write. An open row of another owner is never
    // touched by this write (Recovery takes it); an open row of the same
    // owner keeps its own path: the plan is checked against it in runSteps.
    final clash = _keyClash(existing, plan);
    final open =
        existing.status == JournalStatus.intent ||
        existing.status == JournalStatus.compensating;
    if (clash != null && (!open || clash == kKeyOfOtherOwner)) {
      return WriteResult(
        status: WriteStatus.rejected,
        journalId: id,
        error: clash,
      );
    }
    switch (existing.status) {
      case JournalStatus.applied:
        return WriteResult(
          status: WriteStatus.applied,
          journalId: id,
          duplicate: true,
        );
      case JournalStatus.rolledBack:
        return WriteResult(
          status: WriteStatus.rolledBack,
          journalId: id,
          duplicate: true,
        );
      case JournalStatus.failed:
        return WriteResult(
          status: WriteStatus.failed,
          journalId: id,
          duplicate: true,
        );
      case JournalStatus.compensating:
        return _rollback(ex, plan, existing);
      case JournalStatus.intent:
        return runSteps(
          ex,
          plan,
          existing,
          resume: true,
        ); // yarım kalanı sürdür
    }
  }
  // L2-039 (wish of L2-041): an open row of the same record (a cut write
  // that Recovery has not reached yet) is resolved first, else its later
  // rollback would set back a value this write put again (A-B-A).
  // An undo resolved them before it read its targets.
  // Only plans without a step of the main database: a Drift step checks its
  // expected revision, which a rollback here would move (the user's write
  // would then be refused).
  if (checkPrecondition &&
      plan.steps.every((st) => st.store != StoreKind.drift)) {
    final open = await _resolveOpenRowsOf(
      ex,
      plan.journal.recordId,
      plan.journal.journalId,
      plan.journal.ownerRef,
    );
    if (open != null) return open;
  }
  // Intent yazılmadan önceki okuma hatası: hiçbir şey yazılmamıştır.
  final prior = <Map<String, Object?>>[];
  final items = ItemListUndo.fieldOf(plan.journal.kind);
  try {
    if (checkPrecondition) {
      final conflict = await _preconditionConflict(plan, ex);
      if (conflict != null) return conflict;
    }
    for (final s in plan.steps) {
      prior.add({
        'stepNo': s.stepNo,
        'store': s.store.name,
        'target': s.target,
        'prior': await ex.read(s.store, s.target),
        'written': s.op == WriteOp.delete ? null : s.payload,
        'items': ?items,
      });
    }
  } on Exception {
    return WriteResult(
      status: WriteStatus.failed,
      journalId: id,
      error: 'okuma hatası',
    );
  }
  var inverse = encodeInverse(prior);
  final cipher = inverseCipherOf(ex);
  if (cipher != null) {
    try {
      inverse = await cipher.seal(
        inverse,
        journalId: id,
        schemaVersion: plan.journal.schemaVersion,
      );
    } on InverseKeyUnavailableException {
      // Anahtar yok: intent yazılmadan çıkılır, hiçbir şey yazılmaz.
      return WriteResult(
        status: WriteStatus.rejected,
        journalId: id,
        error: 'anahtar yok',
      );
    }
  }
  final intent = plan.journal.copyWith(
    status: JournalStatus.intent,
    inverseEnc: inverse,
  );
  await ex.putJournal(intent);
  return runSteps(ex, plan, intent);
}

/// L2-039 — undo of a Hive or brain journal row through a journaled plan
/// (contract `requests/L2-038.md` section 2): `intent` with the sealed state
/// before the undo, the steps that put the prior values back, `applied`. A
/// cut is rolled back by Recovery to the state the write left (all or
/// nothing). The undo row has id `j-undo-<journalId>` and `undoOf` set.
///
/// Refused without a change: `foreignOwner` (row of `''` or another owner),
/// `duplicate` (undone before), `unknown` (no row, not `applied`, or a step
/// of the main database: those undo through the transaction of their
/// family), `expired` (prior values erased), `interfered` (a target is
/// neither in the written nor in the prior state), `failed` (key or storage
/// error; an undo row cut before and not finished stays for Recovery).
Future<UndoResult> undoPlanned(
  StoreExecutor ex,
  String journalId, {
  required String ownerRef,
  required int nowMs,
}) async {
  final undoKey = 'undo-$journalId';
  final undoId = WriteGate.journalIdFor(undoKey);
  final first = await ex.getJournal(journalId);
  if (first == null) return const UndoResult(UndoStatus.unknown);
  // Nothing of another owner's row is opened.
  if (first.ownerRef.isEmpty || first.ownerRef != ownerRef) {
    return const UndoResult(UndoStatus.foreignOwner);
  }
  // The targets name the locks; read once outside, again inside.
  final targets = <String>{};
  try {
    for (final e in await _openInverse(ex, first)) {
      targets.add('rec:${e['store']}/${e['target']}');
    }
  } on Object {
    // Checked again under the lock, with the honest answer.
  }
  Future<UndoResult> body() async {
    final row = await ex.getJournal(journalId);
    if (row == null) return const UndoResult(UndoStatus.unknown);
    if (row.ownerRef.isEmpty || row.ownerRef != ownerRef) {
      return const UndoResult(UndoStatus.foreignOwner);
    }
    final done = await ex.getJournal(undoId);
    if (done != null) {
      return done.status == JournalStatus.applied
          ? UndoResult(UndoStatus.duplicate, journalId: undoId)
          : const UndoResult(UndoStatus.failed);
    }
    if (row.status != JournalStatus.applied) {
      return const UndoResult(UndoStatus.unknown);
    }
    if (row.inverseEnc.isEmpty || row.recordId.isEmpty) {
      return const UndoResult(UndoStatus.expired);
    }
    final List<Map<String, Object?>> entries;
    try {
      entries = await _openInverse(ex, row);
    } on Object {
      return const UndoResult(UndoStatus.failed);
    }
    if (entries.isEmpty ||
        entries.any((e) => e['store'] == StoreKind.drift.name) ||
        entries.any((e) => !e.containsKey('written')) ||
        entries.any(
          (e) => !targets.contains('rec:${e['store']}/${e['target']}'),
        )) {
      return const UndoResult(UndoStatus.unknown);
    }
    // An open row of the record is resolved before the targets are read.
    final WriteResult? open;
    try {
      open = await _resolveOpenRowsOf(ex, row.recordId, undoId, row.ownerRef);
    } on Object {
      return const UndoResult(UndoStatus.failed);
    }
    if (open != null) return const UndoResult(UndoStatus.failed);
    final List<_TargetState> states;
    try {
      states = [
        for (final e in entries)
          await _classify(
            ex,
            e,
            stamps:
                UndoVersions.stampFields?.call(
                  StoreKind.values.byName(e['store']! as String),
                  e['target']! as String,
                ) ??
                const {},
          ),
      ];
    } on Object {
      return const UndoResult(UndoStatus.failed);
    }
    if (states.contains(_TargetState.interfered)) {
      return const UndoResult(UndoStatus.interfered);
    }
    var steps = <WriteStep>[];
    final out = <String>{};
    for (var i = entries.length - 1; i >= 0; i--) {
      if (states[i] != _TargetState.written) continue;
      final e = entries[i];
      final Map<String, Object?>? prior;
      final Map<String, Object?>? written;
      if (e['items'] is String) {
        // Item by item, into the list as it is now (read under the locks).
        final store = StoreKind.values.byName(e['store']! as String);
        final Map<String, Object?>? now;
        try {
          now = await ex.read(store, e['target']! as String);
        } on Object {
          return const UndoResult(UndoStatus.failed);
        }
        prior = _revertItems(e, now);
        written = now;
        final field = e['items']! as String;
        final stay = _itemsById(prior, field);
        out.addAll([
          for (final id in _itemsById(now, field).keys)
            if (!stay.containsKey(id)) '$id',
        ]);
      } else {
        prior = e['prior'] as Map<String, Object?>?;
        written = e['written'] as Map<String, Object?>?;
      }
      steps.add(
        WriteStep(
          stepNo: steps.length,
          store: StoreKind.values.byName(e['store']! as String),
          op: prior == null
              ? WriteOp.delete
              : written == null
              ? WriteOp.create
              : WriteOp.update,
          target: e['target']! as String,
          payload: prior ?? const {},
        ),
      );
    }
    try {
      if (UndoVersions.restamp case final restamp?) {
        final stamped = await restamp(steps, nowMs);
        if (stamped == null) return const UndoResult(UndoStatus.interfered);
        steps = stamped;
      }
    } on Object {
      return const UndoResult(UndoStatus.failed);
    }
    final journal = JournalEntry(
      journalId: undoId,
      ts: nowMs,
      source: row.source,
      origin: row.origin,
      kind: row.kind,
      op: switch (row.op) {
        WriteOp.create => WriteOp.delete,
        WriteOp.delete => WriteOp.create,
        WriteOp.update => WriteOp.update,
      },
      recordId: row.recordId,
      occurredAt: nowMs,
      status: JournalStatus.intent,
      stepCount: steps.length,
      schemaVersion: row.schemaVersion,
      inverseEnc: JournalEntry.emptyInverse,
      ownerRef: row.ownerRef,
      undoOf: journalId,
    );
    final plan = WritePlan(
      steps: steps,
      undo: UndoPlan([
        for (final s in steps.reversed)
          UndoTarget(stepNo: s.stepNo, store: s.store, target: s.target),
      ]),
      journal: journal,
      idempotencyKey: undoKey,
    );
    if (out.isNotEmpty) {
      await ItemListUndo.takingOut?.call(out, row.ownerRef, undoId);
    }
    final WriteResult r;
    try {
      // The state was checked above under the same locks.
      r = await _commitLocked(plan, ex, checkPrecondition: false);
    } on Object {
      return const UndoResult(UndoStatus.failed);
    }
    return r.status == WriteStatus.applied && !r.duplicate
        ? UndoResult(UndoStatus.undone, journalId: undoId)
        : const UndoResult(UndoStatus.failed);
  }

  Future<UndoResult> locked() => writeGateLock.synchronized({
    ...journalEraseLockKeys(first.recordId),
    'journal:$journalId',
    'journal:$undoId',
    ...targets,
  }, body);
  final hold = WriteGateBarrier.hold;
  return hold == null ? locked() : hold<UndoResult>(locked);
}
