// Package 8 (L2-070 to L2-073, L2-079): shared helpers of the finance kind
// tests. Synthetic values only; in-memory SQLite.
import 'dart:convert';

import 'package:drift/drift.dart' show Variable;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/data/database/app_database.dart';
import 'package:lifeos/data/repositories/journaled_transaction.dart';
import 'package:lifeos/data/write_families/registry.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/domain/model_check/model_answer_sources.dart';
import 'package:lifeos/domain/routing/message_router.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/journaled_write.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

const ownerA = 'acct:a';
const ownerB = 'acct:b';
final writtenAt = DateTime(2026, 12, 23, 10);

StoryInput inputOf(
  String text, {
  String owner = ownerA,
  String? profileCurrency = 'TRY',
  String? appLanguage,
  StoryOrigin origin = StoryOrigin.typed,
  String id = 'in1',
}) => StoryInput(
  inputId: id,
  text: text.trim(),
  ownerRef: owner,
  writtenAt: writtenAt,
  origin: origin,
  profileCurrency: profileCurrency,
  appLanguage: appLanguage,
);

StoryContext contextOf(StoryInput input) {
  final routed = routeMessage(input.text, appLanguage: input.appLanguage);
  return StoryContext(
    input: input,
    routed: routed,
    parts: storyPartsOf(input.text, routed),
    days: const [],
    now: writtenAt,
    dayOf: (raw, {bool sleep = false}) =>
        captureDayOf(raw, now: writtenAt, sleep: sleep),
  );
}

/// Every proposal of [kind] for [input], the way the pipeline gives parts.
List<Proposal> proposeAll(StoryKind kind, StoryInput input) {
  final ctx = contextOf(input);
  return [
    for (final part in ctx.parts)
      if (kind.routes.contains(part.route)) ...kind.propose(part, ctx),
  ];
}

/// The model check of one proposal, as the pipeline runs it.
SourceVerdict checkOf(
  StoryKind kind,
  Proposal p,
  StoryInput input, {
  Set<(int, SourceField, String)> confirmed = const {},
}) => checkModelRows(
  input.text,
  [kind.toModelRow(p)],
  reference: input.writtenAt,
  now: writtenAt,
  kind: sourceKindOf(input.origin),
  profileCurrency: input.profileCurrency,
  languageCode: routeMessage(input.text).language,
  confirmed: confirmed,
);

/// Every shown value has its words or a named conversion; the span covers
/// exactly the words.
void expectSourced(Proposal p, String text, Map<String, String> words) {
  for (final f in p.fields) {
    expect(f.hasSource, isTrue, reason: '${f.key} has no source');
  }
  for (final e in words.entries) {
    final f = p.field(e.key)!;
    expect(f.span, isNotNull, reason: e.key);
    expect(f.span!.of(text), e.value, reason: e.key);
  }
}

AppDatabase memoryDb() => AppDatabase.forTesting(NativeDatabase.memory());

DriftJournaledWriter gateOf(
  AppDatabase db, {
  List<TxFamily> extra = const [],
  void Function(TxStep)? cut,
}) => DriftJournaledWriter(
  db,
  families: writeFamilies(db, extra: extra),
  cutAt: cut,
);

Future<List<Map<String, Object?>>> journalOf(AppDatabase db) async => [
  for (final r
      in await db
          .customSelect('SELECT * FROM write_journals ORDER BY ts, journal_id')
          .get())
    r.data,
];

KindWriteContext writeContext(
  JournaledWriter gate,
  String kindId, {
  String owner = ownerA,
  String key = 'story:in1:in1:0:0:1',
}) => KindWriteContext(
  ownerRef: owner,
  key: key,
  recordId: '$kindId:$key',
  source: WriteSource.chat,
  occurredAt: writtenAt,
  gate: gate,
);

/// A JSON table in the same database, so a store write shares the gate's
/// transaction (a cut leaves nothing).
class SqlJsonStore {
  SqlJsonStore(this.db, this.table);
  final AppDatabase db;
  final String table;

  /// Every call: a table made inside a rolled-back write is gone again.
  Future<void> _make() => db.customStatement(
    'CREATE TABLE IF NOT EXISTS $table (id TEXT PRIMARY KEY, body TEXT)',
  );

  Future<Map<String, Object?>?> get(String id) async {
    await _make();
    final r = await db
        .customSelect(
          'SELECT body FROM $table WHERE id = ?',
          variables: [Variable(id)],
        )
        .getSingleOrNull();
    return r == null
        ? null
        : Map<String, Object?>.from(jsonDecode(r.data['body']! as String));
  }

  Future<void> put(String id, Map<String, Object?> row) async {
    await _make();
    await db.customStatement(
      'INSERT OR REPLACE INTO $table (id, body) VALUES (?, ?)',
      [id, jsonEncode(row)],
    );
  }

  Future<void> remove(String id) async {
    await _make();
    await db.customStatement('DELETE FROM $table WHERE id = ?', [id]);
  }

  Future<List<Map<String, Object?>>> all() async {
    await _make();
    return [
      for (final r in await db.customSelect('SELECT body FROM $table').get())
        Map<String, Object?>.from(jsonDecode(r.data['body']! as String)),
    ];
  }
}
