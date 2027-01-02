/// L2-085 — the screens of learning from a correction (the engine is
/// `application/story/correction_learning.dart`):
/// - after a correction on the history card the question 'only once' or
///   'always', asked only where [CorrectionLearning.offer] answers learned;
/// - 'always' opens the preview: every other record the rule would change,
///   its value now and the new one, each kept or dropped by the person; a
///   conflicting rule is settled first; nothing changes before the tap;
/// - the rules list (Settings > memory): withdraw, with or without undoing
///   its changes, and erase.
/// Behind [kCorrectionLearning], off until its release step.
///
/// In `shared` beside the history screen that asks the question.
library;

import 'package:flutter/material.dart';
import 'package:lifeos/application/story/correction_learning.dart';
import 'package:lifeos/application/story/story_history.dart';
import 'package:lifeos/domain/story/correction_rule.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_kit.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/shared/widgets/staying_snack_bar.dart';
import 'package:lifeos/shared/widgets/story_history_screen.dart'
    show storyHistoryNow;
import 'package:lifeos/shared/widgets/correction_value_words.dart';

/// Learning from a correction on screen: the question, the preview, the rules
/// list and the strip's use of the rules. Off until it is proved on a device.
const bool kCorrectionLearning = false;

/// Tests open the screens without changing the switch.
@visibleForTesting
bool debugCorrectionLearningOn = false;

/// Whether the screens of learning from a correction are offered.
bool get correctionLearningOn =>
    kCorrectionLearning || debugCorrectionLearningOn;

bool _same(Object? a, Object? b) =>
    a is num && b is num ? a.toDouble() == b.toDouble() : a == b;

/// The words of [value] for [field] of [kindId] of [owner] (null = none:
/// no rule is offered for it).
Future<String?> _valueWords(
  AppLocalizations s,
  String locale,
  String owner,
  String kindId,
  String field,
  Object? value, {
  FieldSpec? spec,
}) => ruleValueWords(
  s: s,
  locale: locale,
  ownerRef: owner,
  kindId: kindId,
  field: field,
  value: value,
  spec: spec,
);

/// Asked by the history card right after its correction of [before]: when
/// the correction was written (the record has a newer journal entry) and a
/// changed field may be learned, the person chooses 'only once' (nothing is
/// learned) or 'always' (the preview opens). Nothing while the switch is off.
Future<void> askCorrectionLearning(
  BuildContext context, {
  required StoryHistory history,
  required HistoryRecord before,
  required String Function() activeOwner,
  required DateTime Function() clock,
  CorrectionLearning? learning,
}) async {
  if (!correctionLearningOn || !context.mounted) return;
  final s = AppLocalizations.of(context)!;
  final locale = Localizations.localeOf(context).toString();
  final owner = activeOwner();
  if (owner != before.ownerRef) return;
  final l =
      learning ??
      CorrectionLearning(history: history, activeOwner: activeOwner);
  final after = (await history.list(
    owner,
  )).where((r) => r.recordId == before.recordId).firstOrNull;
  // Not written (refused, nothing changed): no question.
  if (after == null || after.journalId == before.journalId) return;
  for (final f in after.proposal?.fields ?? const <SourcedField>[]) {
    final value = f.value;
    if (value == null) continue;
    if (_same(before.proposal?.field(f.key)?.value, value)) continue;
    if (await l.offer(after, f.key) != CorrectionLearnStatus.learned) continue;
    // Both values in words, or no question: the person must see what changes.
    final old = before.proposal?.field(f.key);
    final from = await _valueWords(
      s,
      locale,
      owner,
      after.kindId,
      f.key,
      old?.value,
      spec: old?.spec,
    );
    final to = await _valueWords(
      s,
      locale,
      owner,
      after.kindId,
      f.key,
      value,
      spec: f.spec,
    );
    if (from == null || to == null) continue;
    if (!context.mounted) return;
    final choice = await showModalBottomSheet<CorrectionChoice>(
      context: context,
      builder: (ctx) => _Question(
        words: CorrectionLearning.wordsOf(after).trim(),
        from: from,
        value: to,
      ),
    );
    if (choice != CorrectionChoice.always || !context.mounted) continue;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => CorrectionPreviewScreen(
          learning: l,
          record: after,
          field: f.key,
          value: value,
          activeOwner: activeOwner,
          clock: clock,
        ),
      ),
    );
  }
}

class _Question extends StatelessWidget {
  const _Question({
    required this.words,
    required this.from,
    required this.value,
  });
  final String words;
  final String from;
  final String value;

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(LifeTokens.space4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              s.correctionLearnAsk(words, value),
              key: const Key('correction_learn_ask'),
              style: LifeType.body(context),
            ),
            const SizedBox(height: LifeTokens.space2),
            Text(
              s.correctionLearnNowNew(from, value),
              key: const Key('correction_learn_values'),
              style: LifeType.caption(context),
            ),
            const SizedBox(height: LifeTokens.space3),
            TextButton(
              key: const Key('correction_learn_once'),
              onPressed: () => Navigator.of(context).pop(CorrectionChoice.once),
              child: Text(s.correctionLearnOnce),
            ),
            FilledButton(
              key: const Key('correction_learn_always'),
              onPressed: () =>
                  Navigator.of(context).pop(CorrectionChoice.always),
              child: Text(s.correctionLearnAlways),
            ),
          ],
        ),
      ),
    );
  }
}

/// The preview of 'always': read again on every open and after a conflict is
/// settled; nothing is kept or changed before [CorrectionLearning.always].
class CorrectionPreviewScreen extends StatefulWidget {
  const CorrectionPreviewScreen({
    super.key,
    required this.learning,
    required this.record,
    required this.field,
    required this.value,
    required this.activeOwner,
    required this.clock,
  });

  final CorrectionLearning learning;
  final HistoryRecord record;
  final String field;
  final Object value;
  final String Function() activeOwner;
  final DateTime Function() clock;

  @override
  State<CorrectionPreviewScreen> createState() =>
      _CorrectionPreviewScreenState();
}

class _CorrectionPreviewScreenState extends State<CorrectionPreviewScreen> {
  late Future<_Shown> _preview;
  late AppLocalizations _s;
  late String _locale;
  bool _started = false;
  final Set<String> _dropped = {};
  bool _busy = false;

  /// The record's words in the order told; the rule holds the chosen ones
  /// (at least one), so a word like 'yesterday' can be left out.
  late final List<String> _all = _ordered(
    CorrectionLearning.wordsOf(widget.record),
  );
  late final Set<String> _words = {..._all};

  static List<String> _ordered(String text) {
    final set = correctionWordsOf(text);
    final out = <String>[];
    for (final w in text.split(RegExp(r'\s+'))) {
      for (final x in correctionWordsOf(w)) {
        if (set.contains(x) && !out.contains(x)) out.add(x);
      }
    }
    for (final x in set) {
      if (!out.contains(x)) out.add(x);
    }
    return out;
  }

  void _toggle(String word) {
    if (_busy) return;
    if (_words.contains(word) && _words.length == 1) return;
    setState(() {
      _words.contains(word) ? _words.remove(word) : _words.add(word);
      _dropped.clear();
      _preview = _read();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _s = AppLocalizations.of(context)!;
    _locale = Localizations.localeOf(context).toString();
    if (!_started) {
      _started = true;
      _preview = _read();
    }
  }

  /// The preview and the words of every value in it: each record's old
  /// value by its own field, the new one by the corrected record's field.
  Future<_Shown> _read() async {
    final p = await widget.learning.preview(
      widget.record,
      widget.field,
      widget.value,
      words: {..._words},
    );
    if (p == null) return const _Shown(null);
    final owner = widget.record.ownerRef;
    final kind = widget.record.kindId;
    final spec = widget.record.proposal?.field(widget.field)?.spec;
    Future<String> w(Object? v, FieldSpec? sp) async =>
        await _valueWords(
          _s,
          _locale,
          owner,
          kind,
          widget.field,
          v,
          spec: sp,
        ) ??
        _s.stripValueUnreadable;
    final rows = <String, (String, String)>{};
    for (final row in p.rows) {
      rows[row.record.recordId] = (
        await w(row.from, row.record.proposal?.field(widget.field)?.spec),
        await w(row.to, spec),
      );
    }
    final c = p.conflict;
    return _Shown(
      p,
      rows: rows,
      conflict: c == null ? null : await w(c.value, spec),
    );
  }

  void _tell(String text) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _settle(CorrectionRule conflict) async {
    if (_busy) return;
    setState(() => _busy = true);
    try {
      await widget.learning.withdraw(
        conflict.id,
        ownerRefNow: widget.activeOwner(),
      );
    } finally {
      if (mounted) {
        setState(() {
          _busy = false;
          _preview = _read();
        });
      }
    }
  }

  Future<void> _apply(CorrectionPreview p) async {
    if (_busy) return;
    setState(() => _busy = true);
    final s = AppLocalizations.of(context)!;
    CorrectionLearnResult r;
    try {
      r = await widget.learning.always(
        p,
        ownerRefNow: widget.activeOwner(),
        keep: {
          for (final row in p.rows)
            if (!_dropped.contains(row.record.recordId)) row.record.recordId,
        },
        now: widget.clock(),
      );
    } on Object {
      r = const CorrectionLearnResult(CorrectionLearnStatus.notOffered);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (!mounted) return;
    if (r.status == CorrectionLearnStatus.conflict) {
      setState(() {
        _preview = _read();
      });
      return;
    }
    _tell(
      r.status == CorrectionLearnStatus.learned
          ? s.correctionLearnKept(r.changed.length, r.left.length)
          : s.correctionLearnNotKept,
    );
    Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    return LifeScreenScaffold(
      title: s.correctionLearnPreviewTitle,
      showBack: true,
      child: FutureBuilder<_Shown>(
        future: _preview,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final shown = snap.data;
          final p = shown?.preview;
          if (shown == null || p == null) {
            return Padding(
              padding: const EdgeInsets.all(LifeTokens.space4),
              child: Text(
                s.correctionLearnNotKept,
                key: const Key('correction_preview_none'),
                style: LifeType.body(context),
              ),
            );
          }
          final conflict = p.conflict;
          return ListView(
            padding: const EdgeInsets.all(LifeTokens.space4),
            children: [
              if (conflict != null) ...[
                LifeCard(
                  key: const Key('correction_preview_conflict'),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        s.correctionLearnConflict(
                          shown.conflict ?? s.stripValueUnreadable,
                        ),
                        style: LifeType.body(context),
                      ),
                      TextButton(
                        key: const Key('correction_preview_settle'),
                        onPressed: _busy ? null : () => _settle(conflict),
                        child: Text(s.correctionLearnTakeBackOld),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: LifeTokens.space3),
              ],
              Text(s.correctionLearnWords, style: LifeType.caption(context)),
              Wrap(
                spacing: LifeTokens.space2,
                children: [
                  for (final w in _all)
                    FilterChip(
                      key: Key('correction_preview_word_$w'),
                      label: Text(w),
                      selected: _words.contains(w),
                      onSelected: _busy ? null : (_) => _toggle(w),
                    ),
                ],
              ),
              const SizedBox(height: LifeTokens.space3),
              Text(
                p.rows.isEmpty
                    ? s.correctionLearnPreviewNone
                    : s.correctionLearnPreviewSub,
                style: LifeType.caption(context),
              ),
              const SizedBox(height: LifeTokens.space2),
              for (final row in p.rows)
                // Its own Material: the card behind would hide the ink.
                Material(
                  type: MaterialType.transparency,
                  child: CheckboxListTile(
                    key: Key('correction_preview_${row.record.recordId}'),
                    contentPadding: EdgeInsets.zero,
                    value: !_dropped.contains(row.record.recordId),
                    onChanged: _busy
                        ? null
                        : (on) => setState(() {
                            on == true
                                ? _dropped.remove(row.record.recordId)
                                : _dropped.add(row.record.recordId);
                          }),
                    title: Text(
                      '"${CorrectionLearning.wordsOf(row.record).trim()}"',
                      style: LifeType.body(context),
                    ),
                    subtitle: Text(
                      s.correctionLearnNowNew(
                        shown.rows[row.record.recordId]?.$1 ??
                            s.stripValueUnreadable,
                        shown.rows[row.record.recordId]?.$2 ??
                            s.stripValueUnreadable,
                      ),
                      style: LifeType.caption(context),
                    ),
                  ),
                ),
              const SizedBox(height: LifeTokens.space3),
              FilledButton(
                key: const Key('correction_preview_apply'),
                // A conflict is settled first: nothing is kept over it.
                onPressed: _busy || conflict != null ? null : () => _apply(p),
                child: Text(s.correctionLearnApply),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// A preview with the words of its values (null preview = none offered).
class _Shown {
  const _Shown(this.preview, {this.rows = const {}, this.conflict});
  final CorrectionPreview? preview;

  /// Record id -> (value now, new value) in words.
  final Map<String, (String, String)> rows;
  final String? conflict;
}

/// The way in from Settings > memory; nothing while the switch is off or the
/// story offers no history.
class CorrectionRulesEntry extends StatelessWidget {
  const CorrectionRulesEntry({
    super.key,
    required this.activeOwner,
    this.learning,
  });

  final String Function() activeOwner;

  /// Tests give their own; default over [storyHistoryNow].
  final CorrectionLearning? Function()? learning;

  static CorrectionLearning? _now(String Function() owner) {
    final h = storyHistoryNow(activeOwner: owner);
    return h == null
        ? null
        : CorrectionLearning(history: h, activeOwner: owner);
  }

  @override
  Widget build(BuildContext context) {
    if (!correctionLearningOn) return const SizedBox.shrink();
    final l = (learning ?? () => _now(activeOwner))();
    if (l == null) return const SizedBox.shrink();
    final s = AppLocalizations.of(context)!;
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: TextButton.icon(
        key: const Key('correction_rules_open'),
        icon: const Icon(Icons.rule),
        label: Text(s.correctionRulesTitle),
        onPressed: () => Navigator.of(context).push(
          MaterialPageRoute<void>(
            builder: (_) =>
                CorrectionRulesScreen(learning: l, activeOwner: activeOwner),
          ),
        ),
      ),
    );
  }
}

enum _Withdraw { undo, keep }

class CorrectionRulesScreen extends StatefulWidget {
  const CorrectionRulesScreen({
    super.key,
    required this.learning,
    required this.activeOwner,
    this.clock = DateTime.now,
  });

  final CorrectionLearning learning;
  final String Function() activeOwner;
  final DateTime Function() clock;

  @override
  State<CorrectionRulesScreen> createState() => _CorrectionRulesScreenState();
}

class _CorrectionRulesScreenState extends State<CorrectionRulesScreen> {
  late Future<List<(CorrectionRule, String)>> _rules;
  late AppLocalizations _s;
  late String _locale;
  bool _started = false;
  bool _busy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _s = AppLocalizations.of(context)!;
    _locale = Localizations.localeOf(context).toString();
    if (!_started) {
      _started = true;
      _rules = _read();
    }
  }

  /// The owner's rules, each with its value in words: a choice by its
  /// label, a link by the name its record has now (gone: a plain sentence).
  Future<List<(CorrectionRule, String)>> _read() async {
    final owner = widget.activeOwner();
    return [
      for (final r in await widget.learning.rules(owner))
        (
          r,
          await _valueWords(_s, _locale, owner, r.kindId, r.field, r.value) ??
              _s.stripValueUnreadable,
        ),
    ];
  }

  void _reload() {
    final next = _read();
    setState(() {
      _rules = next;
    });
  }

  Future<void> _guard(Future<String?> Function() action) async {
    if (_busy) return;
    final s = AppLocalizations.of(context)!;
    setState(() => _busy = true);
    String? note;
    try {
      note = await action();
    } on Object {
      note = s.storyHistoryNotDone;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (!mounted) return;
    _reload();
    if (note != null) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          // With the records left named below it, it is long.
          note.contains('\n')
              ? stayingSnackBar(note, matter: Matter.correctionRules)
              : SnackBar(content: Text(note)),
        );
    }
  }

  Future<void> _withdraw(CorrectionRule rule) async {
    final s = AppLocalizations.of(context)!;
    final how = await showDialog<_Withdraw>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(s.correctionRulesWithdrawAsk),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(),
            child: Text(s.cancel),
          ),
          TextButton(
            key: const Key('correction_rules_withdraw_keep'),
            onPressed: () => Navigator.of(ctx).pop(_Withdraw.keep),
            child: Text(s.correctionRulesWithdrawKeep),
          ),
          TextButton(
            key: const Key('correction_rules_withdraw_undo'),
            onPressed: () => Navigator.of(ctx).pop(_Withdraw.undo),
            child: Text(s.correctionRulesWithdrawUndo),
          ),
        ],
      ),
    );
    if (how == null || !mounted) return;
    await _guard(() async {
      final r = await widget.learning.withdraw(
        rule.id,
        ownerRefNow: widget.activeOwner(),
        undoChanges: how == _Withdraw.undo,
        now: widget.clock(),
      );
      if (r.status != CorrectionLearnStatus.withdrawn) {
        return s.storyHistoryNotDone;
      }
      if (r.left.isEmpty) return s.storyHistoryDone;
      // The records left are named by their words.
      final words = <String>[];
      for (final rec in await widget.learning.history.list(
        widget.activeOwner(),
      )) {
        if (r.left.contains(rec.recordId)) {
          words.add('"${CorrectionLearning.wordsOf(rec).trim()}"');
        }
      }
      return [s.correctionRulesLeft(r.left.length), ...words].join('\n');
    });
  }

  Future<void> _erase(CorrectionRule rule) async {
    final s = AppLocalizations.of(context)!;
    final yes = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(s.correctionRulesEraseAsk),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(ctx).pop(false),
            child: Text(s.cancel),
          ),
          TextButton(
            key: const Key('correction_rules_erase_yes'),
            onPressed: () => Navigator.of(ctx).pop(true),
            child: Text(s.correctionRulesErase),
          ),
        ],
      ),
    );
    if (yes != true || !mounted) return;
    await _guard(() async {
      final r = await widget.learning.erase(
        rule.id,
        ownerRefNow: widget.activeOwner(),
      );
      return r == CorrectionLearnStatus.withdrawn
          ? s.storyHistoryDone
          : s.storyHistoryNotDone;
    });
  }

  @override
  Widget build(BuildContext context) {
    final s = AppLocalizations.of(context)!;
    return LifeScreenScaffold(
      title: s.correctionRulesTitle,
      showBack: true,
      child: FutureBuilder<List<(CorrectionRule, String)>>(
        future: _rules,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final list = snap.data ?? const <(CorrectionRule, String)>[];
          if (list.isEmpty) {
            return Padding(
              padding: const EdgeInsets.all(LifeTokens.space4),
              child: Text(
                s.correctionRulesEmpty,
                key: const Key('correction_rules_empty'),
                style: LifeType.body(context),
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.all(LifeTokens.space4),
            children: [
              for (final (r, value) in list)
                Padding(
                  padding: const EdgeInsets.only(bottom: LifeTokens.space3),
                  child: LifeCard(
                    key: Key('correction_rule_${r.id}'),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          s.correctionRulesRule(
                            (r.words.toList()..sort()).join(' '),
                            value,
                          ),
                          style: LifeType.body(context),
                        ),
                        if (!r.active)
                          Text(
                            s.correctionRulesWithdrawn,
                            style: LifeType.caption(context),
                          ),
                        Wrap(
                          spacing: LifeTokens.space2,
                          children: [
                            if (r.active || r.changed.isNotEmpty)
                              TextButton(
                                key: Key('correction_rule_withdraw_${r.id}'),
                                onPressed: _busy ? null : () => _withdraw(r),
                                child: Text(s.correctionRulesWithdraw),
                              ),
                            TextButton(
                              key: Key('correction_rule_erase_${r.id}'),
                              onPressed: _busy ? null : () => _erase(r),
                              child: Text(s.correctionRulesErase),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
