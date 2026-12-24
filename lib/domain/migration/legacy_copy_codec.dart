/// Loss-free text form of one old value for the protected area (L2-045,
/// `requests/L2-045.md` section 2a). PURE: no store is opened.
///
/// `decode(encode(v))` equals `v` for every value the old stores hold:
/// null, bool, String, int (also beyond ±2^53), double (also NaN, ±Infinity,
/// -0.0), DateTime (microseconds, UTC flag), bytes, List, Set, Map with any
/// keys, and a typed record ([LegacyTyped], every field by its index). Any
/// other value is refused ([LegacyCodecRefused]): it is then not copied at
/// all and reported, never copied in part. Map keys are written sorted, so
/// one value has one text ([legacyDigestText]).
library;

import 'dart:convert';
import 'dart:typed_data';

/// Version of this form; stored next to every copied value.
const int kLegacyCodecVersion = 1;

/// A typed old record (a Hive type): its type name and every stored field
/// by field index, unknown indices included.
final class LegacyTyped {
  const LegacyTyped(this.type, this.fields);
  final String type;
  final Map<int, Object?> fields;

  @override
  bool operator ==(Object other) =>
      other is LegacyTyped &&
      other.type == type &&
      _deepEq(other.fields, fields);

  @override
  int get hashCode => type.hashCode;
}

/// A value the codec cannot hold without loss.
final class LegacyCodecRefused implements Exception {
  const LegacyCodecRefused(this.what);
  final String what;
  @override
  String toString() => 'LegacyCodecRefused($what)';
}

const int _maxSafe = 9007199254740991; // 2^53 - 1

/// Text of [value]; throws [LegacyCodecRefused] for a value it cannot hold.
String legacyEncode(Object? value) => jsonEncode(_enc(value));

/// The value of a text written by [legacyEncode].
Object? legacyDecode(String text) => _dec(jsonDecode(text));

/// Text for the digest of a copy: the same as [legacyEncode] (keys sorted).
String legacyDigestText(Object? value) => legacyEncode(value);

Object? _enc(Object? v) {
  if (v == null || v is bool || v is String) return v;
  if (v is int) return v.abs() <= _maxSafe ? v : {r'$int': '$v'};
  if (v is double) {
    if (v.isNaN) return {r'$num': 'NaN'};
    if (v.isInfinite) return {r'$num': v > 0 ? 'Infinity' : '-Infinity'};
    if (v == v.truncateToDouble() || v == 0) return {r'$dbl': v.toString()};
    return v;
  }
  if (v is DateTime) {
    return {r'$dt': '${v.microsecondsSinceEpoch}', r'$utc': v.isUtc};
  }
  if (v is Uint8List) return {r'$b64': base64Encode(v)};
  if (v is LegacyTyped) {
    final idx = v.fields.keys.toList()..sort();
    return {
      r'$type': v.type,
      r'$f': {for (final i in idx) '$i': _enc(v.fields[i])},
    };
  }
  if (v is List) return [for (final e in v) _enc(e)];
  if (v is Set) {
    final items = [for (final e in v) _enc(e)];
    items.sort((a, b) => jsonEncode(a).compareTo(jsonEncode(b)));
    return {r'$set': items};
  }
  if (v is Map) {
    final plain = v.keys.every((k) => k is String && !k.startsWith(r'$'));
    if (plain) {
      final keys = v.keys.cast<String>().toList()..sort();
      return {for (final k in keys) k: _enc(v[k])};
    }
    final pairs = [
      for (final e in v.entries) [_enc(e.key), _enc(e.value)],
    ];
    pairs.sort((a, b) => jsonEncode(a[0]).compareTo(jsonEncode(b[0])));
    return {r'$map': pairs};
  }
  throw LegacyCodecRefused(v.runtimeType.toString());
}

Object? _dec(Object? j) {
  if (j is List) return [for (final e in j) _dec(e)];
  if (j is! Map) return j;
  final m = j.cast<String, Object?>();
  if (m.length == 1 || (m.length == 2 && m.containsKey(r'$utc'))) {
    final tag = m.keys.firstWhere((k) => k != r'$utc');
    switch (tag) {
      case r'$int':
        return int.parse(m[tag]! as String);
      case r'$dbl':
        return double.parse(m[tag]! as String);
      case r'$num':
        return double.parse(m[tag]! as String);
      case r'$dt':
        return DateTime.fromMicrosecondsSinceEpoch(
          int.parse(m[tag]! as String),
          isUtc: m[r'$utc'] == true,
        );
      case r'$b64':
        return base64Decode(m[tag]! as String);
      case r'$set':
        return {for (final e in m[tag]! as List) _dec(e)};
      case r'$map':
        return {
          for (final p in m[tag]! as List) _dec((p as List)[0]): _dec(p[1]),
        };
    }
  }
  if (m.length == 2 && m.containsKey(r'$type') && m.containsKey(r'$f')) {
    return LegacyTyped(m[r'$type']! as String, {
      for (final e in (m[r'$f']! as Map).entries)
        int.parse(e.key as String): _dec(e.value),
    });
  }
  return {for (final e in m.entries) e.key: _dec(e.value)};
}

bool _deepEq(Object? a, Object? b) {
  // 1 and 1.0, or bytes and a plain list of ints, are not the same value.
  if ((a is int) != (b is int) || (a is double) != (b is double)) return false;
  if ((a is Uint8List) != (b is Uint8List)) return false;
  if (a is double && b is double) {
    return (a.isNaN && b.isNaN) || (a == b && a.isNegative == b.isNegative);
  }
  if (a is Uint8List && b is Uint8List) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }
  if (a is List && b is List) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!_deepEq(a[i], b[i])) return false;
    }
    return true;
  }
  if (a is Set && b is Set) {
    return a.length == b.length && a.every((x) => b.any((y) => _deepEq(x, y)));
  }
  if (a is Map && b is Map) {
    if (a.length != b.length) return false;
    for (final k in a.keys) {
      final match = b.keys.where((x) => _deepEq(x, k));
      if (match.isEmpty || !_deepEq(a[k], b[match.first])) return false;
    }
    return true;
  }
  if (a is DateTime && b is DateTime) {
    return a.microsecondsSinceEpoch == b.microsecondsSinceEpoch &&
        a.isUtc == b.isUtc;
  }
  return a == b;
}

/// Deep equality as the copy checks it (NaN equals NaN, -0.0 is not 0.0,
/// DateTime by microsecond and UTC flag, maps and sets in any order).
bool legacyDeepEquals(Object? a, Object? b) => _deepEq(a, b);
