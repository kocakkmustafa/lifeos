// LIFE-019b-1 — Gün Nehri metinleri ARB'de: 17 dosyada dolu, 14 ürün dilinde
// (EN hariç) İngilizceye düşen metin yok, tür adı sırası CandidateKind ile
// eşleşir, ekran TR ve DE'de İngilizce sabit göstermez.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:lifeos/domain/capture/capture_candidate.dart';
import 'package:lifeos/domain/capture/capture_candidate_parser.dart';
import 'package:lifeos/features/nehir/nehir_b_strings.dart';
import 'package:lifeos/features/nehir/nehir_niyet.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/features/nehir/nehir_strings.dart';
import 'package:lifeos/features/nehir/nehir_c_strings.dart';
import 'package:lifeos/features/nehir/nehir_zaman.dart';
import 'package:lifeos/l10n/app_localizations_ar.dart';
import 'package:lifeos/l10n/app_localizations_de.dart';
import 'package:lifeos/l10n/app_localizations_pl.dart';
import 'package:lifeos/l10n/app_localizations_tr.dart';

import '../features/nehir/nehir_test_harness.dart';

/// 17 ARB dosyası (14 ürün dili + es/pt/zh türetilmiş takma adlar).
const _allTags = [
  'en', 'tr', 'es', 'es_419', 'pt', 'pt_BR', 'zh', 'zh_Hans', //
  'de', 'fr', 'ja', 'ar', 'it', 'ko', 'id', 'pl', 'hi',
];

/// 14 ürün dili, EN hariç 13 + tr dahil: EN ile aynı metin olmamalı.
const _productNonEn = [
  'tr', 'es_419', 'pt_BR', 'zh_Hans', 'de', 'fr', 'ja', 'ar', //
  'it', 'ko', 'id', 'pl', 'hi',
];

/// Bu dilimin (LIFE-019b-1) anahtarları. Önceki dilimlerin (nehirAxis*,
/// nehirSummary* vb.) EN yedekleri bu testin kapsamı dışındadır.
const _sliceKeys = [
  'nehirTabToday',
  'nehirTabDiscover',
  'nehirTabInsights',
  'nehirTabMe',
  'nehirZoomLabel',
  'nehirZoomDay',
  'nehirZoomWeek',
  'nehirZoomMonth',
  'nehirTodayButton',
  'nehirGoToDate',
  'nehirPastInfo',
  'nehirFutureInfo',
  'nehirStatusPlanned',
  'nehirStatusDetected',
  'nehirStatusConfirmed',
  'nehirStatusDone',
  'nehirStatusDevice',
  'nehirStatusSkipped',
  'nehirStatusPrefix',
  'nehirComplete',
  'nehirSkip',
  'nehirGroupUntimed',
  'nehirEmptyDay',
  'nehirEmptyDayHint',
  'nehirEmptyWeek',
  'nehirLoadError',
  'nehirCellRecords',
  'nehirSourceManual',
  'nehirSourceImport',
  'nehirSourceHealth',
  'nehirSourceCalendar',
  'nehirSourcePhoto',
  'nehirSourceAi',
  'nehirSourcePrefix',
  'nehirRoutineSource',
  'nehirAreasTitle',
  'nehirAreaFinance',
  'nehirAreaHealth',
  'nehirAreaEducation',
  'nehirAreaLife',
  'nehirAreaAssets',
  ..._kindKeys,
  'nehirInputHint',
  'nehirSend',
  'nehirNotUnderstood',
  'nehirOutOfScope',
  'nehirClose',
  'nehirAnswerSources',
  'nehirAskedLabel',
  'nehirNoWriteNote',
  'nehirPendingTitle',
  'nehirPendingNote',
  'nehirUnderstood',
  'nehirFieldKind',
  'nehirFieldAmount',
  'nehirFieldDate',
  'nehirDateMissing',
  'nehirDateAskHint',
  'nehirDateIsSelectedDay',
  'nehirTimeNote',
  'nehirConfirm',
  'nehirFix',
  'nehirDiscard',
  'nehirCheckedLabel',
  'nehirLowConfidence',
  'nehirDetectedNotDone',
  'nehirTwinTitle',
  'nehirTwinAdd',
  'nehirSavedDuplicate',
  'nehirRejectedWrite',
  'nehirCurrencyMismatch',
  'nehirCurrencyUnclear',
  'nehirCurrencyMismatchDetail',
  'nehirWriteError',
  'nehirSavedOk',
  'nehirFutureMeasureNote',
  'nehirWillBeSavedOn',
  'nehirFixTitle',
  'nehirAmountField',
  'nehirPickDate',
  'nehirSave',
  'nehirInvalidAmount',
  'nehirDetailTitle',
  'nehirDetailRaw',
  'nehirDetailConfirmedAt',
  'nehirDetailConfidence',
  'nehirDetailEdits',
  'nehirDetailNoEdits',
];

/// CandidateKind.index sırasıyla tür anahtarları.
const _kindKeys = [
  'nehirKindExpense',
  'nehirKindIncome',
  'nehirKindWater',
  'nehirKindSleep',
  'nehirKindCaffeine',
  'nehirKindWorkout',
  'nehirKindSteps',
  'nehirKindMood',
  'nehirKindBill',
  'nehirKindAppointment',
  'nehirKindWarranty',
  'nehirKindReceipt',
  'nehirKindUnknown',
];

/// Doğal dilde İngilizceyle aynı yazılan zorunlu istisnalar: dil -> anahtarlar.
/// (Çeviri eksikliği değil; sözcük iki dilde de aynı.)
const _allowedSameAsEnglish = <String, Set<String>>{
  'fr': {
    'nehirFieldKind', // "Type"
    'nehirFieldDate', // "Date"
    'nehirSourcePrefix', // "Source"
    'nehirSourcePhoto', // "Photo"
    'nehirRoutineSource', // "Routine"
  },
  'de': {
    'nehirStatusPrefix', // "Status"
  },
  'id': {
    'nehirStatusPrefix', // "Status"
  },
};

Map<String, dynamic> _arb(String tag) =>
    jsonDecode(File('lib/l10n/app_$tag.arb').readAsStringSync())
        as Map<String, dynamic>;

void main() {
  setUpAll(() => initializeDateFormatting());

  final arbs = {for (final t in _allTags) t: _arb(t)};

  test('slice keys exist in the template with a description', () {
    final en = arbs['en']!;
    for (final k in _sliceKeys) {
      expect(en[k], isA<String>(), reason: k);
      expect((en['@$k'] as Map?)?['description'], isNotNull, reason: k);
    }
  });

  test('every nehir* key is non-empty in all 17 ARB files', () {
    final enKeys = arbs['en']!.keys
        .where((k) => k.startsWith('nehir'))
        .toList();
    expect(enKeys.length, greaterThanOrEqualTo(_sliceKeys.length));
    for (final tag in _allTags) {
      for (final k in enKeys) {
        final v = arbs[tag]![k];
        expect(v, isA<String>(), reason: '$tag/$k missing');
        expect((v as String).trim(), isNotEmpty, reason: '$tag/$k empty');
      }
    }
  });

  test('placeholders survive translation in all 17 ARB files', () {
    final en = arbs['en']!;
    final holders = RegExp(r'\{(\w+)\}');
    for (final k in _sliceKeys) {
      final want = holders
          .allMatches(en[k] as String)
          .map((m) => m.group(1))
          .toSet();
      for (final tag in _allTags) {
        final got = holders
            .allMatches(arbs[tag]![k] as String)
            .map((m) => m.group(1))
            .toSet();
        expect(got, want, reason: '$tag/$k');
      }
    }
  });

  test('no slice text falls back to English in the 13 non-EN product '
      'languages (exceptions are explicit)', () {
    final en = arbs['en']!;
    final fallbacks = <String>[];
    for (final tag in _productNonEn) {
      final allowed = _allowedSameAsEnglish[tag] ?? const <String>{};
      for (final k in _sliceKeys) {
        if (arbs[tag]![k] == en[k] && !allowed.contains(k)) {
          fallbacks.add('$tag/$k');
        }
      }
    }
    expect(fallbacks, isEmpty);
    // İstisnalar gerçekten EN ile aynı olmalı (eskimiş istisna kalmasın).
    _allowedSameAsEnglish.forEach((tag, keys) {
      for (final k in keys) {
        expect(arbs[tag]![k], en[k], reason: 'stale exception $tag/$k');
      }
    });
  });

  test('derived alias ARBs match their product variant text', () {
    for (final (alias, product) in [
      ('es', 'es_419'),
      ('pt', 'pt_BR'),
      ('zh', 'zh_Hans'),
    ]) {
      for (final k in _sliceKeys) {
        expect(arbs[alias]![k], arbs[product]![k], reason: '$alias/$k');
      }
    }
  });

  test('nehirNotUnderstood examples are parser-supported in every locale', () {
    final now = DateTime(2026, 12, 15, 10);
    for (final locale in AppLocalizations.supportedLocales) {
      final dil = locale.languageCode;
      final text = lookupAppLocalizations(locale).nehirNotUnderstood;
      final ornekler = RegExp(r'"([^"]+)"').allMatches(text).map((m) => m[1]!);
      expect(ornekler.length, 2, reason: '$locale: $text');
      final kayit = ornekler.first;
      final soru = ornekler.last;
      expect(
        nehirNiyet(
          soru,
          now,
          parseCaptureCandidates(soru, now: now, dayFirst: dil != 'en'),
        ),
        NehirNiyet.hafizaSorusu,
        reason: '$locale question: $soru',
      );
      expect(
        nehirNiyet(
          kayit,
          now,
          parseCaptureCandidates(kayit, now: now, dayFirst: dil != 'en'),
        ),
        NehirNiyet.kayit,
        reason: '$locale entry: $kayit',
      );
    }
  });

  test('kind names follow CandidateKind order', () {
    expect(CandidateKind.values.map((k) => k.name).toList(), [
      'expense',
      'income',
      'water',
      'sleep',
      'caffeine',
      'workout',
      'steps',
      'mood',
      'bill',
      'appointment',
      'warranty',
      'receipt',
      'unknown',
    ]);
    final en = arbs['en']!;
    final s = nehirEn;
    expect(s.kindNames, [for (final k in _kindKeys) en[k]]);
    final tr = arbs['tr']!;
    for (final k in CandidateKind.values) {
      expect(NehirB(AppLocalizationsTr()).kindLabel(k), tr[_kindKeys[k.index]]);
    }
  });

  test('calendar cell label uses ICU plural, not number + unit word', () {
    String cell(NehirStrings s, int n) =>
        nehirHucreAnlami(s, NehirZ(s.l), DateTime(2026, 12, 15), n);
    String tail(NehirStrings s, int n) => cell(s, n).split(', ').last;
    expect(tail(nehirEn, 0), 'no records');
    expect(tail(nehirEn, 1), '1 record');
    expect(tail(nehirEn, 2), '2 records');
    final pl = NehirStrings(AppLocalizationsPl(), const Locale('pl'));
    expect(tail(pl, 1), '1 wpis');
    expect(tail(pl, 2), '2 wpisy');
    expect(tail(pl, 5), '5 wpisów');
    final ar = NehirStrings(AppLocalizationsAr(), const Locale('ar'));
    expect(tail(ar, 2), 'سجلان');
    expect(tail(ar, 0), 'لا سجلات');
    expect(tail(nehirTr, 0), 'kayıt yok');
    expect(tail(nehirTr, 3), '3 kayıt');
  });

  test('weekday and month names come from intl for the locale', () {
    expect(nehirTr.weekdaysShort, [
      'Pzt',
      'Sal',
      'Çar',
      'Per',
      'Cum',
      'Cmt',
      'Paz',
    ]);
    expect(nehirEn.weekdaysShort.first, 'Mon');
    final de = NehirStrings(AppLocalizationsDe(), const Locale('de'));
    expect(de.weekdaysShort.first, 'Mo');
    expect(de.monthTitle(DateTime(2026, 11, 9)), 'November 2026');
    expect(nehirTr.monthTitle(DateTime(2026, 11, 9)), 'Kasım 2026');
  });

  for (final loc in const ['tr', 'de']) {
    testWidgets('Nehir screen shows no English slice text in $loc', (t) async {
      final o = bellekOrtami();
      await pumpNehir(t, o, locale: Locale(loc));
      final en = arbs['en']!;
      final localized = arbs[loc]!;
      // Önceki dilimlerin (kapsam dışı) hâlâ EN olan metinleri ekranda aynı
      // sözcükle görünebilir (ör. "Mood", "Save"); onlar bu kontrolden muaf.
      final legacyEnglish = {
        for (final k in en.keys)
          if (k.startsWith('nehir') &&
              !_sliceKeys.contains(k) &&
              localized[k] == en[k])
            en[k],
      };
      final shown = <String>[];
      for (final k in _sliceKeys) {
        final text = en[k] as String;
        if (text.contains('{')) continue;
        if (localized[k] == text) continue; // zorunlu aynı yazım
        if (legacyEnglish.contains(text)) continue;
        if (find.text(text).evaluate().isNotEmpty) shown.add('$k="$text"');
      }
      expect(shown, isEmpty);
      // Olumlu kontrol: yerel metin gerçekten görünüyor.
      expect(find.text(localized['nehirTabToday'] as String), findsWidgets);
    });
  }
}
