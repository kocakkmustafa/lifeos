/// L2-093 — where a found record stands in the app: the screen that lists
/// exactly this record, whatever its day, and lets the person correct or
/// delete it there. A hit opens the record first (`RecordSearchView`, with
/// its delete); from there this place is one tap away.
///
/// Null for every other kind: the app's screens show such a record for one
/// day only, among sums, or without a way to change it, and "open where it
/// is saved" would lead to an empty form or to somebody else's day. The
/// opened record is then the place it is shown and deleted.
library;

/// The route of the screen that lists the record of [ref] and lets it be
/// changed, or null.
String? searchHitPlace(String ref) {
  final colon = ref.indexOf(':');
  if (colon <= 0 || colon == ref.length - 1) return null;
  return switch (ref.substring(0, colon)) {
    'memory' => '/settings/ai-memory',
    'people' => '/settings/people',
    _ => null,
  };
}
