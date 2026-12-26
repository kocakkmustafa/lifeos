/// L2-156 — a source's journal entry (a Day One entry) as one entry of the
/// journal list the journal screen reads (`<scope>::journal_entries`),
/// through the gate (L2-041 `journal` record) under the item's key: a retry
/// answers duplicate, and the next read of the file knows the entry by its
/// journal row. Bound by [bindJournalEntryPort] at start; the strip that
/// uses it stays off (`kSourceStrip`).
library;

// Private fields, named constructor parameters.
// ignore_for_file: prefer_initializing_formals

import 'package:lifeos/application/story/kinds/journal_entry_kind.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/data/repositories/journal_gate_writer.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/write_gate/item_list_undo.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

class GateJournalEntryPort implements JournalEntryPort, JournalEntryEditor {
  GateJournalEntryPort({String Function()? scope, DateTime Function()? clock})
    : _scope = scope ?? ScopeService.currentScope,
      _clock = clock ?? DateTime.now;

  final String Function() _scope;
  final DateTime Function() _clock;

  static String _dayOf(Object? iso) {
    final t = iso is String ? DateTime.tryParse(iso) : null;
    if (t == null) return '';
    String two(int n) => n.toString().padLeft(2, '0');
    return '${t.year.toString().padLeft(4, '0')}-${two(t.month)}-${two(t.day)}';
  }

  @override
  Future<WriteResult> writeEntry(
    KindWriteContext c, {
    required String day,
    required String text,
    String? time,
    List<String> tags = const [],
  }) async {
    final scope = _scope();
    if (ownerRefForScope(scope) != c.ownerRef) {
      return const WriteResult(
        status: WriteStatus.rejected,
        error: kJournalForeignOwner,
      );
    }
    final d = DateTime.tryParse(day);
    if (d == null) {
      return const WriteResult(status: WriteStatus.rejected, error: 'day');
    }
    final clock = RegExp(r'^(\d{2}):(\d{2})$').firstMatch(time ?? '');
    final at = DateTime(
      d.year,
      d.month,
      d.day,
      clock == null ? 12 : int.parse(clock.group(1)!),
      clock == null ? 0 : int.parse(clock.group(2)!),
    );
    final now = _clock().toIso8601String();
    // The shape of the journal screen's own entries (`JournalEntry.toMap`).
    final entry = <String, dynamic>{
      'id': c.recordId,
      'date': at.toIso8601String(),
      'title': '',
      'content': text,
      'mood': null,
      'sentiment': 'neutral',
      'tags': tags,
      'extractedItems': const <String>[],
      'createdAt': now,
      'updatedAt': now,
    };
    final WriteResult r;
    try {
      r = await JournalGateWriter.addKeyed(
        scope,
        entry,
        idempotencyKey: c.key,
        source: c.source,
        occurredAt: c.occurredAt.millisecondsSinceEpoch,
      );
    } on Exception catch (e) {
      return WriteResult(
        status: WriteStatus.failed,
        error: e.runtimeType.toString(),
      );
    } on StateError catch (e) {
      // The gate's refusal of the write: this entry fails, the rest of the
      // batch still goes.
      return WriteResult(
        status: WriteStatus.failed,
        error: e.runtimeType.toString(),
      );
    }
    if (r.status == WriteStatus.rejected && r.error == 'no_gate') {
      return const WriteResult(
        status: WriteStatus.rejected,
        error: kJournalNoGate,
      );
    }
    return r;
  }

  @override
  Future<JournalEntryProposal?> saved(String ownerRef, String entryId) async {
    final scope = _scope();
    if (ownerRefForScope(scope) != ownerRef) return null;
    for (final e in readJournalListInScope(scope) ?? const []) {
      final at = DateTime.tryParse('${e['date']}');
      if (e['id'] != entryId || at == null) continue;
      String two(int n) => n.toString().padLeft(2, '0');
      return JournalEntryProposal.saved(
        recordId: entryId,
        day: _dayOf(e['date']),
        text: '${e['content'] ?? ''}',
        time: '${two(at.hour)}:${two(at.minute)}',
      );
    }
    return null;
  }

  @override
  Future<WriteResult> amend(
    KindWriteContext c, {
    required String day,
    required String text,
  }) {
    // One time for every building of the list: the undo knows the entry by
    // what was written.
    final d = DateTime.parse(day), changed = _clock().toIso8601String();
    return _change(c, (e) {
      // The time of day stays as the entry has it.
      final t = DateTime.parse('${e['date']}');
      final at = (t.isUtc ? DateTime.utc : DateTime.new)(
        d.year,
        d.month,
        d.day,
        t.hour,
        t.minute,
        t.second,
        t.millisecond,
        t.microsecond,
      );
      return {
        ...e,
        'date': at.toIso8601String(),
        'content': text,
        'updatedAt': changed,
      };
    });
  }

  @override
  Future<WriteResult> remove(KindWriteContext c) => _change(c, null);

  Future<WriteResult> _change(
    KindWriteContext c,
    Map<String, dynamic> Function(Map<String, dynamic> entry)? edit,
  ) async {
    final scope = _scope();
    if (ownerRefForScope(scope) != c.ownerRef) {
      return const WriteResult(
        status: WriteStatus.rejected,
        error: kJournalForeignOwner,
      );
    }
    try {
      return await JournalGateWriter.changeKeyed(
        scope,
        c.recordId,
        idempotencyKey: c.key,
        edit: edit,
        source: c.source,
        occurredAt: c.occurredAt.millisecondsSinceEpoch,
      );
    } on Exception catch (e) {
      return WriteResult(
        status: WriteStatus.failed,
        error: e.runtimeType.toString(),
      );
    }
  }

  @override
  Future<List<SavedJournalEntry>> entriesOn(String ownerRef, String day) async {
    final scope = _scope();
    if (ownerRefForScope(scope) != ownerRef) return const [];
    return [
      for (final e in readJournalListInScope(scope) ?? const [])
        if (_dayOf(e['date']) == day && e['id'] is String)
          SavedJournalEntry(
            id: e['id'] as String,
            day: day,
            text: '${e['content'] ?? ''}',
          ),
    ];
  }
}

/// Binds the port; the journal entry kind then reads and writes.
/// The undo of an entry takes out that entry alone (the journal is one
/// list record): a later entry never blocks it.
void bindJournalEntryPort() {
  JournalEntryPorts.current = GateJournalEntryPort();
  ItemListUndo.bind(JournalGateWriter.kind, 'entries');
}
