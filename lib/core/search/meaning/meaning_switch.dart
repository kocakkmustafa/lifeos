/// L2-149 — records close in meaning are mixed into the record search, with
/// vectors made on the phone (no model file, nothing sent). While false the
/// search index has no meaning part and the record search finds the words
/// only. Listed in tool/policy/build_settings.json.
const bool kMeaningSearch = false;

/// L2-190 — the meaning vectors come from an outside service, only for an
/// account that gave its own separate consent, which can be withdrawn at any
/// time. While false nothing is sent anywhere, no provider is bound and the
/// consent section is not shown. Without [kMeaningSearch] it does nothing.
/// Listed in tool/policy/build_settings.json.
const bool kMeaningRemote = false;
