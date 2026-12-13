import 'dart:convert';

import 'package:lifeos/domain/write_gate/journal_entry.dart';
import 'package:lifeos/domain/write_gate/store_executor.dart';
import 'package:lifeos/domain/write_gate/write_gate.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

const int kNow = 1800000000000;
const WriteContext kCtx = WriteContext(nowMs: kNow, utcOffsetMinutes: 180);
const String kSentinel = 'SENTINEL-4242';
const String kRecId = '11111111-1111-4111-8111-111111111111';
const String kRecId2 = '22222222-2222-4222-8222-222222222222';

WriteRequest makeReq({
  WriteOp op = WriteOp.create,
  String key = 'k1',
  String recordId = kRecId,
  int amount = 1250,
  String category = kSentinel,
  WriteSource source = WriteSource.chat,
  WriteOrigin origin = WriteOrigin.confirmed,
  int? previousRevision,
}) => WriteRequest(
  previousRevision: previousRevision,
  kind: 'movement',
  op: op,
  recordId: recordId,
  fields: op == WriteOp.delete
      ? const {}
      : {
          'amountMinor': amount,
          'currency': 'TRY',
          'direction': 'out',
          'category': category,
        },
  source: source,
  origin: origin,
  occurredAt: kNow - 5000,
  ownerRef: 'guest',
  idempotencyKey: key,
);

WritePlan planOf(WriteRequest r) => WriteGate.plan(r, kCtx).plan!;

/// Çökme benzetimi: Error (commit yakalamaz).
class SimulatedCrash extends Error {}

/// Sahte bellek yürütücüsü. Mutasyon sayacı: write/delete/putJournal/mark.
class FakeExecutor implements StoreExecutor {
  final Map<String, Map<String, Object?>> data = {};
  final Map<String, JournalEntry> journals = {};
  final Set<String> done = {};
  int mutations = 0;
  int writes = 0;

  /// n. mutasyondan ÖNCE çöker (süreç ölümü).
  int? crashAtMutation;

  /// n. (0 tabanlı) `write` çağrısı Exception atar (bir kez).
  int? failWriteNo;

  /// n. (0 tabanlı) `delete` çağrısı Exception atar (bir kez).
  int? failDeleteNo;
  int deletes = 0;

  /// Bu durumla ilk putJournal Exception atar (bir kez).
  JournalStatus? failJournalStatus;

  /// n. (0 tabanlı) putJournal'dan itibaren hepsi Exception atar.
  int? breakJournalFrom;
  int journalPuts = 0;

  /// true iken her write/delete Exception atar (telafi hatası benzetimi).
  bool breakStores = false;

  /// Her write çağrısı: '<depo>/<hedef>|<json yük>'.
  final List<String> writeLog = [];

  String _k(StoreKind s, String t) => '${s.name}/$t';

  void _tick() {
    if (crashAtMutation == mutations) throw SimulatedCrash();
    mutations++;
  }

  Map<String, String> snapshot() => {
    for (final e in data.entries) e.key: jsonEncode(e.value),
  };

  /// true iken her read Exception atar (intent öncesi okuma hatası benzetimi).
  bool breakReads = false;

  @override
  Future<Map<String, Object?>?> read(StoreKind s, String t) async {
    if (breakReads) throw Exception('okuma hatası');
    return data[_k(s, t)];
  }

  @override
  Future<void> write(StoreKind s, String t, Map<String, Object?> p) async {
    _tick();
    if (breakStores) throw Exception('depo bozuk');
    writeLog.add('${_k(s, t)}|${jsonEncode(p)}');
    if (failWriteNo == writes++) {
      failWriteNo = null;
      throw Exception('yazma hatası');
    }
    data[_k(s, t)] = Map<String, Object?>.from(p);
  }

  @override
  Future<void> delete(StoreKind s, String t) async {
    _tick();
    if (breakStores) throw Exception('depo bozuk');
    if (failDeleteNo == deletes++) {
      failDeleteNo = null;
      throw Exception('silme hatası');
    }
    data.remove(_k(s, t));
  }

  @override
  Future<void> putJournal(JournalEntry e) async {
    _tick();
    if (failJournalStatus == e.status) {
      failJournalStatus = null;
      throw Exception('günlük yazma hatası');
    }
    if (breakJournalFrom != null && journalPuts++ >= breakJournalFrom!) {
      throw Exception('günlük deposu bozuk');
    }
    journals[e.journalId] = e;
  }

  @override
  Future<JournalEntry?> getJournal(String id) async => journals[id];

  @override
  Future<List<JournalEntry>> journalByStatus(JournalStatus s) async => [
    for (final j in journals.values)
      if (j.status == s) j,
  ];

  @override
  Future<bool> isStepDone(String key, int n) async => done.contains('$key/$n');

  @override
  Future<void> markStepDone(String key, int n) async {
    _tick();
    done.add('$key/$n');
  }
}
