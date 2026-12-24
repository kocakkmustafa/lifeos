/// L2-165 — a quick intent: a few words sent to the phone from another
/// surface (a watch now, the system assistant in L2-164), with an id the
/// sender keeps across its retries.
///
/// The words never become a record here: an accepted intent goes into the
/// chat's text box (the same inbox a share uses), and only the chat's send
/// and its confirm strip, with the owner's stored switch, write. The gate
/// gives one result per id: a retry of an accepted id is a duplicate and adds
/// nothing; an intent made for another owner (its tag is not the signed-in
/// owner's) is refused.
library;

import 'package:flutter/foundation.dart' show visibleForTesting;

import 'package:lifeos/features/today/domain/shared_capture_inbox.dart'
    show normalizeSharedText;

/// Longest words an intent may carry (a short spoken sentence).
const kQuickIntentMaxChars = 500;

/// How long an accepted id is kept: a retry inside it adds nothing.
const kQuickIntentWindow = Duration(minutes: 10);

/// Ids kept at most (the oldest go first).
const kQuickIntentMaxIds = 256;

/// The answer to a sender. [accepted] and [duplicate] both mean delivered
/// (the first delivery, then every retry of the same id inside
/// [kQuickIntentWindow]); [refused] and [invalid] are final. No answer at all
/// (the app is busy erasing, or Dart is not bound: the phone side says
/// `later`) means retry with the same id. A sender retries at most for
/// [kQuickIntentWindow], so one tap never makes two drafts.
enum QuickIntentResult {
  /// Put into the text box; the chat opens.
  accepted,

  /// This id was accepted before; nothing added.
  duplicate,

  /// Made for another owner, or carries no owner tag.
  refused,

  /// No usable id or words.
  invalid,

  /// L2-164: the owner has not allowed this kind of assistant intent, or
  /// what it needs is off in this build. Final; nothing kept.
  notAllowed,

  /// L2-164: a memory question while the phone is locked. Final; nothing
  /// kept or answered.
  locked,
}

/// L2-164: what an intent asks. A watch only saves.
enum QuickIntentKind {
  /// Words for the chat's text box.
  save,

  /// A question about the owner's own records and memory.
  memory,
}

class QuickIntent {
  const QuickIntent({
    required this.id,
    required this.ownerTag,
    required this.text,
    this.kind = QuickIntentKind.save,
  });

  /// The sender's id, the same for every retry of one tap.
  final String id;

  /// The owner tag the sender got from the phone (`widgetOwnerTag`).
  final String? ownerTag;

  /// Cleaned words.
  final String text;

  final QuickIntentKind kind;

  static final _id = RegExp(r'^[A-Za-z0-9._-]{8,64}$');

  /// Reads a message of a sender (`{'id', 'text', 'owner'}`, and `kind`
  /// `save` or `memory` from the assistant); null when the id, the words or
  /// the kind are not usable. No kind is a save.
  static QuickIntent? fromMessage(Object? message) {
    if (message is! Map) return null;
    final id = message['id'];
    final raw = message['text'];
    final owner = message['owner'];
    if (id is! String || !_id.hasMatch(id)) return null;
    if (raw is! String) return null;
    final text = normalizeSharedText(raw);
    if (text == null || text.length > kQuickIntentMaxChars) return null;
    final rawKind = message['kind'];
    final kind = switch (rawKind) {
      null || 'save' => QuickIntentKind.save,
      'memory' => QuickIntentKind.memory,
      _ => null,
    };
    if (kind == null) return null;
    return QuickIntent(
      id: id,
      ownerTag: owner is String && owner.isNotEmpty ? owner : null,
      text: text,
      kind: kind,
    );
  }
}

/// One result per id, per owner. Kept in memory as long as the text box's
/// inbox is (an intent lost with the app is delivered again by a retry).
class QuickIntentGate {
  QuickIntentGate({
    required this.ownerTag,
    @visibleForTesting DateTime Function()? now,
  }) : _now = now ?? DateTime.now;

  /// The signed-in owner's tag, read at every intent.
  final String Function() ownerTag;
  final DateTime Function() _now;
  final _seen = <String, DateTime>{};

  /// Decides for [intent]; [put] puts the words into the text box and
  /// returns false when it could not. An id is kept only when put.
  QuickIntentResult admit(QuickIntent intent, bool Function(String) put) {
    final owner = ownerTag();
    if (intent.ownerTag != owner) return QuickIntentResult.refused;
    final now = _now();
    _seen.removeWhere((_, at) => now.difference(at) >= kQuickIntentWindow);
    final key = '$owner/${intent.kind.name}/${intent.id}';
    if (_seen.containsKey(key)) return QuickIntentResult.duplicate;
    if (!put(intent.text)) return QuickIntentResult.invalid;
    _seen[key] = now;
    while (_seen.length > kQuickIntentMaxIds) {
      _seen.remove(_seen.keys.first);
    }
    return QuickIntentResult.accepted;
  }

  /// Account change or erasure: what was kept goes (a retry for the new
  /// owner is refused by its tag anyway).
  void forget() => _seen.clear();
}
