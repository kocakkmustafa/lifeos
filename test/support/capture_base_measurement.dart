// L2-058 — measures the rule path of the app on labelled sentences: what the
// quick entry of the home screen makes of a text, without AI and offline.
//
// A sentence becomes
// - a record: the card is ready to approve, nothing is marked or asked;
// - asked: the kind is known, a value or the day is open or marked for review;
// - nothing: not understood, or taken as a question.
import 'dart:convert';
import 'dart:io';

import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/domain/compute/quick_capture_parser.dart';
import 'package:lifeos/features/nehir/nehir_niyet.dart';
import 'package:lifeos/features/nehir/nehir_taslak.dart';
import 'package:lifeos/features/nehir/nehir_yazim.dart' show nehirGelecekKayit;

/// The clock of all examples: a Monday.
final baseNow = DateTime(2026, 12, 14, 12);

class BaseExample {
  BaseExample(Map<String, Object?> j)
    : text = j['text']! as String,
      lang = j['lang']! as String,
      part = j['part']! as String,
      records = j['want'] is List
          ? [
              for (final r in (j['want']! as List).cast<Map<String, Object?>>())
                describeRecord(
                  r['kind']! as String,
                  (r['amount'] as num?)?.toDouble(),
                  r['currency'] as String?,
                  r['date']! as String,
                ),
            ]
          : const [],
      want = j['want'] is List ? 'record' : j['want']! as String;

  final String text;
  final String lang;

  /// `first`: the 217 examples; `later`: added to them; `fresh`: written by
  /// someone who had not seen the rules.
  final String part;

  /// `record`, `ask` or `none`.
  final String want;
  final List<String> records;
}

List<BaseExample> loadBaseExamples(String path) => [
  for (final j in jsonDecode(File(path).readAsStringSync()) as List)
    BaseExample((j as Map).cast<String, Object?>()),
];

const _money = {'expense', 'income', 'bill', 'receipt', 'subscription'};

String describeRecord(
  String kind,
  double? amount,
  String? currency,
  String date,
) => [
  kind,
  // Appointments and warranties carry no amount.
  if (amount != null)
    amount.toStringAsFixed(2).replaceFirst(RegExp(r'\.?0+$'), ''),
  if (amount != null && _money.contains(kind)) currency,
  date,
].join(' ');

/// What the app makes of [text] on a phone set to [lang].
({List<String> records, List<String> asked}) readAsApp(
  String text,
  String lang,
) {
  final dayFirst = lang != 'en';
  // As Nehir does (L2-053): the router splits the message first; only its
  // record parts are parsed, each with the language that judged them.
  final ayrim = nehirAyir(
    text,
    baseNow,
    dil: lang,
    adayla: (metin, dil) => nehirGunleri(
      parseCaptureCandidates(
        metin,
        now: baseNow,
        dayFirst: dayFirst,
        languageCode: dil,
      ),
      seciliGun: baseNow,
      bugun: baseNow,
      languageCode: dil,
      dayOf: (raw, {sleep = false}) => captureDayOf(
        raw,
        now: baseNow,
        dayFirst: dayFirst,
        sleep: sleep,
        languageCode: dil,
      ),
    ),
  );
  final records = <String>[];
  final asked = <String>[];
  if (!ayrim.kayitVar) return (records: records, asked: asked);
  final candidates = ayrim.adaylar;
  final profile = lang == 'tr' ? 'TRY' : 'USD';
  for (final c in candidates) {
    if (c.kind == CandidateKind.unknown) continue;
    final draft = NehirTaslak(
      id: 0,
      metin: text,
      aday: c,
      varsayilanGun: DateTime(baseNow.year, baseNow.month, baseNow.day),
    );
    final day = draft.yazimGunu;
    if (day == null ||
        !draft.onaylanabilir ||
        nehirGelecekKayit(c.kind, day, baseNow)) {
      asked.add(c.kind.name);
      continue;
    }
    final currency = captureCandidateNeedsCurrencyContext(c)
        ? captureExplicitCurrencyCode(c.raw, profileCurrency: profile) ??
              'unknown'
        : profile;
    records.add(
      describeRecord(
        c.kind.name,
        c.amount,
        currency,
        '${day.year}-${'${day.month}'.padLeft(2, '0')}-'
        '${'${day.day}'.padLeft(2, '0')}',
      ),
    );
  }
  return (records: records, asked: asked);
}

/// Counts of one group. Precision: of the records made, the share that is
/// right. Unclear and missed: of the records said, the share the app asks
/// about or does not see.
class BaseTally {
  int made = 0;
  int right = 0;
  int said = 0;
  int unclear = 0;
  int missed = 0;

  double get precision => made == 0 ? 1 : right / made;
  double get unclearShare => said == 0 ? 0 : unclear / said;
  double get missedShare => said == 0 ? 0 : missed / said;

  @override
  String toString() {
    String pct(double v) => '${(v * 100).toStringAsFixed(1)} %';
    return 'said $said · made $made · right $right · '
        'precision ${pct(precision)} · unclear $unclear (${pct(unclearShare)})'
        ' · missed $missed (${pct(missedShare)})';
  }
}

class BaseReport {
  final total = BaseTally();
  final groups = <String, BaseTally>{};

  /// Sentences where the app does not do what the label says.
  final wrong = <String>[];
  final open = <String>[];

  /// Questions about sentences that hold nothing to log.
  int needless = 0;
}

BaseReport measureBase(Iterable<BaseExample> examples) {
  final report = BaseReport();
  for (final e in examples) {
    final got = readAsApp(e.text, e.lang);
    final left = [...e.records];
    final asked = [...got.asked];
    String kindOf(String record) => record.split(' ').first;
    void count(String kind, void Function(BaseTally t) add) {
      add(report.total);
      for (final g in ['lang ${e.lang}', 'kind $kind', 'part ${e.part}']) {
        add(report.groups.putIfAbsent(g, BaseTally.new));
      }
    }

    for (final r in e.records) {
      count(kindOf(r), (t) => t.said++);
    }
    final bad = <String>[];
    for (final r in got.records) {
      final ok = left.remove(r);
      count(kindOf(r), (t) {
        t.made++;
        if (ok) t.right++;
      });
      if (!ok) bad.add(r);
    }
    if (bad.isNotEmpty) {
      report.wrong.add(
        '[${e.lang}] ${e.text} → ${bad.join(', ')} '
        '(want ${e.records.isEmpty ? e.want : e.records.join(', ')})',
      );
    }
    // A record the app does not make is asked about or missed.
    for (final r in left) {
      if (bad.isNotEmpty) {
        // Said, but written down wrongly: counted once, as a wrong record.
        bad.removeLast();
        continue;
      }
      final isAsked = asked.remove(kindOf(r));
      final otherAsked = !isAsked && asked.isNotEmpty;
      if (otherAsked) asked.removeLast();
      final unclear = isAsked || otherAsked;
      count(kindOf(r), (t) => unclear ? t.unclear++ : t.missed++);
      report.open.add(
        '[${e.lang}] ${e.text} → ${unclear ? 'asked' : 'missed'} ($r)',
      );
    }
    if (e.want == 'none' && got.asked.isNotEmpty) report.needless++;
  }
  return report;
}
