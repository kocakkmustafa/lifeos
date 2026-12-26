/// L2-065 — reading the text of a picked photo is OFF. While false the
/// journal entry screen shows no entry for it and the binding gives the
/// reader that reads nothing. Turned on by the release step
/// (`tool/policy/build_settings.json`, constants).
library;

const bool kImageTextReading = false;

/// Reading on Android, on top of [kImageTextReading]: the two phones are
/// turned on one by one. While false an Android phone answers "not
/// available" before a photo is asked for.
const bool kImageTextReadingAndroid = false;
