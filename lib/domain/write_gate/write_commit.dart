/// `commit` ve geri alma mantığı (Dayanak LIFE-099 §2).
///
/// Sıra: (1) günlük `intent` (önceki değerler opak `inverseEnc` içinde),
/// (2) adımlar idempotencyKey+adımNo ile idempotent, (3) `applied`. Adım
/// hatasında ters plan uygulanır, günlük `rolledBack` (telafi de patlarsa
/// `failed`). `Error` (ör. süreç çökmesi benzetimi) yakalanmaz: yarım kalan
/// `intent` satırını `Recovery.run` kapatır.
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:lifeos/domain/write_gate/inverse_cipher.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/store_executor.dart';
import 'package:lifeos/domain/write_gate/write_gate.dart';
import 'package:lifeos/domain/write_gate/write_lock.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// Opak ters-bilgi: adım başına {stepNo, store, target, prior}. Önceki değer
/// yalnız burada durur. Bu işlev düz kodlamadır; yürütücü bir [InverseCipher]
/// taşıyorsa commit bu baytı yazmadan önce mühürler (AES-GCM, LIFE-099c1).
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
      out.add(m);
    }
    return out;
  } on FormatException {
    rethrow;
  } on Object catch (e) {
    throw FormatException('bozuk inverseEnc: ${e.runtimeType}');
  }
}

/// Günlükteki opak ters-bilgiden geri alır (plan gerekmez). Son adım önce.
/// Uygulanmamış adımda zararsızdır. Bozuk bilgi FormatException atar.
Future<void> rollbackFromInverse(StoreExecutor ex, JournalEntry j) async {
  var bytes = j.inverseEnc;
  final cipher = inverseCipherOf(ex);
  // Boş bayt + adımlı plan = saklama süresi dolmuş/silinmiş: sessizce geri
  // alınmış sayılmaz (intent satırında ters bilgi hep dolu; Recovery etkilenmez).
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
  for (final e in decodeInverse(bytes).reversed) {
    final store = StoreKind.values.byName(e['store']! as String);
    final target = e['target']! as String;
    final prior = e['prior'];
    if (prior == null) {
      await ex.delete(store, target);
    } else {
      await ex.write(store, target, prior as Map<String, Object?>);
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
Future<void> compensate(StoreExecutor ex, JournalEntry j) async {
  await ex.putJournal(j.copyWith(status: JournalStatus.compensating));
  await rollbackFromInverse(ex, j);
  await ex.putJournal(j.copyWith(status: JournalStatus.rolledBack));
}

Future<WriteResult> _rollback(
  StoreExecutor ex,
  WritePlan plan,
  JournalEntry intent,
  Object cause,
) async {
  try {
    await compensate(ex, intent);
    return WriteResult(
      status: WriteStatus.rolledBack,
      journalId: intent.journalId,
      error: 'adım hatası',
    );
  } on InverseKeyUnavailableException {
    // Geçici anahtar hatası: satır compensating kalır, sonra yeniden denenir.
    return WriteResult(
      status: WriteStatus.failed,
      journalId: intent.journalId,
      error: 'anahtar yok',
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

/// Planı ileri doğru tamamlar (commit ve Recovery ortak yolu).
Future<WriteResult> runSteps(
  StoreExecutor ex,
  WritePlan plan,
  JournalEntry intent,
) async {
  try {
    for (final s in plan.steps) {
      await _applyStep(ex, plan, s);
    }
    // `applied` işaretleme de hata yoluna dahildir: başarısızsa iki depo
    // yazımı kalıcı bırakılmaz, telafi (çağıran kilidi içinde) çalışır.
    await ex.putJournal(intent.copyWith(status: JournalStatus.applied));
  } on Exception catch (e) {
    return _rollback(ex, plan, intent, e);
  }
  return WriteResult(status: WriteStatus.applied, journalId: intent.journalId);
}

/// Kilit anahtarları: günlük kimliği (aynı idempotencyKey) ve her adımın
/// hedefi (aynı kayıt). Sıralı alım KeyedFifoLock içindedir.
Set<String> _lockKeys(WritePlan plan) => {
  'journal:${plan.journal.journalId}',
  for (final s in plan.steps) 'rec:${s.store.name}/${s.target}',
};

/// Kilitli commit. Notlar: (a) `Recovery.run` kilit ALMAZ; açılışta,
/// commit'lerden önce tek başına çalıştığı varsayılır. (b) delete'te
/// revizyon/varlık denetimi YOKTUR (bilinçli: silme idempotenttir).
Future<WriteResult> commitPlan(WritePlan plan, StoreExecutor ex) =>
    writeGateLock.synchronized(_lockKeys(plan), () => _commitLocked(plan, ex));

/// Kilit içinde: depodaki güncel revizyon planın beklediğiyle uyuşmalı
/// (create: kayıt yok; update: revizyon eşit). Uyuşmazsa hiçbir şey yazılmaz.
Future<WriteResult?> _preconditionConflict(
  WritePlan plan,
  StoreExecutor ex,
) async {
  final op = plan.journal.op;
  if (op == WriteOp.delete) return null;
  final drift = plan.steps.where((s) => s.store == StoreKind.drift);
  if (drift.isEmpty) return null;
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

Future<WriteResult> _commitLocked(WritePlan plan, StoreExecutor ex) async {
  final id = plan.journal.journalId;
  final existing = await ex.getJournal(id);
  if (existing != null) {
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
        return _rollback(ex, plan, existing, 'telafi sürüyordu');
      case JournalStatus.intent:
        return runSteps(ex, plan, existing); // yarım kalanı sürdür
    }
  }
  final conflict = await _preconditionConflict(plan, ex);
  if (conflict != null) return conflict;
  final prior = <Map<String, Object?>>[];
  for (final s in plan.steps) {
    prior.add({
      'stepNo': s.stepNo,
      'store': s.store.name,
      'target': s.target,
      'prior': await ex.read(s.store, s.target),
    });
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
