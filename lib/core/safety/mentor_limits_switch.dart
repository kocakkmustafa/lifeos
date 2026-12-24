import 'dart:ui' show PlatformDispatcher;

import 'package:flutter_riverpod/flutter_riverpod.dart';

/// L2-103 — the crisis card with the help lines of the person's country
/// (each read from its official page, see `crisis_lines.dart`) and the
/// health sums of the record search (arithmetic over the person's own
/// records only, proved by `proveAnswer`). While false the crisis card is
/// the earlier one and the search sums money only. Listed in
/// tool/policy/build_settings.json.
const bool kMentorLimits = false;

/// What the screens read; a test turns it on here, never the constant.
final mentorLimitsOnProvider = Provider<bool>((ref) => kMentorLimits);

/// The country of the device (ISO 3166 alpha-2, upper case), or null when the
/// device does not say. Never guessed from the language.
final crisisCountryProvider = Provider<String?>(
  (ref) => PlatformDispatcher.instance.locale.countryCode?.toUpperCase(),
);
