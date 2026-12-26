import 'package:flutter/widgets.dart';
import 'package:intl/intl.dart';

import 'package:lifeos/core/search/search_document.dart';
import 'package:lifeos/core/search/search_index.dart' show SearchHit;
import 'package:lifeos/l10n/app_localizations.dart';

/// L2-103 — what a found record says on a screen, in the person's language.
///
/// A search document's text holds the stored values of a record, and the
/// values of closed sets there are ids ('sleep_hours', 'expense', 'ev'). A
/// screen never shows that text: it shows the record's [SearchPart]s, each
/// in its own way:
/// * names and notes the person wrote: as written;
/// * a value of a closed set: the app's word for it, or [searchWordOther]
///   for an id the app does not know (never the id);
/// * a number: in the language's form, with its unit when it has one;
/// * the currency code and the asset class: not shown (the amount of money
///   is shown with its currency where it is computed).
///
/// [searchWordOther]: AppLocalizations.searchWordOther
String searchPartsText(
  AppLocalizations l,
  String locale,
  List<SearchPart> parts,
) {
  String? unit;
  for (final p in parts) {
    if (p.field == 'unit') unit = p.value;
  }
  final format = NumberFormat.decimalPattern(locale)..maximumFractionDigits = 2;
  final out = <String>[];
  for (final p in parts) {
    final text = switch (p.field) {
      // The app's own word for "no category", written when the person gave
      // none; any other category is the person's.
      'category'
          when kSearchDefaultCategories.contains(p.value.toLowerCase()) =>
        l.searchWordOther,
      _ when kSearchFreeLabelFields.contains(p.field) => p.value,
      _ when kSearchProseFields.contains(p.field) => p.value,
      _ when kSearchNumberFields.contains(p.field) => _number(
        l,
        format,
        p.value,
        p.field == 'value' ? unit : kSearchFieldUnits[p.field],
      ),
      _ => searchLabelWord(l, p.field, p.value),
    };
    if (text != null && text.trim().isNotEmpty) out.add(text);
  }
  // A record with nothing to show in words (a portfolio snapshot holds only
  // its class) still says something plain.
  return out.isEmpty && parts.isNotEmpty ? l.searchWordOther : out.join(' · ');
}

/// Categories the app writes itself when the person gave none.
const Set<String> kSearchDefaultCategories = {
  'general',
  'other',
  'diğer',
  'diger',
};

/// What a found record says, in the person's language; never the stored
/// text of the search document.
String hitText(BuildContext context, SearchHit hit) => searchPartsText(
  AppLocalizations.of(context)!,
  Localizations.localeOf(context).toString(),
  hit.parts,
);

/// Units that number fields carry in their name.
const Map<String, String> kSearchFieldUnits = {
  'sleepHours': 'h',
  'waterMl': 'ml',
  'caloriesConsumed': 'kcal',
  'durationMinutes': 'min',
  'odometerKm': 'km',
  'mileageKm': 'km',
  'progressPercent': '%',
};

/// Units written the same in every language of the app.
const Set<String> kSearchSymbolUnits = {
  'kg',
  'cm',
  'km',
  'ml',
  'kcal',
  '%',
  'mmHg',
  'bpm',
};

String _number(
  AppLocalizations l,
  NumberFormat format,
  String stored,
  String? unit,
) {
  final n = num.tryParse(stored);
  if (n == null) return l.searchWordOther;
  return searchNumberWithUnit(l, format.format(n), unit);
}

/// [v], a number already in the language's form, with [unit] in the app's
/// words; a unit the app has no word for is left out.
String searchNumberWithUnit(AppLocalizations l, String v, String? unit) {
  return switch (unit) {
    'h' => '$v ${l.unitHourShort}',
    'min' => l.unitMinutesShort(v),
    final u? when kSearchSymbolUnits.contains(u) => '$v $u',
    // A unit the app has no word for ('count', 'score5', a typed one) is
    // left out, never shown as stored.
    _ => v,
  };
}

/// Fields of a closed set that are never shown on their own.
const Set<String> kSearchHiddenLabelFields = {'unit', 'currency', 'assetClass'};

/// The app's word for [value] of the closed-set [field], [searchWordOther]
/// for a value the app does not know, or null for a field that is not shown
/// on its own ([kSearchHiddenLabelFields]).
///
/// [searchWordOther]: AppLocalizations.searchWordOther
String? searchLabelWord(AppLocalizations l, String field, String value) {
  if (kSearchHiddenLabelFields.contains(field)) return null;
  final v = value.trim();
  final word = switch (field) {
    'metric' => _metric(l, v),
    'direction' => switch (v) {
      'in' => l.financeEntryNounIncome,
      'out' => l.financeEntryNounExpense,
      _ => null,
    },
    'txType' => switch (v) {
      'income' => l.captureTypeIncome,
      'expense' => l.captureTypeExpense,
      'saving' || 'savings' => l.financeEntryNounSavings,
      'invest' ||
      'investment' ||
      'investment_allocation' => l.aiSummaryTxInvest,
      'withdraw' => l.aiSummaryTxWithdraw,
      _ => null,
    },
    'assetType' => switch (v) {
      'stock' => l.searchWordAssetStock,
      'crypto' => l.searchWordAssetCrypto,
      'gold' => l.searchWordAssetGold,
      'cash' => l.searchWordAssetCash,
      _ => null,
    },
    'physicalKind' => switch (v) {
      'vehicle' => l.assetsKindVehicle,
      'appliance' => l.assetsKindAppliance,
      'electronics' => l.assetsKindElectronics,
      _ => null,
    },
    'fuelType' => switch (v) {
      'gasoline' => l.assetsFuelGasoline,
      'diesel' => l.assetsFuelDiesel,
      'lpg' => l.assetsFuelLpg,
      'hybrid' => l.assetsFuelHybrid,
      'ev' => l.assetsFuelEv,
      _ => null,
    },
    'maintenanceType' => switch (v) {
      'service' => l.assetsRecordTypeService,
      'fuel' => l.assetsRecordTypeFuel,
      'charge' => l.assetsRecordTypeCharge,
      'insurance' => l.assetsRecordTypeInsurance,
      'tax' => l.assetsRecordTypeTax,
      'repair' => l.assetsRecordTypeRepair,
      'inspection' => l.assetsRecordTypeInspection,
      _ => null,
    },
    'reminderKind' => switch (v) {
      'warranty' => l.assetsReminderWarranty,
      'insurance' => l.assetsReminderInsurance,
      'oil_change' => l.assetsReminderKindOilChange,
      'inspection' => l.assetsReminderKindInspection,
      'tire_seasonal' => l.assetsReminderKindTireSeasonal,
      'battery_12v' => l.assetsReminderKindBattery12v,
      'brake_fluid' => l.assetsReminderKindBrakeFluid,
      'service' => l.assetsReminderKindService,
      'custom' => l.assetsReminderKindCustom,
      _ => null,
    },
    'subscriptionKind' => switch (v) {
      'subscription' => l.financeSubKindSubscription,
      'bill' => l.financeSubKindBill,
      'rent' => l.financeSubKindRent,
      'salary' => l.financeSubKindSalary,
      _ => null,
    },
    'period' => switch (v) {
      'daily' => l.categoriesCadenceDaily,
      'weekly' => l.categoriesCadenceWeekly,
      'biweekly' => l.searchWordBiweekly,
      'monthly' => l.categoriesCadenceMonthly,
      'quarterly' => l.searchWordQuarterly,
      'yearly' => l.categoriesCadenceYearly,
      _ => null,
    },
    'horizon' => switch (RegExp(r'^(\d{1,2})Y$').firstMatch(v)) {
      final m? => l.searchWordYears(int.parse(m[1]!)),
      null => null,
    },
    'frequency' => _frequency(l, v),
    'frequencyType' => switch (v) {
      'daily' => l.routinesFreqDailySegment,
      'weekly_specific_days' ||
      'specific_days' => l.routinesFreqSpecificDaysSegment,
      _ => null,
    },
    'streakType' => switch (v) {
      'strict' => l.routinesPillStrictStreak,
      'flexible' => l.routinesPillGentleStreak,
      _ => null,
    },
    'status' => switch (v) {
      'active' => l.searchCategoryActive,
      'paused' => l.searchWordPaused,
      'abandoned' => l.searchWordStopped,
      'completed' => l.searchWordCompleted,
      _ => null,
    },
    _ => null,
  };
  return word ?? l.searchWordOther;
}

final RegExp _storedId = RegExp(r'^[a-z0-9_]+$');

/// The stored forms of a routine's frequency, new and old, as the routines
/// read them (`routine_frequency_label.dart`); kept here so that the search
/// does not depend on the routines feature.
const Set<String> _daily = {
  'daily',
  'her gün',
  'her gun',
  'every day',
  'everyday',
};
const Set<String> _specificDays = {
  'specific_days',
  'specific days',
  'haftada belirli günler',
  'haftada belirli gunler',
  'belirli günler',
};

String? _frequency(AppLocalizations l, String v) {
  final key = v.toLowerCase();
  if (_daily.contains(key)) return l.routinesFreqDailySegment;
  if (_specificDays.contains(key)) return l.routinesFreqSpecificDaysSegment;
  // Old routines kept what the person typed here ("ayda bir cumartesi"):
  // shown as written. A stored id (lower case, no space) is not.
  return _storedId.hasMatch(v) ? null : v;
}

String? _metric(AppLocalizations l, String v) {
  final base = v.endsWith('_note') ? v.substring(0, v.length - 5) : v;
  return switch (base) {
    'water' || 'water_ml' => l.brainMetricWater,
    'sleep' || 'sleep_hours' => l.brainMetricSleep,
    'steps' => l.brainMetricSteps,
    'mood' || 'mood_score' => l.brainMetricMood,
    'workout' || 'workout_minutes' => l.brainMetricWorkout,
    'caffeine' || 'caffeine_count' => l.brainMetricCaffeine,
    'screen_time' => l.brainMetricScreenTime,
    'meditation' => l.brainMetricMeditation,
    'reading' => l.brainMetricReading,
    'gratitude' => l.brainMetricGratitude,
    'energy' || 'energy_score' => l.brainMetricEnergy,
    'cycle_phase' => l.brainMetricCyclePhase,
    'calories' => l.healthStringsCalories,
    'study' || 'study_minutes' => l.searchWordStudy,
    'expense' => l.captureTypeExpense,
    'income' => l.captureTypeIncome,
    'weight' => l.storyBodyWeight,
    'body_fat' => l.storyBodyFat,
    'waist' => l.storyBodyWaist,
    'hips' => l.storyBodyHips,
    'chest' => l.storyBodyChest,
    'neck' => l.storyBodyNeck,
    'pulse' || 'heart_rate' => l.storyVitalsPulse,
    'resting_pulse' || 'resting_hr' => l.storyVitalsRestingPulse,
    'pressure' => l.storyVitalsPressure,
    _ => null,
  };
}
