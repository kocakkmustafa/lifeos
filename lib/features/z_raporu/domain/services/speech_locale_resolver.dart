/// Select only an identifier actually advertised by the native recognizer.
/// Hyphen/underscore and case normalization is for comparison only: the exact
/// SDK identifier is returned. No region or default recognition language is
/// invented. List membership is not a recognition/offline capability promise.
String? resolveSpeechLocale(
  String requestedTag,
  Iterable<String> availableLocaleIds,
) {
  final requested = _comparableTag(requestedTag);
  if (requested == null) return null;
  final available = availableLocaleIds.toList(growable: false);
  for (final id in available) {
    if (_comparableTag(id) == requested) return id;
  }
  final language = requested.split('-').first;
  for (final id in available) {
    final candidate = _comparableTag(id);
    if (candidate == null || candidate.split('-').first != language) continue;
    // Only Simplified Chinese is shipped. Never reinterpret a Hans request
    // as Traditional Chinese because it happened to be first in locales().
    if (language == 'zh' && !_sameChineseScript(requested, candidate)) continue;
    return id;
  }
  return null;
}

// This is a conservative comparison shape, not an IANA registry validator.
// The caller supplies Locale.toLanguageTag(); IDs come from SDK locales().
String? _comparableTag(String value) {
  final tag = value.trim().replaceAll('_', '-');
  if (!RegExp(r'^[a-zA-Z]{2,8}(?:-[a-zA-Z0-9]{1,8})*$').hasMatch(tag)) {
    return null;
  }
  return tag.toLowerCase();
}

String? _chineseScript(String tag) {
  final parts = tag.split('-');
  if (parts.contains('hans')) return 'hans';
  if (parts.contains('hant')) return 'hant';
  if (parts.any(const {'tw', 'hk', 'mo'}.contains)) return 'hant';
  if (parts.any(const {'cn', 'sg'}.contains)) return 'hans';
  return null; // An ambiguous native ID is not an advertised script capability.
}

bool _sameChineseScript(String requested, String candidate) {
  final requestedScript = _chineseScript(requested);
  return requestedScript != null &&
      requestedScript == _chineseScript(candidate);
}
