// L2-224 — the decision screens. While false the screens are exactly what
// they were before. Listed in tool/policy/build_settings.json.

/// L2-224b: "can I afford this?" on the freedom screen (the person's own
/// money records of the last full months beside a price they type).
const bool kAffordCheck = false;

/// L2-224d: weekly support for the goals the person chose on the weekly
/// screen (the last two full weeks side by side, from their own records).
const bool kWeeklySupport = false;

/// L2-224a: a personal experiment, with consent, on the insights screen (the
/// outcome of the days with a recorded thing beside the days without, from
/// the person's own records; no cause is claimed).
const bool kExperiment = false;
