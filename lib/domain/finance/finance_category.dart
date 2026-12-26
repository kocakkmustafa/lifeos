/// The words the app itself stored for a money record whose category nobody
/// named, over its versions. Stored rows keep them; screens show them as
/// "Other" in the app's language.
library;

const Set<String> kUntoldFinanceCategories = {
  'general',
  'other',
  'diğer',
  'diger',
};

/// Whether [stored] is the app's own word, not one the person gave.
bool isUntoldFinanceCategory(String stored) =>
    kUntoldFinanceCategories.contains(stored.trim().toLowerCase());

/// What a stored category is compared by: the app's own words are one, so a
/// budget counts what the screens show under its name. Nothing is rewritten.
String financeCategoryKey(String stored) =>
    isUntoldFinanceCategory(stored) ? 'other' : stored;

/// Sums by stored category with the app's own words as one: they read the
/// same, so they are one line and one amount.
Map<String, double> foldUntoldCategories(Map<String, double> byCategory) {
  final out = <String, double>{};
  byCategory.forEach((stored, sum) {
    final key = financeCategoryKey(stored);
    out[key] = (out[key] ?? 0) + sum;
  });
  return out;
}
