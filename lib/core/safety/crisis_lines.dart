/// L2-103 — help lines for the crisis card, per country.
///
/// Rules of this file:
/// * Only a number that an official page itself shows: a ministry or
///   national health service page, or the own site of a line that the
///   country designated nationally. Name and number are written as the page
///   writes them; [CrisisLine.sourceUrl] is the page that was read and
///   [CrisisLine.readOn] the day it was read.
/// * A country whose page could not be read, or did not show a line, has no
///   line here. A number is never taken from memory, a directory or another
///   country.
/// * An emergency number stands only where an official page shows it for
///   that country.
/// * A country that is not here, or an unknown country, gets no number.
library;

class CrisisLine {
  const CrisisLine({
    required this.name,
    required this.number,
    required this.dial,
    required this.sourceUrl,
    required this.readOn,
  });

  /// As the page writes it.
  final String name;

  /// As the page writes it.
  final String number;

  /// Digits for the phone app.
  final String dial;
  final String sourceUrl;
  final DateTime readOn;
}

class CountryHelp {
  const CountryHelp({this.lines = const [], this.emergency});

  /// Help lines, first the one the page names first.
  final List<CrisisLine> lines;

  /// The general emergency number, when an official page shows it.
  final CrisisLine? emergency;
}

final DateTime _read = DateTime(2026, 12, 25);

const String _euPage = 'https://digital-strategy.ec.europa.eu/en/policies/112';

/// "112 is the European emergency phone number, available everywhere in the
/// EU, free of charge."
final CrisisLine _eu112 = CrisisLine(
  name: '112',
  number: '112',
  dial: '112',
  sourceUrl: _euPage,
  readOn: _read,
);

/// Member states of the EU, for the page above.
const List<String> _euStates = [
  'AT', 'BE', 'BG', 'HR', 'CY', 'CZ', 'DK', 'EE', 'FI', 'FR', 'DE', 'GR', //
  'HU', 'IE', 'IT', 'LV', 'LT', 'LU', 'MT', 'NL', 'PL', 'PT', 'RO', 'SK', //
  'SI', 'ES', 'SE',
];

final Map<String, CountryHelp> _lines = {
  'US': CountryHelp(
    lines: [
      CrisisLine(
        name: '988 Suicide & Crisis Lifeline',
        number: '988',
        dial: '988',
        sourceUrl: 'https://988lifeline.org/',
        readOn: _read,
      ),
    ],
  ),
  'GB': CountryHelp(
    lines: [
      CrisisLine(
        name: 'Samaritans',
        number: '116 123',
        dial: '116123',
        sourceUrl: _nhsPage,
        readOn: _read,
      ),
    ],
    emergency: CrisisLine(
      name: '999',
      number: '999',
      dial: '999',
      sourceUrl: _nhsPage,
      readOn: _read,
    ),
  ),
  'DE': CountryHelp(
    lines: [
      for (final n in const ['0800 1110111', '0800 1110222', '116 123'])
        CrisisLine(
          name: 'TelefonSeelsorge',
          number: n,
          dial: n.replaceAll(' ', ''),
          sourceUrl: 'https://www.telefonseelsorge.de/',
          readOn: _read,
        ),
    ],
    emergency: _eu112,
  ),
  'FR': CountryHelp(
    lines: [
      CrisisLine(
        name: 'Numéro national de prévention du suicide',
        number: '3114',
        dial: '3114',
        sourceUrl: 'https://3114.fr/',
        readOn: _read,
      ),
    ],
    emergency: _eu112,
  ),
  'ES': CountryHelp(
    lines: [
      CrisisLine(
        name: 'Línea 024 de atención a la conducta suicida',
        number: '024',
        dial: '024',
        sourceUrl: _es024,
        readOn: _read,
      ),
    ],
    emergency: CrisisLine(
      name: '112',
      number: '112',
      dial: '112',
      sourceUrl: _es024,
      readOn: _read,
    ),
  ),
  'BR': CountryHelp(
    lines: [
      CrisisLine(
        name: 'Centro de Valorização da Vida – CVV',
        number: '188',
        dial: '188',
        sourceUrl: _brPage,
        readOn: _read,
      ),
    ],
    emergency: CrisisLine(
      name: 'SAMU 192',
      number: '192',
      dial: '192',
      sourceUrl: _brPage,
      readOn: _read,
    ),
  ),
  'JP': CountryHelp(
    lines: [
      CrisisLine(
        name: '#いのちSOS',
        number: '0120-061-338',
        dial: '0120061338',
        sourceUrl: _jpPage,
        readOn: _read,
      ),
      CrisisLine(
        name: 'よりそいホットライン',
        number: '0120-279-338',
        dial: '0120279338',
        sourceUrl: _jpPage,
        readOn: _read,
      ),
    ],
  ),
  'KR': CountryHelp(
    lines: [
      CrisisLine(
        name: '자살예방상담전화',
        number: '109',
        dial: '109',
        sourceUrl: 'http://www.129.go.kr/109',
        readOn: _read,
      ),
    ],
  ),
  'TR': CountryHelp(
    emergency: CrisisLine(
      name: 'Alo 112 Acil Çağrı',
      number: '112',
      dial: '112',
      sourceUrl: 'https://www.saglik.gov.tr/',
      readOn: _read,
    ),
  ),
};

const String _nhsPage =
    'https://www.nhs.uk/mental-health/feelings-symptoms-behaviours/'
    'behaviours/help-for-suicidal-thoughts/';
const String _es024 = 'https://www.sanidad.gob.es/linea024/home.htm';
const String _brPage =
    'https://www.gov.br/saude/pt-br/assuntos/saude-de-a-a-z/s/'
    'suicidio-prevencao';
const String _jpPage = 'https://www.mhlw.go.jp/mamorouyokokoro/soudan/tel/';

/// Every country with something checked: its lines, and for a member state
/// of the EU without its own emergency entry the EU page's 112.
final Map<String, CountryHelp> kCountryHelp = {
  for (final c in _euStates) c: CountryHelp(emergency: _eu112),
  ..._lines,
};

/// The help of [country] (ISO 3166 alpha-2), or null when nothing for it
/// was checked or the country is unknown.
CountryHelp? helpFor(String? country) {
  final c = country?.trim().toUpperCase();
  if (c == null || c.isEmpty) return null;
  return kCountryHelp[c];
}
