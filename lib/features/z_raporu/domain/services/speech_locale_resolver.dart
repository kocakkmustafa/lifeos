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
    if (candidate != null && candidate.split('-').first == language) return id;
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
