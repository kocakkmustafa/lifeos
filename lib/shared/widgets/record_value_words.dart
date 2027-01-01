/// A record's values as the person reads them (L2-230): each with the name of
/// its field, an amount with its currency.
library;

import 'dart:convert';

import 'package:intl/intl.dart';
import 'package:lifeos/domain/story/currency_digits.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// Fields that hold money and so carry the currency of their record.
const Set<String> kMoneyValueFields = {
  'amount',
  'amountMinor',
  'monthlyLimit',
  'targetAmount',
  'currentAmount',
  'monthlyContribution',
  'avgPrice',
  'currentValueOverride',
  'purchaseCost',
};

/// The name of [field] from the language files; null when they have none yet.
String? recordFieldName(AppLocalizations l, String field) => switch (field) {
  'amount' || 'amountMinor' => l.financeSubsFieldAmount,
  'currency' => l.aiSourceFieldCurrency,
  'localDay' => l.stripFieldDay,
  'category' => l.lifeGoalCategory,
  'monthlyLimit' => l.financeBudgetFieldLimit,
  'targetAmount' => l.trackersFieldTargetValue,
  'currentAmount' => l.financeGoalsFieldCurrent,
  'monthlyContribution' => l.financeGoalsFieldMonthly,
  'name' => l.healthMedsName,
  'title' => l.lifeGoalFieldTitle,
  'note' => l.categoriesFieldNote,
  'assetType' => l.categoriesFieldType,
  'quantity' => l.stripFieldQuantity,
  'currentValueOverride' => l.financePortfolioFieldValue,
  'purchaseCost' => l.lifeTextAssetsKvPurchaseCost,
  'mileageKm' => l.assetsFieldMileage,
  'caloriesConsumed' || 'calories' || 'caloriesBurned' => l.healthMacroCalories,
  'protein' || 'proteinG' => l.healthMacroProtein,
  'carbs' || 'carbsG' => l.healthMacroCarbs,
  'fats' || 'fatG' => l.healthMacroFat,
  'fiberG' => l.fiber,
  'waterMl' => l.water,
  'sleepHours' => l.sleep,
  'workoutCompleted' => l.todayWorkoutTitle,
  'cardioMinutes' => l.todayCardioTitle,
  'stretchCompleted' => l.storyWorkoutStretch,
  'durationMinutes' => l.mcpDurationLabel,
  'metricKey' => l.stripFieldMetric,
  'value' => l.healthValueLabel,
  'unit' => l.lifeUnit,
  'timestamp' => l.aiSourceFieldTime,
  'waistCm' => l.storyBodyWaist,
  'chestCm' => l.storyBodyChest,
  'hipsCm' => l.storyBodyHips,
  'neckCm' => l.storyBodyNeck,
  'markers' => l.healthMarkerLabel,
  'mood' => l.brainMoodLabel,
  'anxiety' || 'anxietyScore' => l.brainMetricAnxiety,
  'energy' => l.brainMetricEnergy,
  'screenTimeHours' => l.brainMetricScreenTime,
  'dose' || 'dosage' => l.healthMedsDose,
  'frequency' => l.lifeFrequency,
  'count' => l.routinesKindQuantity,
  'progressPercent' => l.courseFormFieldProgress,
  'alignmentScore' => l.lifePillAlignment,
  'weight' => l.weight,
  _ => null,
};

/// The word for a stored value that is not read as it is; null: it is.
String? recordValueWord(AppLocalizations l, Object value) => switch (value) {
  true => l.rutinStringsRoutineYes,
  false => l.brainCycleOptInNo,
  'income' => l.captureTypeIncome,
  'expense' => l.captureTypeExpense,
  _ => null,
};

/// [values] (field → value) as one text, [separator] between the fields.
/// A field without a name stands with its value alone.
String recordValuesText(
  Map<dynamic, dynamic> values, {
  required String locale,
  required String? Function(String field) name,
  required String? Function(Object value) word,
  String separator = ' · ',
}) {
  final currency = values['currency'];
  final unit = values['unit'];
  final hasMoney = values.entries.any(
    (e) => e.value != null && kMoneyValueFields.contains(e.key),
  );
  final number = NumberFormat.decimalPattern(locale);

  String said(String field, Object value) {
    final own = word(value);
    if (own != null) return own;
    if (field == 'localDay' || field == 'timestamp') {
      final at = value is int
          ? DateTime.fromMillisecondsSinceEpoch(value)
          : DateTime.tryParse('$value');
      if (at != null) {
        final day = DateFormat.yMMMd(locale);
        return (field == 'timestamp' ? day.add_Hm() : day).format(at);
      }
    }
    if (field.endsWith('Json') && value is String) {
      try {
        if (jsonDecode(value) case final Object list) return said('', list);
      } on FormatException {
        return value;
      }
    }
    return switch (value) {
      final int minor when field == 'amountMinor' && currency is String =>
        number.format(fromMinor(minor, currency)),
      final num n => number.format(n),
      final List list => [
        for (final item in list)
          if (item != null) said('', item),
      ].join('; '),
      final Map map => [
        for (final e in map.entries)
          if (e.value case final Object v)
            [?name('${e.key}'), said('${e.key}', v)].join(': '),
      ].join(', '),
      _ => '$value',
    };
  }

  final parts = <String>[];
  for (final e in values.entries) {
    final field = '${e.key}';
    final value = e.value;
    if (value == null) continue;
    // Said together with the amount or the measure it belongs to.
    if (field == 'currency' && hasMoney) continue;
    if (field == 'unit' && values['value'] != null) continue;
    // The same money twice: the plain amount is the one to read.
    if (field == 'amountMinor' && values['amount'] != null) continue;
    var text = said(field, value);
    if (kMoneyValueFields.contains(field) && currency is String) {
      text = '$text $currency';
    }
    if (field == 'value' && unit is String) text = '$text $unit';
    final label = name(field);
    parts.add(label == null ? text : '$label: $text');
  }
  return parts.join(separator);
}
