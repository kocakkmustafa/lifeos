import 'dart:convert';

import 'package:crypto/crypto.dart';

/// L2-040 — the key the old surfaces get for the capture [key] of
/// [ownerRef]: ids derived from it are owner-bound (a finance entry id is
/// one key of a box all owners share) and safe as store keys.
String surfaceKey(String ownerRef, String key) {
  final digest = sha256.convert(utf8.encode(jsonEncode([ownerRef, key])));
  return 'cap-${digest.toString().substring(0, 40)}';
}

/// The capture key a record id begins with (`key` or `key-type`), or null.
String? surfaceKeyIn(String recordId) =>
    _surfaceKey.matchAsPrefix(recordId)?.group(0);

/// Every capture key named in [text].
Iterable<String> surfaceKeysIn(String text) =>
    _surfaceKey.allMatches(text).map((m) => m[0]!);

final _surfaceKey = RegExp('cap-[0-9a-f]{40}');
