/// L2-103 — the country where the phone is, for the help lines of the crisis
/// card.
///
/// Rules of this file:
/// * The country is where the phone IS, never the language or region the
///   person chose for the phone: an English (US) phone in Türkiye is in
///   Türkiye.
/// * Order: the country of the mobile network the phone is on (Android only;
///   needs no permission), then the time zone of the phone, mapped by
///   [kZoneCountry]. Nothing else, and no location permission.
/// * A time zone that is not clearly one country, an unknown zone, no answer,
///   a missing or failing channel: unknown, so no number.
/// * Read again each time the card opens; nothing is stored, logged or sent.
library;

import 'dart:async';

import 'package:flutter/services.dart';

/// Own small channel: method `where` answers `{network, zone}`; both may be
/// missing.
const MethodChannel kDeviceCountryChannel = MethodChannel(
  'lifeos.device.country',
);

/// The country where the phone is (ISO 3166 alpha-2, upper case), or null
/// when it is not known.
Future<String?> readDeviceCountry({
  MethodChannel channel = kDeviceCountryChannel,
  Duration timeout = const Duration(seconds: 1),
}) async {
  final Map<String, Object?>? answer;
  try {
    answer = await channel
        .invokeMapMethod<String, Object?>('where')
        .timeout(timeout);
  } on Object {
    return null;
  }
  if (answer == null) return null;
  return countryOfNetwork(answer['network']) ?? countryOfZone(answer['zone']);
}

/// L2-104 — the time zone id the phone is in now, read on this call, or null
/// when it does not say.
Future<String?> readDeviceZone({
  MethodChannel channel = kDeviceCountryChannel,
  Duration timeout = const Duration(seconds: 1),
}) async {
  try {
    final answer = await channel
        .invokeMapMethod<String, Object?>('where')
        .timeout(timeout);
    final zone = answer?['zone'];
    return zone is String && zone.trim().isNotEmpty ? zone.trim() : null;
  } on Object {
    return null;
  }
}

final RegExp _iso = RegExp(r'^[A-Za-z]{2}$');

/// The network's country as Android gives it (lower case), or null.
String? countryOfNetwork(Object? iso) {
  if (iso is! String) return null;
  final s = iso.trim();
  return _iso.hasMatch(s) ? s.toUpperCase() : null;
}

/// The country of an IANA time zone id, or null when the zone is unknown or
/// not clearly one country.
String? countryOfZone(Object? zone) {
  if (zone is! String) return null;
  return kZoneCountry[zone.trim()];
}

/// IANA time zones that belong to exactly one country, for the countries the
/// crisis card has something checked for (`crisis_lines.dart`). Each zone
/// stands with the country the IANA table `zone.tab` gives it; old link names
/// phones may still report stand with their target's country. A zone that
/// is shared by several countries, that lies in a disputed area or whose
/// phones may be on another country's network, or that names no country, is
/// left out on purpose: `Asia/Nicosia` and `Asia/Famagusta` (the island is
/// divided; Cyprus is known by its network on Android), `Europe/Busingen`
/// (a German town on the Swiss network), `Etc/UTC`, `GB-Eire`. Other
/// countries are left out because nothing is checked for them; their zones
/// answer unknown, which shows the same card as a country with no line.
const Map<String, String> kZoneCountry = {
  // Austria
  'Europe/Vienna': 'AT',
  // Belgium
  'Europe/Brussels': 'BE',
  // Bulgaria
  'Europe/Sofia': 'BG',
  // Brazil
  'America/Noronha': 'BR',
  'America/Belem': 'BR',
  'America/Fortaleza': 'BR',
  'America/Recife': 'BR',
  'America/Araguaina': 'BR',
  'America/Maceio': 'BR',
  'America/Bahia': 'BR',
  'America/Sao_Paulo': 'BR',
  'America/Campo_Grande': 'BR',
  'America/Cuiaba': 'BR',
  'America/Santarem': 'BR',
  'America/Porto_Velho': 'BR',
  'America/Boa_Vista': 'BR',
  'America/Manaus': 'BR',
  'America/Eirunepe': 'BR',
  'America/Rio_Branco': 'BR',
  'Brazil/East': 'BR',
  'Brazil/West': 'BR',
  'Brazil/Acre': 'BR',
  'Brazil/DeNoronha': 'BR',
  // Czechia
  'Europe/Prague': 'CZ',
  // Germany
  'Europe/Berlin': 'DE',
  // Denmark
  'Europe/Copenhagen': 'DK',
  // Estonia
  'Europe/Tallinn': 'EE',
  // Spain
  'Europe/Madrid': 'ES',
  'Africa/Ceuta': 'ES',
  'Atlantic/Canary': 'ES',
  // Finland
  'Europe/Helsinki': 'FI',
  // France
  'Europe/Paris': 'FR',
  // United Kingdom
  'Europe/London': 'GB',
  'Europe/Belfast': 'GB',
  'GB': 'GB',
  // Greece
  'Europe/Athens': 'GR',
  // Croatia
  'Europe/Zagreb': 'HR',
  // Hungary
  'Europe/Budapest': 'HU',
  // Ireland
  'Europe/Dublin': 'IE',
  'Eire': 'IE',
  // Italy
  'Europe/Rome': 'IT',
  // Japan
  'Asia/Tokyo': 'JP',
  'Japan': 'JP',
  // South Korea
  'Asia/Seoul': 'KR',
  'ROK': 'KR',
  // Lithuania
  'Europe/Vilnius': 'LT',
  // Luxembourg
  'Europe/Luxembourg': 'LU',
  // Latvia
  'Europe/Riga': 'LV',
  // Malta
  'Europe/Malta': 'MT',
  // Netherlands
  'Europe/Amsterdam': 'NL',
  // Poland
  'Europe/Warsaw': 'PL',
  'Poland': 'PL',
  // Portugal
  'Europe/Lisbon': 'PT',
  'Atlantic/Madeira': 'PT',
  'Atlantic/Azores': 'PT',
  'Portugal': 'PT',
  // Romania
  'Europe/Bucharest': 'RO',
  // Sweden
  'Europe/Stockholm': 'SE',
  // Slovenia
  'Europe/Ljubljana': 'SI',
  // Slovakia
  'Europe/Bratislava': 'SK',
  // Türkiye
  'Europe/Istanbul': 'TR',
  'Asia/Istanbul': 'TR',
  'Turkey': 'TR',
  // United States
  'America/New_York': 'US',
  'America/Detroit': 'US',
  'America/Kentucky/Louisville': 'US',
  'America/Kentucky/Monticello': 'US',
  'America/Louisville': 'US',
  'America/Indiana/Indianapolis': 'US',
  'America/Indianapolis': 'US',
  'America/Indiana/Vincennes': 'US',
  'America/Indiana/Winamac': 'US',
  'America/Indiana/Marengo': 'US',
  'America/Indiana/Petersburg': 'US',
  'America/Indiana/Vevay': 'US',
  'America/Indiana/Tell_City': 'US',
  'America/Indiana/Knox': 'US',
  'America/Chicago': 'US',
  'America/Menominee': 'US',
  'America/North_Dakota/Center': 'US',
  'America/North_Dakota/New_Salem': 'US',
  'America/North_Dakota/Beulah': 'US',
  'America/Denver': 'US',
  'America/Boise': 'US',
  'America/Phoenix': 'US',
  'America/Los_Angeles': 'US',
  'America/Anchorage': 'US',
  'America/Juneau': 'US',
  'America/Sitka': 'US',
  'America/Metlakatla': 'US',
  'America/Yakutat': 'US',
  'America/Nome': 'US',
  'America/Adak': 'US',
  'Pacific/Honolulu': 'US',
  'US/Eastern': 'US',
  'US/Central': 'US',
  'US/Mountain': 'US',
  'US/Pacific': 'US',
  'US/Alaska': 'US',
  'US/Hawaii': 'US',
  'US/Arizona': 'US',
  'US/Michigan': 'US',
  'US/East-Indiana': 'US',
  'US/Aleutian': 'US',
};
