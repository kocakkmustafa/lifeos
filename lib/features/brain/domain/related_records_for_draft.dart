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

/// One past record ready to be matched: its words are split once.
class RelatedRecordSource {
  const RelatedRecordSource(this.candidate, this.shown);
  final RelatedRecordCandidate candidate;
  final RelatedRecordShown shown;
}

RelatedRecordSource relatedJournalSource(PastJournalEntry e) {
  final text = '${e.title} ${e.content}';
  return RelatedRecordSource(
    RelatedRecordCandidate(
      id: e.id,
      kind: RelatedRecordKind.entry,
      text: text,
      terms: normalizeRelatedTokens(text),
      occurredAt: e.date,
      sensitivity: journalEntrySensitivity(),
    ),
    RelatedRecordShown(
      ref: RelatedRecordRef(RelatedRecordKind.entry, e.id),
      text: _short(e.title.trim().isNotEmpty ? e.title : e.content, 60),
      date: e.date,
    ),
  );
}

RelatedRecordSource relatedPersonSource(PersonCard c) => RelatedRecordSource(
  RelatedRecordCandidate(
    id: c.id,
    kind: RelatedRecordKind.entity,
    text: c.name,
    occurredAt: c.createdAt,
    sensitivity: const RelatedRecordSensitivity.of({
      MemorySensitive.relationships,
    }),
  ),
  RelatedRecordShown(
    ref: RelatedRecordRef(RelatedRecordKind.entity, c.id),
    text: _short(c.name, 60),
    date: DateTime.tryParse(c.lastSeen ?? '') ?? c.createdAt,
  ),
);

/// The split words of one owner's journal, kept between two looks: only an
/// entry that is new or changed is split again. The splitting is done in
/// slices, so a long journal does not hold the next key back.
class RelatedJournalWords {
  static const int slice = 50;
  final _have = <String, (PastJournalEntry, RelatedRecordSource)>{};

  /// Entries split so far.
  int split = 0;

  /// The sources of [journal], or null when [wanted] ended meanwhile.
  Future<List<RelatedRecordSource>?> of(
    List<PastJournalEntry> journal, {
    required bool Function() wanted,
  }) async {
    final out = <RelatedRecordSource>[];
    final ids = <String>{};
    var made = 0;
    for (final e in journal) {
      if (e.id.isEmpty) continue;
      ids.add(e.id);
      final had = _have[e.id];
      if (had != null && had.$1 == e) {
        out.add(had.$2);
        continue;
      }
      if (made > 0 && made % slice == 0) {
        await Future<void>.delayed(Duration.zero);
        if (!wanted()) return null;
      }
      final source = relatedJournalSource(e);
      made++;
      split++;
      _have[e.id] = (e, source);
      out.add(source);
    }
    _have.removeWhere((id, _) => !ids.contains(id));
    return out;
  }

  /// Another owner: nothing of the earlier one is kept.
  void clear() => _have.clear();
}

/// At most [RelatedRecordParams.limit] of [sources] that share words with
/// [draft].
List<RelatedRecordShown> relatedRecordsForDraft({
  required String draft,
  required List<RelatedRecordSource> sources,
  required Set<String> enabledSensitive,
  required DateTime now,
}) {
  final shown = {
    for (final s in sources) (s.shown.ref.kind, s.shown.ref.id): s.shown,
  };
  final found = suggestRelatedRecords(
    draft: RelatedRecordDraft(text: draft),
    candidates: [for (final s in sources) s.candidate],
    now: now,
    params: RelatedRecordParams(enabledSensitive: enabledSensitive),
  );
  return [for (final f in found) ?shown[(f.kind, f.id)]];
}
