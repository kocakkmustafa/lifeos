/// L2-096 — the chat's control of what the app learned: show, correct,
/// forget, switch off. A forget and a correction change nothing until the
/// person confirms the one fact they mean; several facts that fit are shown
/// to choose from, never all changed at once. A forgotten fact stays
/// forgotten: the store keeps its mark, so a derived fact is not made again,
/// and a corrected derived fact is replaced by the person's own words (the
/// derived one is forgotten, so the next derivation does not bring it back).
library;

import 'package:lifeos/application/story/circumflex.dart';
import 'package:lifeos/domain/ai/memory_fact.dart';
import 'package:lifeos/domain/memory/memory_command.dart';
import 'package:lifeos/domain/memory/memory_question_parser.dart';

/// What the control needs of the memory store of the signed-in owner.
abstract interface class MemoryControlPort {
  /// Facts in use now (no forgotten one).
  Future<List<MemoryFact>> active();

  /// Forgets [id] with a mark that keeps it from coming back; true when
  /// written.
  /// [owner]: written only while that owner is signed in.
  Future<bool> forget(String id, {String? owner});

  /// The person's own fact gets [content]; true when written.
  Future<bool> edit(String id, String content, {String? owner});

  /// A new fact in the person's words.
  Future<MemoryFact> addOwn(String content, {String? category, String? owner});

  /// A sensitive category ('health', 'finance', 'relationships') on or off.
  Future<void> setCategory(String category, bool on);

  /// All learning on or off.
  Future<void> setLearning(bool on);
}

enum MemoryReplyKind {
  /// [MemoryReply.facts] is what the app knows.
  shown,

  /// No fact fits the words; nothing changed.
  notFound,

  /// Several facts fit; the person chooses one ([MemoryReply.facts]).
  choose,

  /// One fact fits; it changes only after the person's yes
  /// ([MemoryReply.facts] holds it, [MemoryReply.preview] the new words).
  confirm,

  /// The change is written.
  done,

  /// The store did not write it; nothing changed.
  failed,
}

class MemoryReply {
  const MemoryReply(this.kind, {this.facts = const [], this.preview});
  final MemoryReplyKind kind;
  final List<MemoryFact> facts;

  /// For a correction: the fact's words after the change.
  final String? preview;
}

class MemoryChatControl {
  MemoryChatControl(this._port);
  final MemoryControlPort _port;

  /// The first answer to [command]. [confirmedId] is the id of the fact the
  /// person said yes to (after a [MemoryReplyKind.confirm] or picked after a
  /// [MemoryReplyKind.choose]); without it a forget or a correction writes
  /// nothing. [shownContent] is the fact's words the person saw: when the
  /// fact changed since, nothing is written ([MemoryReplyKind.notFound]).
  /// [owner]: every write lands in that owner's memory or nowhere.
  Future<MemoryReply> handle(
    MemoryCommand command, {
    String? confirmedId,
    String? shownContent,
    String? owner,
  }) async {
    switch (command) {
      case ShowMemory():
        return MemoryReply(MemoryReplyKind.shown, facts: await _port.active());
      case SwitchMemory(:final on, :final category):
        try {
          category == null
              ? await _port.setLearning(on)
              : await _port.setCategory(category, on);
        } on Object {
          return const MemoryReply(MemoryReplyKind.failed);
        }
        return const MemoryReply(MemoryReplyKind.done);
      case ForgetMemory(:final target):
        final pick = await _pick(target, confirmedId, shownContent);
        if (pick.$2 != null) return pick.$2!;
        final fact = pick.$1!;
        if (confirmedId == null) {
          return MemoryReply(MemoryReplyKind.confirm, facts: [fact]);
        }
        return _done(await _port.forget(fact.id, owner: owner));
      case CorrectMemory(:final target, :final replacement):
        final pick = await _pick(target, confirmedId, shownContent);
        if (pick.$2 != null) return pick.$2!;
        final fact = pick.$1!;
        final next = replaceWords(fact.content, target, replacement);
        // Words that change nothing (also only in case) are no correction.
        if (next == null ||
            next.trim().isEmpty ||
            next.trim().toLowerCase() == fact.content.trim().toLowerCase()) {
          return const MemoryReply(MemoryReplyKind.notFound);
        }
        if (confirmedId == null) {
          return MemoryReply(
            MemoryReplyKind.confirm,
            facts: [fact],
            preview: next,
          );
        }
        if (!fact.isDerived) {
          return _done(await _port.edit(fact.id, next, owner: owner));
        }
        // A derived fact is made again from the records with its old words:
        // the person's words are written first as their own fact, then the
        // derived one is forgotten. When the forget fails the own fact is
        // taken back, so a failure leaves memory as it was.
        // The store joins equal words into the fact that has them: only an
        // own fact this correction made new is ever taken back.
        final before = {for (final f in await _port.active()) f.id};
        final MemoryFact own;
        try {
          own = await _port.addOwn(next, category: fact.category, owner: owner);
        } on Object {
          return const MemoryReply(MemoryReplyKind.failed);
        }
        if (own.id == fact.id) return const MemoryReply(MemoryReplyKind.failed);
        final madeNew = !before.contains(own.id);
        var forgotten = false;
        try {
          forgotten = await _port.forget(fact.id, owner: owner);
        } on Object {
          forgotten = false;
        }
        if (!forgotten) {
          if (madeNew) {
            try {
              await _port.forget(own.id, owner: owner);
            } on Object {
              // The own fact stays visible on the memory screen.
            }
          }
          return const MemoryReply(MemoryReplyKind.failed);
        }
        return const MemoryReply(MemoryReplyKind.done);
    }
  }

  MemoryReply _done(bool ok) =>
      MemoryReply(ok ? MemoryReplyKind.done : MemoryReplyKind.failed);

  /// The one fact [target] names, or the reply when there is not exactly
  /// one (a [confirmedId] picks among several; one that does not fit the
  /// words is not taken).
  Future<(MemoryFact?, MemoryReply?)> _pick(
    String target,
    String? confirmedId, [
    String? shownContent,
  ]) async {
    final hits = factsNamedBy(target, await _port.active());
    if (hits.isEmpty) {
      return (null, const MemoryReply(MemoryReplyKind.notFound));
    }
    if (confirmedId != null) {
      final chosen = hits
          .where((f) => f.id == confirmedId)
          .where((f) => shownContent == null || f.content == shownContent)
          .firstOrNull;
      return chosen == null
          ? (null, const MemoryReply(MemoryReplyKind.notFound))
          : (chosen, null);
    }
    if (hits.length > 1) {
      return (null, MemoryReply(MemoryReplyKind.choose, facts: hits));
    }
    return (hits.single, null);
  }
}

/// Facts whose words hold [target] (letters folded as in the memory
/// questions); a fact whose whole words stand in the target counts too.
List<MemoryFact> factsNamedBy(String target, List<MemoryFact> facts) {
  final t = _words(target);
  if (t.isEmpty) return const [];
  return [
    for (final f in facts)
      if (!f.deleted)
        if (_words(f.content) case final c
            when c.isNotEmpty && (c.contains(t) || t.contains(c)))
          f,
  ];
}

String _words(String s) => MemoryQuestionParser.normalize(withoutCircumflex(s));

/// [content] with [target] (case and Turkish letters folded, the circumflex
/// aside; the place spelled nearest to it, the first of equals) replaced by
/// [replacement]; the whole content when the target holds it; null when the
/// target is not in it.
String? replaceWords(String content, String target, String replacement) {
  final c = _words(content);
  final t = _words(target);
  if (t.isEmpty) return null;
  if (t.contains(c)) return replacement;
  // Find the target in the content as written: same length after folding
  // letter by letter, so the index carries over.
  final free = circumflexFree(content);
  final low = _fold(free.text), tl = _fold(withoutCircumflex(target).trim());
  final place = placeNaming(content, target.trim(), [
    if (tl.isNotEmpty)
      for (var at = low.indexOf(tl); at >= 0; at = low.indexOf(tl, at + 1))
        (free.at[at], free.at[at + tl.length]),
  ]);
  if (place == null) return null;
  return content.replaceRange(place.$1, place.$2, replacement);
}

String _fold(String s) {
  final b = StringBuffer();
  for (final r in s.split('')) {
    final l = switch (r) {
      'I' || 'İ' || 'ı' => 'i',
      _ => r.toLowerCase(),
    };
    b.write(l.length == 1 ? l : r);
  }
  return b.toString();
}
