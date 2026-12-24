/// L2-062 — small helpers every kind may use: the day field, the place of a
/// number in the words, the answer of the gate in story terms. Leaves may
/// import it; only L2-062 changes it.
library;

import 'package:lifeos/domain/capture/capture_candidate_days.dart';
import 'package:lifeos/domain/story/story_kind.dart';
import 'package:lifeos/domain/story/story_types.dart';
import 'package:lifeos/domain/write_gate/write_types.dart';

/// 'yyyy-MM-dd' of a local day.
String storyDay(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-'
    '${d.month.toString().padLeft(2, '0')}-'
    '${d.day.toString().padLeft(2, '0')}';

/// The local day of 'yyyy-MM-dd'; null when it is no real day.
DateTime? parseStoryDay(String? s) {
  if (s == null) return null;
  final m = RegExp(r'^(\d{4})-(\d{2})-(\d{2})$').firstMatch(s);
  if (m == null) return null;
  final y = int.parse(m.group(1)!), mo = int.parse(m.group(2)!);
  final d = int.parse(m.group(3)!);
  final t = DateTime(y, mo, d);
  return t.year == y && t.month == mo && t.day == d ? t : null;
}

/// The day field after the story rule: asked when the rule asks; else the
/// said day (its words as span when found in [text] from [near]) or the day
/// the story was written. Conversion `dayWords` names that the day comes
/// from day words or their absence.
SourcedField storyDayField(
  ResolvedDay day, {
  required DateTime writtenAt,
  required String text,
  required int near,
  String? phrase,
}) {
  if (day.ask) {
    return const SourcedField(
      key: 'day',
      spec: DaySpec(),
      checkFields: {SourceField.day},
    );
  }
  SourceSpan? span;
  if (day.named && phrase != null && phrase.isNotEmpty) {
    final at = _nearest(text, phrase, near);
    if (at >= 0) span = SourceSpan(at, at + phrase.length);
  }
  return SourcedField(
    key: 'day',
    spec: const DaySpec(),
    value: storyDay(day.date ?? writtenAt),
    span: span,
    conversion: SourceConversion.dayWords,
    checkFields: const {SourceField.day},
  );
}

int _nearest(String text, String phrase, int near) {
  final lower = text.toLowerCase();
  final p = phrase.toLowerCase();
  var best = -1;
  for (var at = lower.indexOf(p); at >= 0; at = lower.indexOf(p, at + 1)) {
    if (best < 0 || (at - near).abs() < (best - near).abs()) best = at;
  }
  return best;
}

/// Where [raw] stands in [text], searching from [from]; -1 when it is not
/// there as written.
int placeOf(String text, String raw, int from) {
  if (raw.isEmpty || from < 0) return -1;
  final at = text.indexOf(raw, from);
  return at >= 0 ? at : text.indexOf(raw);
}

final _number = RegExp(r'\d+(?:[.,\s]\d{3})*(?:[.,]\d+)?');

/// The first number of [segment] that reads as [value] (or its first number
/// when none does), as a span of the story; null when it has no digit.
/// [conversion] is `asWritten` when the number reads as [value].
(SourceSpan, SourceConversion)? numberSpan(
  String segment,
  int offset,
  double value, {
  SourceConversion otherwise = SourceConversion.wordsToNumber,
}) {
  final matches = _number.allMatches(segment).toList();
  if (matches.isEmpty) {
    // Spelled numbers: the whole segment is the source, never a wrong digit.
    return segment.trim().isEmpty
        ? null
        : (SourceSpan(offset, offset + segment.length), otherwise);
  }
  for (final m in matches) {
    // The reader already chose one reading ([captureAmountSure]); the span
    // points at the number that allows it. A model value must instead read
    // one way only ([readsAsWritten]).
    if (_reads(m.group(0)!).any((n) => (n - value).abs() < 1e-9)) {
      return (
        SourceSpan(offset + m.start, offset + m.end),
        SourceConversion.asWritten,
      );
    }
  }
  // No number reads as [value]: the whole segment, not the first number.
  return (SourceSpan(offset, offset + segment.length), otherwise);
}

/// True when a number written in [segment] reads exactly as [value] (every
/// reading of an ambiguous separator must agree).
bool readsAsWritten(String segment, double value) {
  for (final m in _number.allMatches(segment)) {
    final r = _reads(m.group(0)!).toSet();
    if (r.isNotEmpty && r.every((n) => (n - value).abs() < 1e-9)) return true;
  }
  return false;
}

/// Every way [s] can be read: decimal comma or point, or grouped thousands.
Iterable<double> _reads(String s) sync* {
  final t = s.replaceAll(' ', '');
  final direct = double.tryParse(t.replaceAll(',', '.'));
  if (direct != null) yield direct;
  final grouped = double.tryParse(
    t.replaceAll(RegExp(r'[.,](?=\d{3}(?!\d))'), '').replaceAll(',', '.'),
  );
  if (grouped != null) yield grouped;
}

/// The gate's answer in story terms.
///
/// [failedLeavesNoRow]: the gate of the caller rolls a failed write back
/// whole and keeps no journal row (the main database gate), so the same key
/// may be tried again; a failed answer then keeps the attempt.
KindWriteResult storyResultOf(
  WriteResult r,
  String recordId, {
  bool failedLeavesNoRow = false,
}) {
  // Only an applied row is a duplicate: a rolled-back or failed key wrote
  // nothing.
  if (r.duplicate && r.status == WriteStatus.applied) {
    return KindWriteResult(
      StoryWriteStatus.duplicate,
      journalId: r.journalId,
      recordId: recordId,
    );
  }
  return switch (r.status) {
    WriteStatus.applied => KindWriteResult(
      StoryWriteStatus.applied,
      journalId: r.journalId,
      recordId: recordId,
    ),
    WriteStatus.rejected => KindWriteResult(
      StoryWriteStatus.rejected,
      error: r.error,
    ),
    WriteStatus.rolledBack || WriteStatus.failed => KindWriteResult(
      StoryWriteStatus.failed,
      error: r.error,
      keySpent:
          !(failedLeavesNoRow &&
              r.status == WriteStatus.failed &&
              !r.duplicate),
    ),
  };
}
