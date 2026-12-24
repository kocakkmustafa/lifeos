/// Tek yazma kapısı: SAF `plan` (Dayanak LIFE-099 §1) ve `commit` girişi.
///
/// `plan` I/O yapmaz; aynı girdi aynı planı üretir. Doğrulama registry
/// doğrulayıcısıyladır. `commit` sırası §2: günlük intent, adımlar, applied.
library;

import 'package:lifeos/domain/registry/kind_registry.dart';
import 'package:lifeos/domain/registry/local_day.dart';
import 'package:lifeos/domain/registry/registry_envelope.dart';
import 'package:lifeos/domain/registry/registry_validator.dart';
import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/write_commit.dart';
import 'package:lifeos/domain/write_gate/store_executor.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// Günlük şema sürümü (düz sütun kümesi değişince artar).
const int kJournalSchemaVersion = 1;

enum WriteViolation {
  emptyIdempotencyKey,
  emptyRecordId,
  unconfirmedAiOrigin,
  invalidRecord,

  /// update istendi ama önceki revizyon bilinmiyor (revizyon uydurulmaz).
  unknownPreviousRevision,
}

/// `plan` bağlamı: saat ve ofset enjekte edilir (gerçek saat yok).
class WriteContext {
  final int nowMs;
  final int utcOffsetMinutes;

  const WriteContext({required this.nowMs, this.utcOffsetMinutes = 0});
}

/// Plan: adımlar + ters plan + günlük satırı (niyet durumunda, değersiz).
class WritePlan {
  final List<WriteStep> steps;
  final UndoPlan undo;
  final JournalEntry journal;
  final String idempotencyKey;

  /// Yalnız update: commit kilit içinde depodaki revizyonun buna eşit olmasını
  /// bekler (create'te kayıt yok olmalı; delete'te denetim yok).
  final int? expectedRevision;

  const WritePlan({
    required this.steps,
    required this.undo,
    required this.journal,
    required this.idempotencyKey,
    this.expectedRevision,
  });

  Map<String, Object?> toJson() => {
    'expectedRevision': expectedRevision,
    'steps': [for (final s in steps) s.toJson()],
    'undo': undo.toJson(),
    'journal': journal.toJson(),
    'idempotencyKey': idempotencyKey,
  };

  /// Not: `expectedRevision` içermeyen eski serileştirilmiş update planı null
  /// okunur ve commit'te çakışma (`rejected`) alır.
  factory WritePlan.fromJson(Map<String, Object?> j) => WritePlan(
    steps: [
      for (final s in j['steps']! as List)
        WriteStep.fromJson(Map<String, Object?>.from(s as Map)),
    ],
    undo: UndoPlan.fromJson(Map<String, Object?>.from(j['undo']! as Map)),
    journal: JournalEntry.fromJson(
      Map<String, Object?>.from(j['journal']! as Map),
    ),
    idempotencyKey: j['idempotencyKey']! as String,
    expectedRevision: j['expectedRevision'] as int?,
  );
}

/// `plan` sonucu: ya plan ya ret nedenleri.
class PlanResult {
  final WritePlan? plan;
  final List<WriteViolation> violations;
  final List<RegistryViolation> registryViolations;

  const PlanResult.ok(WritePlan this.plan)
    : violations = const [],
      registryViolations = const [];

  const PlanResult.rejected(
    this.violations, [
    this.registryViolations = const [],
  ]) : plan = null;

  bool get ok => plan != null;
}

class WriteGate {
  const WriteGate._();

  /// Günlük kimliği idempotencyKey'den türer (aynı anahtar = aynı günlük).
  static String journalIdFor(String idempotencyKey) => 'j-$idempotencyKey';

  static RegistrySource _registrySource(WriteSource s) {
    switch (s) {
      case WriteSource.ai:
        return RegistrySource.aiInferred;
      case WriteSource.import:
        return RegistrySource.apiFetched;
      case WriteSource.automatic:
        return RegistrySource.deterministic;
      case WriteSource.sync:
        return RegistrySource.sync;
      case WriteSource.chat:
      case WriteSource.siri:
      case WriteSource.widget:
      case WriteSource.ui:
        return RegistrySource.userStated;
    }
  }

  /// SAF: aynı girdi aynı plan; I/O yok.
  static PlanResult plan(WriteRequest r, WriteContext ctx) {
    final bad = <WriteViolation>[];
    if (r.idempotencyKey.trim().isEmpty) {
      bad.add(WriteViolation.emptyIdempotencyKey);
    }
    if (r.recordId.trim().isEmpty) bad.add(WriteViolation.emptyRecordId);
    if (r.source == WriteSource.ai && r.origin == WriteOrigin.unconfirmed) {
      bad.add(WriteViolation.unconfirmedAiOrigin);
    }
    final prevRev = r.previousRevision;
    if (r.op == WriteOp.update && (prevRev == null || prevRev < 1)) {
      bad.add(WriteViolation.unknownPreviousRevision);
    }
    if (bad.isNotEmpty) return PlanResult.rejected(bad);

    final steps = <WriteStep>[];
    if (r.op == WriteOp.delete) {
      // Silmede de tür sözlükte olmalı ve sahip boş olmamalı.
      final dv = <RegistryViolation>[
        if (!kKindRegistry.containsKey(r.kind)) RegistryViolation.unknownKind,
        if (r.ownerRef.trim().isEmpty) RegistryViolation.emptyOwnerRef,
      ];
      if (dv.isNotEmpty) {
        return PlanResult.rejected([WriteViolation.invalidRecord], dv);
      }
      steps.addAll([
        WriteStep(
          stepNo: 0,
          store: StoreKind.drift,
          op: WriteOp.delete,
          target: r.recordId,
        ),
        WriteStep(
          stepNo: 1,
          store: StoreKind.brain,
          op: WriteOp.delete,
          target: r.recordId,
        ),
      ]);
    } else {
      final String localDay;
      try {
        localDay = LocalDay.fromUtc(
          r.occurredAt,
          ctx.utcOffsetMinutes,
        ).toString();
      } on Object {
        return const PlanResult.rejected([WriteViolation.invalidRecord]);
      }
      final env = RegistryEnvelope(
        id: r.recordId,
        ownerRef: r.ownerRef,
        kind: r.kind,
        kindVersion: r.kindVersion,
        occurredAt: r.occurredAt,
        recordedAt: ctx.nowMs,
        localDay: localDay,
        utcOffsetMinutes: ctx.utcOffsetMinutes,
        source: _registrySource(r.source),
        revision: r.op == WriteOp.update ? prevRev! + 1 : 1,
        payload: r.fields,
      );
      final validator = RegistryValidator(nowMs: () => ctx.nowMs);
      final v = [
        ...validator.validate(env),
        if (r.op == WriteOp.update)
          // Önceki zarf: kimlik/sahip/tür aynı, revizyon bilinen değer.
          ...validator.validateTransition(env.copyWith(revision: prevRev), env),
      ];
      if (v.isNotEmpty) {
        return PlanResult.rejected([WriteViolation.invalidRecord], v);
      }
      steps.addAll([
        WriteStep(
          stepNo: 0,
          store: StoreKind.drift,
          op: r.op,
          target: r.recordId,
          payload: env.toJson(),
        ),
        WriteStep(
          stepNo: 1,
          store: StoreKind.brain,
          op: r.op,
          target: r.recordId,
          payload: {'kind': r.kind, 'localDay': localDay},
        ),
      ]);
    }

    final undo = UndoPlan([
      for (final s in steps.reversed)
        UndoTarget(stepNo: s.stepNo, store: s.store, target: s.target),
    ]);
    final journal = JournalEntry(
      journalId: journalIdFor(r.idempotencyKey),
      ts: ctx.nowMs,
      source: r.source,
      origin: r.origin,
      kind: r.kind,
      op: r.op,
      recordId: r.recordId,
      occurredAt: r.occurredAt,
      status: JournalStatus.intent,
      stepCount: steps.length,
      schemaVersion: kJournalSchemaVersion,
      inverseEnc: JournalEntry.emptyInverse,
      ownerRef: r.ownerRef,
    );
    return PlanResult.ok(
      WritePlan(
        steps: steps,
        undo: undo,
        journal: journal,
        idempotencyKey: r.idempotencyKey,
        expectedRevision: r.op == WriteOp.update ? prevRev : null,
      ),
    );
  }

  static final RegExp _hiveBoxName = RegExp(r'^[a-z0-9_]+$');

  /// Hedef `'kutu/kapsam/kimlik'`: kutu `[a-z0-9_]+`, kapsam ve kimlik boş
  /// değil, ikisinde de `'::'` yok (`HiveService._scopedKey` ayracı), kimlik
  /// [recordId]'ye eşit (günlük satırı ile Recovery/kalıcı silme aynı kaydı
  /// gösterir). (Domain data'yı import edemez; yürütücü denetiminin yerel
  /// karşılığı: ASCII/uzunluk denetimi yürütücüdedir.)
  static bool _validHiveTarget(String t, String recordId) {
    final i = t.indexOf('/');
    if (i <= 0 || i == t.length - 1) return false;
    if (!_hiveBoxName.hasMatch(t.substring(0, i))) return false;
    final key = t.substring(i + 1);
    final j = key.indexOf('/');
    if (j <= 0 || j == key.length - 1) return false;
    final scope = key.substring(0, j);
    final id = key.substring(j + 1);
    if (scope.contains('::') || id.contains('::')) return false;
    return id == recordId;
  }

  /// SAF: tek Hive adımlı plan (LIFE-099 c2b3). Registry doğrulaması yok;
  /// yük olduğu gibi adıma konur. Revizyon denetimi yok (`expectedRevision`
  /// null). create var olan kayda ÇAKIŞMA verir (commit `rejected`, kayıt
  /// değişmez); update/delete'te varlık denetimi yoktur. Ret: boş anahtar/kimlik, onaysız AI, create/update'te boş yük,
  /// bozuk hedef, boş kapsam, '::' içeren hedef ya da hedef kimliği
  /// recordId'den farklı (invalidRecord).
  /// Owner of a Hive target `'<box>/<scope>/<id>'` (L2-038 section 1).
  static String _hiveOwner(String target) =>
      ownerRefForScope(target.split('/')[1]);

  /// L2-039: several steps of one owner in one journal row (brain writers,
  /// L2-044). All steps go to ONE store, never the main database (that is
  /// [JournaledWriter]); step numbers are 0..n-1. A Hive step's target must
  /// carry the scope of [StepsWriteRequest.ownerRef].
  static PlanResult planSteps(StepsWriteRequest r, WriteContext ctx) {
    final bad = <WriteViolation>{};
    if (r.idempotencyKey.trim().isEmpty) {
      bad.add(WriteViolation.emptyIdempotencyKey);
    }
    if (r.recordId.trim().isEmpty) bad.add(WriteViolation.emptyRecordId);
    if (r.ownerRef.isEmpty) bad.add(WriteViolation.invalidRecord);
    if (r.source == WriteSource.ai && r.origin == WriteOrigin.unconfirmed) {
      bad.add(WriteViolation.unconfirmedAiOrigin);
    }
    final stores = {for (final s in r.steps) s.store};
    if (r.steps.isEmpty ||
        stores.length != 1 ||
        stores.single == StoreKind.drift) {
      bad.add(WriteViolation.invalidRecord);
    }
    for (var i = 0; i < r.steps.length; i++) {
      final s = r.steps[i];
      if (s.stepNo != i ||
          s.target.isEmpty ||
          (s.op != WriteOp.delete && s.payload.isEmpty) ||
          (s.store == StoreKind.hive &&
              (!_validHiveTarget(s.target, s.target.split('/').last) ||
                  _hiveOwner(s.target) != r.ownerRef))) {
        bad.add(WriteViolation.invalidRecord);
      }
    }
    if (bad.isNotEmpty) return PlanResult.rejected(bad.toList());
    final journal = JournalEntry(
      journalId: journalIdFor(r.idempotencyKey),
      ts: ctx.nowMs,
      source: r.source,
      origin: r.origin,
      kind: r.kind,
      op: r.op,
      recordId: r.recordId,
      occurredAt: r.occurredAt,
      status: JournalStatus.intent,
      stepCount: r.steps.length,
      schemaVersion: kJournalSchemaVersion,
      inverseEnc: JournalEntry.emptyInverse,
      ownerRef: r.ownerRef,
    );
    return PlanResult.ok(
      WritePlan(
        steps: r.steps,
        undo: UndoPlan([
          for (final s in r.steps.reversed)
            UndoTarget(stepNo: s.stepNo, store: s.store, target: s.target),
        ]),
        journal: journal,
        idempotencyKey: r.idempotencyKey,
      ),
    );
  }

  static PlanResult planHive(HiveWriteRequest r, WriteContext ctx) {
    final bad = <WriteViolation>[];
    if (r.idempotencyKey.trim().isEmpty) {
      bad.add(WriteViolation.emptyIdempotencyKey);
    }
    if (r.recordId.trim().isEmpty) bad.add(WriteViolation.emptyRecordId);
    if (r.source == WriteSource.ai && r.origin == WriteOrigin.unconfirmed) {
      bad.add(WriteViolation.unconfirmedAiOrigin);
    }
    if (!_validHiveTarget(r.target, r.recordId) ||
        (r.op != WriteOp.delete && r.payload.isEmpty)) {
      bad.add(WriteViolation.invalidRecord);
    }
    if (bad.isNotEmpty) return PlanResult.rejected(bad);

    final step = WriteStep(
      stepNo: 0,
      store: StoreKind.hive,
      op: r.op,
      target: r.target,
      payload: r.op == WriteOp.delete ? const {} : r.payload,
    );
    final journal = JournalEntry(
      journalId: journalIdFor(r.idempotencyKey),
      ts: ctx.nowMs,
      source: r.source,
      origin: r.origin,
      kind: r.kind,
      op: r.op,
      recordId: r.recordId,
      occurredAt: r.occurredAt,
      status: JournalStatus.intent,
      stepCount: 1,
      schemaVersion: kJournalSchemaVersion,
      inverseEnc: JournalEntry.emptyInverse,
      ownerRef: _hiveOwner(r.target),
    );
    return PlanResult.ok(
      WritePlan(
        steps: [step],
        undo: UndoPlan([
          UndoTarget(stepNo: 0, store: StoreKind.hive, target: r.target),
        ]),
        journal: journal,
        idempotencyKey: r.idempotencyKey,
      ),
    );
  }

  /// §2 sırası: günlük intent, adımlar (idempotent), applied; hatada telafi.
  static Future<WriteResult> commit(WritePlan plan, StoreExecutor ex) =>
      commitPlan(plan, ex);
}
