/// What this app version may do with a stored record (LIFE-205). Pure.
///
/// Rust twin: `rust/crate/src/registry/decision.rs` (bridge: `registryDecide`).
/// Both pass `decisions[]` in `test/fixtures/registry/vectors.json`.
library;

import 'dart:convert';

import 'package:lifeos/domain/registry/registry_validator.dart';

enum RecordAccess {
  /// This version knows the record fully.
  editable,

  /// Written by a newer version: the kind or its version is unknown here. The
  /// raw text is kept and handed back unchanged; it is not shown or edited.
  readOnly,

  /// Not used. Its source is not deleted.
  rejected,
}

class RecordDecision {
  final RecordAccess access;

  /// Sorted by name, without repeats.
  final List<RegistryViolation> violations;

  const RecordDecision(this.access, this.violations);
}

/// Decides about [text], the raw JSON of one record. Never throws.
///
/// Keep and return [text] itself, not the parsed value: Dart turns an integer
/// beyond 64 bits into a rounded double.
RecordDecision decideRecord(String text, {required int nowMs}) {
  final violations = _violations(text, nowMs).toSet().toList()
    ..sort((a, b) => a.name.compareTo(b.name));
  const newer = {
    RegistryViolation.unknownKind,
    RegistryViolation.unknownKindVersion,
  };
  return RecordDecision(
    violations.isEmpty
        ? RecordAccess.editable
        : violations.every(newer.contains)
        ? RecordAccess.readOnly
        : RecordAccess.rejected,
    violations,
  );
}

List<RegistryViolation> _violations(String text, int nowMs) {
  const malformed = [RegistryViolation.malformedEnvelope];
  final Object? json;
  try {
    json = jsonDecode(text);
  } on FormatException {
    return malformed;
  }
  if (json is! Map<String, Object?> || !_sameInRust(json, 1)) return malformed;
  return RegistryValidator(nowMs: () => nowMs).validateJson(json);
}

/// The Rust parser refuses these; `jsonDecode` lets them through.
const int _maxDepth = 127;

bool _sameInRust(Object? value, int depth) => switch (value) {
  final double v => v.isFinite,
  final String v => !_hasLoneSurrogate(v),
  final List<Object?> v =>
    depth <= _maxDepth && v.every((e) => _sameInRust(e, depth + 1)),
  final Map<String, Object?> v =>
    depth <= _maxDepth &&
        v.entries.every(
          (e) => !_hasLoneSurrogate(e.key) && _sameInRust(e.value, depth + 1),
        ),
  _ => true,
};

/// `runes` joins real pairs, so what is left in this range has no partner.
bool _hasLoneSurrogate(String s) =>
    s.runes.any((r) => r >= 0xD800 && r <= 0xDFFF);
