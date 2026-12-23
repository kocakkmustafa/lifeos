/// Tek yazma kapısı sözleşme türleri (LIFE-099a; Dayanak LIFE-099 §1).
///
/// Saf Dart; flutter/servis/drift/hive içe aktarma YOK. Hepsi JSON'a gidip
/// gelir (Rust RB-3 aynı biçimi okuyacak). Hiçbir yerde I/O yapılmaz.
library;

enum WriteOp { create, update, delete }

/// Yazımın geldiği kaynak.
enum WriteSource { chat, ai, import, automatic, siri, widget, ui, sync }

/// Kökenin onay durumu (AI çıkarımı onaysız yazılamaz).
enum WriteOrigin { confirmed, unconfirmed }

/// Yürütücü deposu (portun hedefi).
enum StoreKind { drift, hive, brain }

T _enumByName<T extends Enum>(List<T> values, Object? name, String what) {
  for (final v in values) {
    if (v.name == name) return v;
  }
  throw FormatException('$what bilinmiyor: $name');
}

/// Owner key of a scope (L2-038 contract section 1): `'guest'` for the device
/// guest area, `'acct:<scope>'` for an account. Same mapping as
/// `FinanceOwnerRefs.forScope` (domain does not import core). Never empty.
String ownerRefForScope(String scope) =>
    scope == 'guest' ? 'guest' : 'acct:$scope';

/// Kapıya gelen yazma isteği.
class WriteRequest {
  /// Registry tür kimliği (`kKindRegistry` anahtarı).
  final String kind;
  final int kindVersion;
  final WriteOp op;
  final String recordId;

  /// Tipli alanlar (registry yükü). `delete` için boş olabilir.
  final Map<String, Object?> fields;
  final WriteSource source;
  final WriteOrigin origin;

  /// UTC epoch ms: olayın olduğu an.
  final int occurredAt;
  final String ownerRef;
  final String idempotencyKey;

  /// Yalnız `update`: çağıranın bildiği önceki kaydın revizyonu. Plan saf
  /// kalsın diye istekle gelir; yoksa update reddedilir (revizyon uydurulmaz).
  final int? previousRevision;

  const WriteRequest({
    required this.kind,
    this.kindVersion = 1,
    required this.op,
    required this.recordId,
    this.fields = const {},
    required this.source,
    required this.origin,
    required this.occurredAt,
    required this.ownerRef,
    required this.idempotencyKey,
    this.previousRevision,
  });

  Map<String, Object?> toJson() => {
    'previousRevision': previousRevision,
    'kind': kind,
    'kindVersion': kindVersion,
    'op': op.name,
    'recordId': recordId,
    'fields': fields,
    'source': source.name,
    'origin': origin.name,
    'occurredAt': occurredAt,
    'ownerRef': ownerRef,
    'idempotencyKey': idempotencyKey,
  };

  factory WriteRequest.fromJson(Map<String, Object?> j) => WriteRequest(
    kind: j['kind']! as String,
    kindVersion: j['kindVersion']! as int,
    op: _enumByName(WriteOp.values, j['op'], 'op'),
    recordId: j['recordId']! as String,
    fields: Map<String, Object?>.from(j['fields']! as Map),
    source: _enumByName(WriteSource.values, j['source'], 'source'),
    origin: _enumByName(WriteOrigin.values, j['origin'], 'origin'),
    occurredAt: j['occurredAt']! as int,
    ownerRef: j['ownerRef']! as String,
    idempotencyKey: j['idempotencyKey']! as String,
    previousRevision: j['previousRevision'] as int?,
  );
}

/// Hive hedefine tek adımlı yazma isteği (LIFE-099 c2b3; izci kayıtları).
/// Registry zarfı yoktur: [payload] hedefe OLDUĞU GİBİ yazılır. [kind] yalnız
/// günlük etiketidir (doğrulanmaz). Hedef `'<kutu>/<anahtar>'` biçimindedir.
class HiveWriteRequest {
  final String target;
  final WriteOp op;
  final String recordId;
  final Map<String, Object?> payload;
  final String kind;
  final WriteSource source;
  final WriteOrigin origin;

  /// UTC epoch ms: olayın olduğu an.
  final int occurredAt;
  final String idempotencyKey;

  const HiveWriteRequest({
    required this.target,
    required this.op,
    required this.recordId,
    this.payload = const {},
    required this.kind,
    required this.source,
    required this.origin,
    required this.occurredAt,
    required this.idempotencyKey,
  });
}

/// L2-039: one journaled write of several steps into ONE store that is not
/// the main database (brain, or several Hive keys of one owner).
class StepsWriteRequest {
  const StepsWriteRequest({
    required this.kind,
    required this.op,
    required this.recordId,
    required this.ownerRef,
    required this.source,
    this.origin = WriteOrigin.confirmed,
    required this.occurredAt,
    required this.idempotencyKey,
    required this.steps,
  });

  final String kind;
  final WriteOp op;
  final String recordId;

  /// Owner key, taken once by the writer; never empty.
  final String ownerRef;
  final WriteSource source;
  final WriteOrigin origin;
  final int occurredAt;
  final String idempotencyKey;

  /// Numbered 0..n-1, all of one store.
  final List<WriteStep> steps;
}

/// Bir deponun tek adımı: `put` (create/update) ya da `delete`.
class WriteStep {
  final int stepNo;
  final StoreKind store;
  final WriteOp op;
  final String target;
  final Map<String, Object?> payload;

  const WriteStep({
    required this.stepNo,
    required this.store,
    required this.op,
    required this.target,
    this.payload = const {},
  });

  Map<String, Object?> toJson() => {
    'stepNo': stepNo,
    'store': store.name,
    'op': op.name,
    'target': target,
    'payload': payload,
  };

  factory WriteStep.fromJson(Map<String, Object?> j) => WriteStep(
    stepNo: j['stepNo']! as int,
    store: _enumByName(StoreKind.values, j['store'], 'store'),
    op: _enumByName(WriteOp.values, j['op'], 'op'),
    target: j['target']! as String,
    payload: Map<String, Object?>.from(j['payload']! as Map),
  );
}

/// Ters plan: değer taşımaz; yalnız hangi hedeflerin geri alınacağı. Önceki
/// değerler günlükteki opak `inverseEnc` alanından gelir (yoksa hedef silinir).
class UndoPlan {
  /// Geri alma sırası (son adım önce).
  final List<UndoTarget> targets;

  const UndoPlan(this.targets);

  Map<String, Object?> toJson() => {
    'targets': [for (final t in targets) t.toJson()],
  };

  factory UndoPlan.fromJson(Map<String, Object?> j) => UndoPlan([
    for (final t in j['targets']! as List)
      UndoTarget.fromJson(Map<String, Object?>.from(t as Map)),
  ]);
}

class UndoTarget {
  final int stepNo;
  final StoreKind store;
  final String target;

  const UndoTarget({
    required this.stepNo,
    required this.store,
    required this.target,
  });

  Map<String, Object?> toJson() => {
    'stepNo': stepNo,
    'store': store.name,
    'target': target,
  };

  factory UndoTarget.fromJson(Map<String, Object?> j) => UndoTarget(
    stepNo: j['stepNo']! as int,
    store: _enumByName(StoreKind.values, j['store'], 'store'),
    target: j['target']! as String,
  );
}

/// `rolledBack`: yazım geri alındı. Aynı anahtarla çökme sonrası yeniden
/// denemede plan günlükle uyuşmazsa (ör. yalnız zaman damgası farklı) da bu
/// döner (error 'plan günlükle uyuşmuyor'); günlük kalıcı rolledBack olur, aynı
/// anahtarla sonraki denemeler `duplicate` rolledBack alır. Çağıran bunu YENİ
/// idempotency anahtarıyla yeniden gönderme sinyali sayar.
enum WriteStatus { applied, rolledBack, failed, rejected }

class WriteResult {
  final WriteStatus status;
  final String? journalId;

  /// Aynı idempotencyKey ile daha önce işlenmiş; yeni yazım yapılmadı.
  final bool duplicate;
  final String? error;

  const WriteResult({
    required this.status,
    this.journalId,
    this.duplicate = false,
    this.error,
  });

  bool get ok => status == WriteStatus.applied;

  Map<String, Object?> toJson() => {
    'status': status.name,
    'journalId': journalId,
    'duplicate': duplicate,
    'error': error,
  };

  factory WriteResult.fromJson(Map<String, Object?> j) => WriteResult(
    status: _enumByName(WriteStatus.values, j['status'], 'status'),
    journalId: j['journalId'] as String?,
    duplicate: j['duplicate']! as bool,
    error: j['error'] as String?,
  );
}
