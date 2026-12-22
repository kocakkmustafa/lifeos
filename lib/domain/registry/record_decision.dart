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
    jsonDecode(text);
    final same = _asRustReads(text);
    if (same == null) return malformed;
    json = jsonDecode(same);
  } on FormatException {
    return malformed;
  }
  if (json is! Map<String, Object?>) return malformed;
  return RegistryValidator(nowMs: () => nowMs).validateJson(json);
}

/// The Rust parser refuses deeper records; `jsonDecode` lets them through.
const int _maxDepth = 127;

/// [json], which `jsonDecode` accepts, as the Rust parser reads it: null where
/// Rust refuses it, and `-0` as the double it is there (Dart: the integer 0).
///
/// Goes through the text, not the parsed value: of a repeated name the parsed
/// map only has the last value, but Rust also refuses for an earlier one.
String? _asRustReads(String json) {
  if (_hasLoneSurrogate(json)) return null;
  final out = StringBuffer();
  var copied = 0;
  var depth = 0;
  var i = 0;
  while (i < json.length) {
    final start = i;
    final c = json[i++];
    if (c == '"') {
      while (json[i] != '"') {
        i += json[i] == r'\' ? 2 : 1;
      }
      i++;
      final token = json.substring(start, i);
      if (_hasLoneSurrogate(jsonDecode(token) as String)) return null;
    } else if (c == '[' || c == '{') {
      if (++depth > _maxDepth) return null;
    } else if (c == ']' || c == '}') {
      depth--;
    } else if ('-0123456789'.contains(c)) {
      while (i < json.length && '+-.eE0123456789'.contains(json[i])) {
        i++;
      }
      final token = json.substring(start, i);
      if (!double.parse(token).isFinite) return null;
      if (token == '-0') {
        out.write('${json.substring(copied, i)}.0');
        copied = i;
      }
    }
  }
  return copied == 0 ? json : '$out${json.substring(copied)}';
}

/// `runes` joins real pairs, so what is left in this range has no partner.
bool _hasLoneSurrogate(String s) =>
    s.runes.any((r) => r >= 0xD800 && r <= 0xDFFF);
