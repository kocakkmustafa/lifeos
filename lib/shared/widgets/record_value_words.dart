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
  'anxiety' => l.brainMetricAnxiety,
  'energy' => l.brainMetricEnergy,
  'screenTimeHours' => l.brainMetricScreenTime,
  'dose' => l.healthMedsDose,
  'frequency' => l.lifeFrequency,
  'count' => l.routinesKindQuantity,
  'progressPercent' => l.courseFormFieldProgress,
  'alignmentScore' => l.lifePillAlignment,
  'weight' => l.weight,
  'direction' => l.recordFieldDirection,
  'txType' => l.recordFieldTxType,
  'avgPrice' => l.recordFieldAvgPrice,
  'odometerKm' => l.recordFieldOdometerKm,
  'energyKwh' => l.recordFieldEnergyKwh,
  'sets' => l.recordFieldSets,
  'reps' => l.recordFieldReps,
  'avgHeartRate' => l.recordFieldAvgHeartRate,
  'maxHeartRate' => l.recordFieldMaxHeartRate,
  'hrZoneMinutes' => l.recordFieldHrZoneMinutes,
  'distanceKm' => l.recordFieldDistanceKm,
  'zoneMinutes' => l.recordFieldZoneMinutes,
  'sodiumMg' => l.recordFieldSodiumMg,
  'potassiumMg' => l.recordFieldPotassiumMg,
  'magnesiumMg' => l.recordFieldMagnesiumMg,
  'omega3G' => l.recordFieldOmega3G,
  'ironMg' => l.recordFieldIronMg,
  'vitB12Mcg' => l.recordFieldVitB12Mcg,
  'vitDIu' => l.recordFieldVitDIu,
  'zincMg' => l.recordFieldZincMg,
  'glycemicLoad' => l.recordFieldGlycemicLoad,
  'portionGrams' => l.recordFieldPortionGrams,
  'leftArmCm' => l.recordFieldLeftArmCm,
  'rightArmCm' => l.recordFieldRightArmCm,
  'leftThighCm' => l.recordFieldLeftThighCm,
  'rightThighCm' => l.recordFieldRightThighCm,
  'leftCalfCm' => l.recordFieldLeftCalfCm,
  'rightCalfCm' => l.recordFieldRightCalfCm,
  'shouldersCm' => l.recordFieldShouldersCm,
  'labName' => l.recordFieldLabName,
  'burnoutScore' => l.recordFieldBurnoutScore,
  'mentalClarity' => l.recordFieldMentalClarity,
  'deepWorkHours' => l.recordFieldDeepWorkHours,
  'breathworkMinutes' => l.recordFieldBreathworkMinutes,
  'intakeTiming' => l.recordFieldIntakeTiming,
  'scheduledTimes' => l.recordFieldScheduledTimes,
  'isCyclic' => l.recordFieldIsCyclic,
  'cycleDaysOn' => l.recordFieldCycleDaysOn,
  'cycleDaysOff' => l.recordFieldCycleDaysOff,
  'scheduledTime' => l.recordFieldScheduledTime,
  'isTaken' => l.recordFieldIsTaken,
  'completedDaysJson' => l.recordFieldCompletedDaysJson,
  'score' => l.recordFieldScore,
  _ => null,
};

/// The word for a stored value that is not read as it is; null: it is.
/// Nothing at all, cleared or never written, has a word of its own.
String? recordValueWord(AppLocalizations l, Object? value) => switch (value) {
  null || '' || [] => l.importColumnNone,
  true => l.rutinStringsRoutineYes,
  false => l.brainCycleOptInNo,
  'income' => l.captureTypeIncome,
  'expense' => l.captureTypeExpense,
  _ => null,
};

/// The word for [value] of a [field] that holds one of the app's own codes;
/// null: no code of it, so it is what the person wrote.
String? recordCodeWord(AppLocalizations l, String field, String value) =>
    switch ((field, value)) {
      ('direction', 'in') => l.affordMoneyIn,
      ('direction', 'out') => l.affordMoneyOut,
      ('txType', 'income') => l.captureTypeIncome,
      ('txType', 'expense') => l.captureTypeExpense,
      ('txType', 'transfer') => l.financeQuickSegmentTransfer,
      ('txType', 'saving') => l.financeEntryNounSavings,
      ('txType', 'invest') => l.aiSummaryTxInvest,
      ('txType', 'withdraw') => l.aiSummaryTxWithdraw,
      ('assetType', 'stock') => l.searchWordAssetStock,
      ('assetType', 'crypto') => l.searchWordAssetCrypto,
      ('assetType', 'gold') => l.searchWordAssetGold,
      ('assetType', 'cash') => l.searchWordAssetCash,
      ('metricKey', final key) => switch (key) {
        'water' => l.brainMetricWater,
        'sleep_hours' => l.brainMetricSleep,
        'steps' => l.brainMetricSteps,
        'calories' => l.healthStringsCalories,
        'weight' => l.storyBodyWeight,
        'body_fat' => l.storyBodyFat,
        'heart_rate' => l.storyVitalsPulse,
        'resting_hr' => l.storyVitalsRestingPulse,
        'caffeine' => l.brainMetricCaffeine,
        'energy' => l.brainMetricEnergy,
        _ => null,
      },
      _ => null,
    };

/// [values] (field → value) as one text, [separator] between the fields.
/// A field without a name stands with its value alone.
String recordValuesText(
  Map<dynamic, dynamic> values, {
  required String locale,
  required String? Function(String field) name,
  required String? Function(Object? value) word,
  String? Function(String field, String value)? code,
  String separator = ' · ',
}) {
  final currency = values['currency'];
  final unit = values['unit'];
  bool there(Object? v) => v != null && v != '';
  final hasMoney = values.entries.any(
    (e) => there(e.value) && kMoneyValueFields.contains(e.key),
  );
  // Enough digits that two values a person wrote never read alike.
  final number = NumberFormat.decimalPattern(locale)
    ..maximumFractionDigits = 12;

  // [nested]: inside a list or a map, where brackets keep its ends apart.
  String said(String field, Object? value, {bool nested = false}) {
    String group(List<String> items, String between) {
      if (items.isEmpty) return word(null)!;
      final all = items.join(between);
      return nested ? '($all)' : all;
    }

    final own =
        (value is String ? code?.call(field, value) : null) ?? word(value);
    if (own != null) return own;
    if (field == 'localDay' || field == 'timestamp') {
      final at = value is int
          ? DateTime.fromMillisecondsSinceEpoch(value)
          : DateTime.tryParse('$value');
      if (at != null) {
        final day = DateFormat.yMMMd(locale);
        return (field == 'timestamp' ? day.add_Hms() : day).format(at);
      }
    }
    if (field.endsWith('Json') && value is String) {
      try {
        return said('', jsonDecode(value), nested: nested);
      } on FormatException {
        return value;
      }
    }
    return switch (value) {
      // Without a currency the usual two digits: never the bare minor units.
      final int minor when field == 'amountMinor' => number.format(
        fromMinor(minor, currency is String ? currency : ''),
      ),
      final num n => number.format(n),
      final List list => group([
        for (final item in list)
          if (item != null) said('', item, nested: true),
      ], '; '),
      // A key without a name stays as it is: it tells two maps apart.
      final Map map => group([
        for (final key in [...map.keys]..sort((x, y) => '$x'.compareTo('$y')))
          if (map[key] case final Object v)
            '${name('$key') ?? key}: ${said('$key', v, nested: true)}',
      ], ', '),
      _ => '$value',
    };
  }

  final parts = <String>[];
  for (final e in values.entries) {
    final field = '${e.key}';
    final value = e.value;
    // Said together with the amount or the measure it belongs to.
    if (field == 'currency' && hasMoney && there(value)) continue;
    if (field == 'unit' && there(values['value']) && there(value)) continue;
    // The same money twice: the plain amount is the one to read.
    if (field == 'amountMinor' &&
        values.containsKey('amount') &&
        (there(values['amount']) || !there(value))) {
      continue;
    }
    if (field == 'amount' && !there(value) && there(values['amountMinor'])) {
      continue;
    }
    var text = said(field, value);
    if (kMoneyValueFields.contains(field) &&
        there(value) &&
        currency is String &&
        currency.isNotEmpty) {
      text = '$text $currency';
    }
    if (field == 'value' && there(value) && unit is String && unit.isNotEmpty) {
      text = '$text $unit';
    }
    final label = name(field);
    parts.add(label == null ? text : '$label: $text');
  }
  return parts.join(separator);
}
