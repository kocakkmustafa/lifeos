/// L2-097 — the related past records of a draft: the owner's own journal
/// entries and people, each with its sensitivity stated (no default), run
/// through [suggestRelatedRecords]. Free words of a journal entry may touch
/// any area, so an entry is suggested only while every sensitive category is
/// on (the rule of the search index); a person card is one of
/// relationships. Pure: the caller reads the active owner's own stores.
library;

import 'package:lifeos/domain/memory/related_record.dart';
import 'package:lifeos/features/brain/domain/cell.dart';
import 'package:lifeos/features/brain/domain/memory_derivation.dart'
    show MemorySensitive;
import 'package:lifeos/features/brain/domain/past_record_visibility.dart';
import 'package:lifeos/features/brain/domain/person_card.dart';

/// One past journal entry as the store holds it.
typedef PastJournalEntry = ({
  String id,
  DateTime date,
  String title,
  String content,
});

/// What a related record shows: its words and its day.
class RelatedRecordShown {
  const RelatedRecordShown({
    required this.ref,
    required this.text,
    required this.date,
  });
  final RelatedRecordRef ref;
  final String text;
  final DateTime date;
}

/// Areas free words may touch: all of them.
const Set<LifeDomain> _proseAreas = {
  LifeDomain.life,
  LifeDomain.health,
  LifeDomain.finance,
};

/// The sensitivity of a journal entry: every sensitive category.
RelatedRecordSensitivity journalEntrySensitivity() {
  final areas = relatedRecordSensitivityOf(_proseAreas);
  return RelatedRecordSensitivity.of({
    ...areas.categories,
    MemorySensitive.relationships,
  });
}

String _short(String s, int max) {
  final t = s.trim().replaceAll(RegExp(r'\s+'), ' ');
  return t.length <= max ? t : '${t.substring(0, max).trimRight()}…';
}

/// At most [RelatedRecordParams.limit] records of the owner's [journal] and
/// [people] that share words with [draft]; [editingId] (the entry being
/// written) is never one of them.
List<RelatedRecordShown> relatedRecordsForDraft({
  required String draft,
  required List<PastJournalEntry> journal,
  required List<PersonCard> people,
  required Set<String> enabledSensitive,
  required DateTime now,
  String? editingId,
}) {
  final shown = <String, RelatedRecordShown>{};
  final candidates = <RelatedRecordCandidate>[
    for (final e in journal)
      if (e.id.isNotEmpty)
        RelatedRecordCandidate(
          id: e.id,
          kind: RelatedRecordKind.entry,
          text: '${e.title} ${e.content}',
          occurredAt: e.date,
          sensitivity: journalEntrySensitivity(),
        ),
    for (final c in people)
      if (c.id.isNotEmpty)
        RelatedRecordCandidate(
          id: c.id,
          kind: RelatedRecordKind.entity,
          text: c.name,
          occurredAt: c.createdAt,
          sensitivity: const RelatedRecordSensitivity.of({
            MemorySensitive.relationships,
          }),
        ),
  ];
  for (final e in journal) {
    shown['entry:${e.id}'] = RelatedRecordShown(
      ref: RelatedRecordRef(RelatedRecordKind.entry, e.id),
      text: _short(e.title.trim().isNotEmpty ? e.title : e.content, 60),
      date: e.date,
    );
  }
  for (final c in people) {
    shown['entity:${c.id}'] = RelatedRecordShown(
      ref: RelatedRecordRef(RelatedRecordKind.entity, c.id),
      text: _short(c.name, 60),
      date: DateTime.tryParse(c.lastSeen ?? '') ?? c.createdAt,
    );
  }
  final found = suggestRelatedRecords(
    draft: RelatedRecordDraft(
      text: draft,
      editing: editingId == null
          ? null
          : RelatedRecordRef(RelatedRecordKind.entry, editingId),
    ),
    candidates: candidates,
    now: now,
    params: RelatedRecordParams(enabledSensitive: enabledSensitive),
  );
  return [
    for (final s in found)
      ?shown['${s.kind == RelatedRecordKind.entry ? 'entry' : 'entity'}:${s.id}'],
  ];
}
