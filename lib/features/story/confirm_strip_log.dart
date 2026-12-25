/// L2-056 — the words of the strip's log: an input, a field value. Pure
/// Dart; what cannot be read back is `null` (the caller then asks).
library;

import 'package:lifeos/domain/story/story_types.dart';

/// The input of a story, as kept in the log.
Map<String, Object?> encodeStoryInput(StoryInput i) => {
  'id': i.inputId,
  't': i.text,
  'w': i.ownerRef,
  'at': i.writtenAt.toIso8601String(),
  'o': i.origin.name,
  if (i.appLanguage != null) 'l': i.appLanguage,
  if (i.profileCurrency != null) 'c': i.profileCurrency,
  if (!i.currencyChosen) 'cc': false,
  'df': i.dayFirst,
  if (i.monthNames.isNotEmpty) 'm': i.monthNames,
};

StoryInput? decodeStoryInput(Object? raw) {
  if (raw is! Map) return null;
  final id = raw['id'];
  final text = raw['t'];
  final owner = raw['w'];
  final at = DateTime.tryParse('${raw['at']}');
  final origin = StoryOrigin.values
      .where((o) => o.name == raw['o'])
      .firstOrNull;
  if (id is! String || id.isEmpty || text is! String || text.isEmpty) {
    return null;
  }
  if (owner is! String || owner.isEmpty || at == null || origin == null) {
    return null;
  }
  final df = raw['df'];
  final m = raw['m'];
  return StoryInput(
    inputId: id,
    text: text,
    ownerRef: owner,
    writtenAt: at,
    origin: origin,
    appLanguage: raw['l'] is String ? raw['l'] as String : null,
    profileCurrency: raw['c'] is String ? raw['c'] as String : null,
    currencyChosen: raw['cc'] != false,
    dayFirst: df is bool ? df : null,
    monthNames: m is List ? [for (final x in m) '$x'] : const [],
  );
}

/// A value the log can keep, in words; [ok] false: it cannot be kept.
({bool ok, Object? value}) encodeFieldValue(Object? v) => switch (v) {
  null => (ok: true, value: null),
  final String s => (ok: true, value: s),
  final bool b => (ok: true, value: b),
  final int n => (ok: true, value: n),
  Money(:final minor, :final currency) => (
    ok: true,
    value: {r'$': 'm', 'n': minor, 'c': currency},
  ),
  Quantity(:final value, :final unit) when value.isFinite => (
    ok: true,
    value: {r'$': 'q', 'v': value, 'u': unit},
  ),
  _ => (ok: false, value: null),
};

/// The value back; [ok] false: it cannot be read (the field is asked).
({bool ok, Object? value}) decodeFieldValue(Object? raw) {
  if (raw == null || raw is String || raw is bool || raw is int) {
    return (ok: true, value: raw);
  }
  if (raw is Map) {
    final t = raw[r'$'];
    if (t == 'm' && raw['n'] is int && raw['c'] is String) {
      return (ok: true, value: Money(raw['n'] as int, raw['c'] as String));
    }
    final v = raw['v'];
    if (t == 'q' && v is num && raw['u'] is String) {
      return (ok: true, value: Quantity(v.toDouble(), raw['u'] as String));
    }
  }
  return (ok: false, value: null);
}
