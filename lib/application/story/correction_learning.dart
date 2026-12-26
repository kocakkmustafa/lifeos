/// L2-085 — learning from a correction (see `correction_rule.dart`).
///
/// Promises:
/// - "Only once" learns nothing; "always" makes one rule of the owner.
/// - Nothing is learned while the learning switch is off, nor in a sensitive
///   area (money, health, people) whose memory permission is off or not
///   answered (L2-096); a rule of such an area also changes no new record.
/// - Before any saved record is changed the person sees the preview: every
///   record the rule would change, with its value now and the new one. Only
///   the records the person keeps in the preview change, each as ONE
///   journaled correction through the history (undone like any correction);
///   a record changed since the preview is left as it is.
/// - The rule can be taken back: it then changes nothing any more, and on
///   request its own changes are undone where they still stand.
/// - Off until its release step: nothing in the app calls it yet.
library;

import 'package:lifeos/application/story/correction_fields.dart';
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/domain/story/correction_rule.dart';
import 'package:lifeos/domain/story/story_types.dart';

/// The owner's rules, kept per owner.
abstract interface class CorrectionRuleStore {
  /// Every rule of [ownerRef], withdrawn ones too; another owner's never.
  Future<List<CorrectionRule>> rules(String ownerRef);

  /// Adds or replaces the rule with the same id under its owner.
  Future<void> put(CorrectionRule rule);

  /// Removes the rule [ruleId] of [ownerRef]; nothing when it is not there.
  Future<void> remove(String ownerRef, String ruleId);
}

/// Whether learning is allowed in an area now (learning switch and memory
/// permission of the area).
typedef CorrectionLearningAllowed = Future<bool> Function(CorrectionArea area);

/// Bound at start (`correction_learning_binding.dart`); null = not bound,
/// nothing is learned.
abstract final class CorrectionLearningPorts {
  static CorrectionRuleStore? store;
  static CorrectionLearningAllowed? allowed;
}

/// One record a rule would change.
class CorrectionPreviewRow {
  const CorrectionPreviewRow({
    required this.record,
    required this.from,
    required this.to,
  });
  final HistoryRecord record;
  final Object? from;
  final Object to;
}

class CorrectionPreview {
  const CorrectionPreview({
    required this.rule,
    required this.rows,
    this.conflict,
  });

  /// The rule as it would be kept (not kept yet).
  final CorrectionRule rule;
  final List<CorrectionPreviewRow> rows;

  /// An active rule of the same words and field with another value: the
  /// person settles it first (withdraws it); nothing is kept over it.
  final CorrectionRule? conflict;
}

enum CorrectionLearnStatus {
  learned,

  /// Learning switch off, or the area's permission off or not answered.
  notAllowed,

  /// No learnable field (text, unknown kind, no words, no store).
  notOffered,
  foreignOwner,
  conflict,
  withdrawn,
  unknownRule,
}

class CorrectionLearnResult {
  const CorrectionLearnResult(
    this.status, {
    this.rule,
    this.changed = const [],
    this.left = const [],
  });
  final CorrectionLearnStatus status;
  final CorrectionRule? rule;

  /// Record ids changed (learn) or put back (withdraw).
  final List<String> changed;

  /// Record ids left as they are: changed since the preview, or (withdraw)
  /// changed since the rule's change, so its undo would take more back.
  final List<String> left;
}

class CorrectionLearning {
  CorrectionLearning({
    required this.history,
    required this._activeOwner,
    CorrectionRuleStore? Function()? store,
    CorrectionLearningAllowed? Function()? allowed,
    int Function()? clock,
    String Function()? newId,
  }) : _store = store ?? (() => CorrectionLearningPorts.store),
       _allowed = allowed ?? (() => CorrectionLearningPorts.allowed),
       _clock = clock ?? (() => DateTime.now().millisecondsSinceEpoch),
       _newId = newId ?? _defaultId;

  final StoryHistory history;
  final String Function() _activeOwner;
  final CorrectionRuleStore? Function() _store;
  final CorrectionLearningAllowed? Function() _allowed;
  final int Function() _clock;
  final String Function() _newId;

  static int _n = 0;
  static String _defaultId() =>
      'rule-${DateTime.now().microsecondsSinceEpoch}-${_n++}';

  /// The words of the part of the story a record was saved from.
  static String wordsOf(HistoryRecord r) {
    final s = r.origin.story;
    final start = r.origin.start.clamp(0, s.length);
    final end = r.origin.end.clamp(start, s.length);
    return s.substring(start, end);
  }

  static bool _same(Object? a, Object? b) =>
      a is num && b is num ? a == b || a.toDouble() == b.toDouble() : a == b;

  /// Whether the area of [kindId] may learn now. Unbound = no.
  Future<bool> _areaAllowed(String kindId) async {
    final area = correctionAreaOf(kindId);
    final allowed = _allowed();
    if (area == null || allowed == null) return false;
    try {
      return await allowed(area);
    } on Object {
      return false; // a permission that cannot be read counts as off
    }
  }

  /// A field [f] of [kindId] a rule's [value] may go to: the one check of
  /// [ruleValueFits] (never free text, a day or a time; only a value with
  /// words for the person).
  static bool _learnable(String kindId, SourcedField? f, Object value) =>
      f != null && ruleValueFits(kindId, f, value);

  /// The history can change [field] of [r]: a fixed one (the type of a
  /// holding) is neither asked about nor listed as a change to come.
  static bool _changeable(HistoryRecord r, String field) =>
      r.editable?.contains(field) ?? true;

  /// The rule's value fits [now]: the same kind of value, and a quantity or
  /// an amount only in the same unit or currency (1500 ml never goes to a
  /// sleep in hours).
  static bool _fits(Object? now, Object value) => switch ((now, value)) {
    (Quantity a, Quantity b) => a.unit == b.unit,
    (Money a, Money b) => a.currency == b.currency,
    (Quantity _, _) || (Money _, _) || (_, Quantity _) || (_, Money _) => false,
    (num _, num _) || (bool _, bool _) || (String _, String _) => true,
    (null, _) => true,
    _ => false,
  };

  /// An active rule of the owner with the same kind, field and words but
  /// another value.
  Future<CorrectionRule?> _conflictOf(CorrectionRule rule) async {
    for (final r in await _store()!.rules(rule.ownerRef)) {
      if (r.id != rule.id &&
          r.active &&
          r.ownerRef == rule.ownerRef &&
          r.kindId == rule.kindId &&
          r.field == rule.field &&
          r.words.length == rule.words.length &&
          r.words.containsAll(rule.words) &&
          !_same(r.value, rule.value)) {
        return r;
      }
    }
    return null;
  }

  /// Whether "always" is offered for [field] of [record]: a storable field of
  /// a kind in one of the five areas, the area allowed, a store bound.
  Future<CorrectionLearnStatus> offer(
    HistoryRecord record,
    String field,
  ) async {
    if (_activeOwner() != record.ownerRef) {
      return CorrectionLearnStatus.foreignOwner;
    }
    final f = record.proposal?.field(field);
    // The check every save asks too ([ruleValueFits] here, with the field
    // at hand; [ruleValueKeepable] where only the rule is): a value a rule
    // can never keep is not asked about. The screen also asks for words.
    if (_store() == null ||
        f == null ||
        !_changeable(record, field) ||
        !ruleValueFits(record.kindId, f, f.value) ||
        correctionWordsOf(wordsOf(record)).isEmpty) {
      return CorrectionLearnStatus.notOffered;
    }
    if (!await _areaAllowed(record.kindId)) {
      return CorrectionLearnStatus.notAllowed;
    }
    return CorrectionLearnStatus.learned;
  }

  /// The preview of "always" after [record]'s [field] was corrected to
  /// [value]: the rule and every OTHER saved record of the owner it would
  /// change. Nothing is kept or changed here. Null when "always" is not
  /// offered ([offer]). [words] narrows the rule (default: the record's
  /// words); words not in the record are refused.
  Future<CorrectionPreview?> preview(
    HistoryRecord record,
    String field,
    Object value, {
    Set<String>? words,
  }) async {
    final own0 = record.proposal?.field(field);
    if (own0 == null || !ruleValueFits(record.kindId, own0, value)) {
      return null;
    }
    if (!_fits(own0.value, value)) return null;
    if (await offer(record, field) != CorrectionLearnStatus.learned) {
      return null;
    }
    final own = correctionWordsOf(wordsOf(record));
    final w = words ?? own;
    if (w.isEmpty || !own.containsAll(w)) return null;
    final rule = CorrectionRule(
      id: _newId(),
      ownerRef: record.ownerRef,
      kindId: record.kindId,
      field: field,
      value: value,
      words: w,
      createdAt: _clock(),
    );
    final conflict = await _conflictOf(rule);
    final rows = <CorrectionPreviewRow>[];
    for (final r in await history.list(record.ownerRef)) {
      if (r.recordId == record.recordId || !r.canCorrect) continue;
      if (!_changeable(r, field)) continue;
      if (!rule.meets(r.kindId, wordsOf(r))) continue;
      final now = r.proposal!.field(field);
      if (now == null ||
          !_learnable(r.kindId, now, value) ||
          _same(now.value, value)) {
        continue;
      }
      if (!_fits(now.value, value)) continue;
      rows.add(CorrectionPreviewRow(record: r, from: now.value, to: value));
    }
    return CorrectionPreview(rule: rule, rows: rows, conflict: conflict);
  }

  /// "Always": keeps [p]'s rule and changes the records of the preview the
  /// person kept ([keep], record ids; empty = change none, the rule holds
  /// for new records only). Each change is one journaled correction.
  Future<CorrectionLearnResult> always(
    CorrectionPreview p, {
    required String ownerRefNow,
    required Set<String> keep,
    required DateTime now,
  }) async {
    var rule = p.rule;
    if (ownerRefNow != rule.ownerRef || _activeOwner() != rule.ownerRef) {
      return const CorrectionLearnResult(CorrectionLearnStatus.foreignOwner);
    }
    final store = _store();
    if (store == null ||
        !ruleValueKeepable(rule.kindId, rule.field, rule.value)) {
      return const CorrectionLearnResult(CorrectionLearnStatus.notOffered);
    }
    // The permission is read again: it may have been switched off since.
    if (!await _areaAllowed(rule.kindId)) {
      return const CorrectionLearnResult(CorrectionLearnStatus.notAllowed);
    }
    // A conflict is read again from the store: one kept since the preview
    // counts too. The person settles it first.
    final conflict = p.conflict ?? await _conflictOf(rule);
    if (conflict != null) {
      return CorrectionLearnResult(
        CorrectionLearnStatus.conflict,
        rule: conflict,
      );
    }
    final existing = [
      for (final r in await store.rules(rule.ownerRef))
        if (r.id == rule.id) r,
    ];
    // The same tap again: the rule stands and only what a cut left undone is
    // finished (a correction under the rule's key never writes twice).
    if (existing.isNotEmpty && !existing.single.active) {
      return CorrectionLearnResult(
        CorrectionLearnStatus.withdrawn,
        rule: existing.single,
      );
    }
    // A stored rule wins over the preview's copy (its value is what holds).
    if (existing.isNotEmpty) rule = existing.single;
    final journal = [...?existing.firstOrNull?.changed];
    final done = {for (final c in journal) c.split('|').first};
    if (existing.isEmpty) await store.put(rule);
    final current = {
      for (final r in await history.list(rule.ownerRef)) r.recordId: r,
    };
    final changed = <String>[], left = <String>[];
    for (final row in p.rows) {
      final id = row.record.recordId;
      if (!keep.contains(id) || done.contains(id)) continue;
      final r = current[id];
      final f = r?.proposal?.field(rule.field);
      // Changed since the preview, gone, or a row the rule does not meet (a
      // preview not made here): left as it is.
      if (r == null ||
          f == null ||
          !_learnable(rule.kindId, f, rule.value) ||
          // Already at the rule's value: a cut run wrote it; asked again under
          // the rule's key it answers that write, so its id is kept.
          !(_same(f.value, row.from) || _same(f.value, rule.value)) ||
          !_fits(f.value, rule.value) ||
          !rule.meets(r.kindId, wordsOf(r))) {
        left.add(id);
        continue;
      }
      final res = await history.correct(
        r,
        {rule.field: rule.value},
        ownerRefNow: ownerRefNow,
        actionId: 'rule:${rule.id}',
        now: now,
      );
      if (res.written && res.journalId != null) {
        changed.add(id);
        journal.add('$id|${res.journalId}');
      } else {
        left.add(id);
      }
    }
    // Read again before the journal is kept: a rule erased meanwhile is not
    // written back, and one withdrawn meanwhile stays withdrawn.
    final stands = [
      for (final r in await store.rules(rule.ownerRef))
        if (r.id == rule.id) r,
    ];
    if (stands.isEmpty) {
      return CorrectionLearnResult(
        CorrectionLearnStatus.withdrawn,
        changed: changed,
        left: left,
      );
    }
    final kept = stands.single.copyWith(changed: journal);
    await store.put(kept);
    return CorrectionLearnResult(
      // Withdrawn meanwhile: said so, its changes stay in its journal.
      kept.active
          ? CorrectionLearnStatus.learned
          : CorrectionLearnStatus.withdrawn,
      rule: kept,
      changed: changed,
      left: left,
    );
  }

  /// The owner's rules, newest first (withdrawn ones too, marked).
  Future<List<CorrectionRule>> rules(String ownerRef) async {
    final store = _store();
    if (store == null || _activeOwner() != ownerRef) return const [];
    final all = [
      for (final r in await store.rules(ownerRef))
        if (r.ownerRef == ownerRef) r,
    ]..sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return all;
  }

  /// Takes the rule back: it changes nothing any more. With [undoChanges]
  /// its own changes are undone where they still stand (a record changed
  /// since stays and is named in [CorrectionLearnResult.left]).
  Future<CorrectionLearnResult> withdraw(
    String ruleId, {
    required String ownerRefNow,
    bool undoChanges = false,
    DateTime? now,
  }) async {
    final store = _store();
    if (store == null) {
      return const CorrectionLearnResult(CorrectionLearnStatus.notOffered);
    }
    if (_activeOwner() != ownerRefNow) {
      return const CorrectionLearnResult(CorrectionLearnStatus.foreignOwner);
    }
    final hits = [
      for (final r in await store.rules(ownerRefNow))
        if (r.id == ruleId && r.ownerRef == ownerRefNow) r,
    ];
    if (hits.isEmpty) {
      return const CorrectionLearnResult(CorrectionLearnStatus.unknownRule);
    }
    var rule = hits.single;
    if (rule.active) {
      rule = rule.copyWith(withdrawnAt: _clock());
      await store.put(rule);
    }
    final back = <String>[], left = <String>[];
    if (undoChanges && rule.changed.isNotEmpty) {
      final current = {
        for (final r in await history.list(ownerRefNow)) r.recordId: r,
      };
      final rest = <String>[];
      for (final c in rule.changed) {
        final i = c.indexOf('|');
        if (i <= 0) continue; // a broken entry is dropped, never guessed
        final id = c.substring(0, i), jid = c.substring(i + 1);
        final r = current[id];
        if (r == null) {
          left.add(id);
          rest.add(c);
          continue;
        }
        final res = await history.undo(
          r,
          jid,
          ownerRefNow: ownerRefNow,
          now: now,
        );
        if (res.status == HistoryStatus.applied ||
            res.status == HistoryStatus.duplicate) {
          back.add(id);
        } else {
          left.add(id);
          rest.add(c);
        }
      }
      rule = rule.copyWith(changed: rest);
      await store.put(rule);
    }
    return CorrectionLearnResult(
      CorrectionLearnStatus.withdrawn,
      rule: rule,
      changed: back,
      left: left,
    );
  }

  /// Removes the rule whole (its words and value leave the phone's store);
  /// what it changed stays as it stands. Withdraw first to undo changes.
  Future<CorrectionLearnStatus> erase(
    String ruleId, {
    required String ownerRefNow,
  }) async {
    final store = _store();
    if (store == null) return CorrectionLearnStatus.notOffered;
    if (_activeOwner() != ownerRefNow) {
      return CorrectionLearnStatus.foreignOwner;
    }
    final known = (await store.rules(
      ownerRefNow,
    )).any((r) => r.id == ruleId && r.ownerRef == ownerRefNow);
    if (!known) return CorrectionLearnStatus.unknownRule;
    await store.remove(ownerRefNow, ruleId);
    return CorrectionLearnStatus.withdrawn;
  }

  /// A NEW proposal of [ownerRef] told in [text] (the words of ITS part of
  /// the story, not the whole story): the fields the owner's
  /// active rules give, while the area may learn. Two rules that give one
  /// field different values change nothing there (never guessed).
  Future<Proposal> adjust(String ownerRef, Proposal p, String text) async {
    final store = _store();
    if (store == null || _activeOwner() != ownerRef) return p;
    if (!await _areaAllowed(p.kindId)) return p;
    final byField = <String, Set<Object>>{};
    for (final r in await store.rules(ownerRef)) {
      if (!r.active || r.ownerRef != ownerRef) continue;
      if (!r.meets(p.kindId, text)) continue;
      final f = p.field(r.field);
      if (f == null ||
          !_learnable(p.kindId, f, r.value) ||
          !_fits(f.value, r.value)) {
        continue;
      }
      (byField[r.field] ??= {}).add(r.value);
    }
    var out = p;
    for (final MapEntry(key: field, value: values) in byField.entries) {
      if (values.length != 1) continue;
      final v = values.single;
      if (_same(out.field(field)?.value, v)) continue;
      try {
        out = out.withField(field, v);
      } on ArgumentError {
        continue; // a value the kind no longer takes
      }
    }
    return out;
  }
}
