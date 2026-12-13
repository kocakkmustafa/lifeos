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

import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/store_executor.dart';
import 'package:lifeos/domain/write_gate/write_gate.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// Opak ters-bilgi: adım başına {stepNo, store, target, prior}. Önceki değer
/// yalnız burada durur (bu dilimde şifresiz kodlama; şifreleme sonraki dilim).
Uint8List encodeInverse(List<Map<String, Object?>> entries) =>
    Uint8List.fromList(utf8.encode(jsonEncode(entries)));

List<Map<String, Object?>> decodeInverse(Uint8List bytes) {
  if (bytes.isEmpty) return [];
  return [
    for (final e in jsonDecode(utf8.decode(bytes)) as List)
      Map<String, Object?>.from(e as Map),
  ];
}

/// Günlükteki opak ters-bilgiden geri alır (plan gerekmez). Son adım önce.
/// Uygulanmamış adımda zararsızdır.
Future<void> rollbackFromInverse(StoreExecutor ex, JournalEntry j) async {
  for (final e in decodeInverse(j.inverseEnc).reversed) {
    final store = StoreKind.values.byName(e['store']! as String);
    final target = e['target']! as String;
    final prior = e['prior'];
    if (prior == null) {
      await ex.delete(store, target);
    } else {
      await ex.write(store, target, Map<String, Object?>.from(prior as Map));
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
  } on Exception {
    await ex.putJournal(intent.copyWith(status: JournalStatus.failed));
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
  } on Exception catch (e) {
    return _rollback(ex, plan, intent, e);
  }
  await ex.putJournal(intent.copyWith(status: JournalStatus.applied));
  return WriteResult(status: WriteStatus.applied, journalId: intent.journalId);
}

Future<WriteResult> commitPlan(WritePlan plan, StoreExecutor ex) async {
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
  final prior = <Map<String, Object?>>[];
  for (final s in plan.steps) {
    prior.add({
      'stepNo': s.stepNo,
      'store': s.store.name,
      'target': s.target,
      'prior': await ex.read(s.store, s.target),
    });
  }
  final intent = plan.journal.copyWith(
    status: JournalStatus.intent,
    inverseEnc: encodeInverse(prior),
  );
  await ex.putJournal(intent);
  return runSteps(ex, plan, intent);
}
