/// How two versions of one record meet, per form (L2-230): which format a
/// version needs, which rule decides, and which fields it looks at.
///
/// Pure data. A form without a field list has no entry and is not synced.
/// Rust twin: `rust/crate/src/record_rules.rs`. Both are compared with
/// `test/fixtures/record_sync/forms.json`.
library;

/// What happens when both sides changed a record since the version both know.
enum RecordRule {
  /// The value fields are a candidate each side offers. Two different ones stay
  /// side by side until the person picks one; texts follow [text].
  value,

  /// The later version counts whole, the other stays readable.
  text,

  /// Independent facts of one record: each field is weighed alone, as a value.
  parts,

  /// Additions and removals of both sides are joined; the rest follows [text].
  set,

  /// The later version counts and nothing is kept: no one typed it.
  later,
}

final class RecordSyncForm {
  const RecordSyncForm(
    this.form,
    this.rule, {
    this.formats = const {2: 2},
    this.fields = const [],
    this.references = const [],
    this.localOnly = const [],
    this.zeroIsUnsaid = false,
    this.beats,
  });

  final String form;
  final RecordRule rule;

  /// Kind version → the lowest format that carries it.
  final Map<int, int> formats;

  /// Value fields, parts or sets, as [rule] says. `localDay` is the day of
  /// the record, every other name a payload field.
  final List<String> fields;

  /// Payload fields that hold the id of another record.
  final List<String> references;

  /// Payload fields that never leave this phone.
  final List<String> localOnly;

  /// A part stores "not said" as 0 or false.
  final bool zeroIsUnsaid;

  /// A version with this field true counts, whatever the times say.
  final String? beats;
}

/// Choices that hold amounts; every other choice follows [RecordRule.text].
const Set<String> kMoneyChoices = {'FinanceProfiles', 'finance_rules'};

const Map<int, int> _v1 = {1: 2};
const Map<int, int> _v3 = {3: 2};

/// Every form that can be synced.
const List<RecordSyncForm> kRecordSyncForms = [
  // Money.
  RecordSyncForm(
    'finance_entry',
    RecordRule.value,
    formats: {2: 2, 3: 2},
    fields: [
      'amount',
      'amountMinor',
      'currency',
      'direction',
      'txType',
      'localDay',
    ],
    references: ['targetAssetId', 'subscriptionId'],
  ),
  RecordSyncForm(
    'finance_budget',
    RecordRule.value,
    fields: ['category', 'monthlyLimit', 'currency'],
  ),
  // An amount is nothing without its currency, so the currency is a value
  // wherever an amount is one.
  RecordSyncForm(
    'finance_goal',
    RecordRule.value,
    fields: [
      'targetAmount',
      'currentAmount',
      'monthlyContribution',
      'currency',
    ],
  ),
  RecordSyncForm(
    'recurring_payment',
    RecordRule.value,
    fields: ['amount', 'currency'],
  ),
  RecordSyncForm(
    'finance_holding',
    RecordRule.value,
    fields: [
      'name',
      'assetType',
      'quantity',
      'avgPrice',
      'currentValueOverride',
    ],
  ),
  RecordSyncForm('portfolio_day', RecordRule.later),
  // Things.
  RecordSyncForm(
    'thing',
    RecordRule.value,
    fields: ['purchaseCost', 'currency', 'mileageKm'],
  ),
  RecordSyncForm(
    'thing_service',
    RecordRule.value,
    fields: ['amount', 'odometerKm', 'energyKwh'],
    references: ['assetId', 'financeTxId'],
  ),
  RecordSyncForm('thing_reminder', RecordRule.text, references: ['assetId']),
  // Health.
  RecordSyncForm(
    'health_day',
    RecordRule.parts,
    fields: [
      'caloriesConsumed',
      'protein',
      'carbs',
      'fats',
      'waterMl',
      'sleepHours',
      'workoutCompleted',
      'cardioMinutes',
      'stretchCompleted',
    ],
    zeroIsUnsaid: true,
  ),
  RecordSyncForm(
    'workout',
    RecordRule.value,
    formats: _v3,
    fields: [
      'durationMinutes',
      'sets',
      'avgHeartRate',
      'maxHeartRate',
      'hrZoneMinutes',
      'caloriesBurned',
    ],
  ),
  RecordSyncForm(
    'cardio',
    RecordRule.value,
    formats: _v3,
    fields: [
      'durationMinutes',
      'distanceKm',
      'avgHeartRate',
      'maxHeartRate',
      'zoneMinutes',
      'caloriesBurned',
    ],
  ),
  RecordSyncForm(
    'meal',
    RecordRule.value,
    formats: _v3,
    fields: [
      'calories',
      'proteinG',
      'carbsG',
      'fatG',
      'fiberG',
      'sodiumMg',
      'potassiumMg',
      'magnesiumMg',
      'omega3G',
      'ironMg',
      'vitB12Mcg',
      'vitDIu',
      'zincMg',
      'glycemicLoad',
      'waterMl',
      'portionGrams',
    ],
  ),
  RecordSyncForm(
    'reading',
    RecordRule.value,
    formats: _v3,
    fields: ['metricKey', 'value', 'unit', 'timestamp'],
  ),
  RecordSyncForm(
    'body_size',
    RecordRule.parts,
    formats: _v3,
    fields: [
      'chestCm',
      'waistCm',
      'hipsCm',
      'leftArmCm',
      'rightArmCm',
      'leftThighCm',
      'rightThighCm',
      'leftCalfCm',
      'rightCalfCm',
      'neckCm',
      'shouldersCm',
    ],
  ),
  RecordSyncForm(
    'blood_test',
    RecordRule.value,
    formats: _v3,
    fields: ['category', 'labName', 'markers', 'localDay'],
  ),
  RecordSyncForm(
    'mood',
    RecordRule.value,
    formats: _v3,
    fields: [
      'mood',
      'anxietyScore',
      'burnoutScore',
      'mentalClarity',
      'deepWorkHours',
      'screenTimeHours',
      'breathworkMinutes',
      'energy',
      'anxiety',
    ],
  ),
  RecordSyncForm('questionnaire', RecordRule.text, formats: _v3),
  RecordSyncForm(
    'medicine_plan',
    RecordRule.value,
    formats: _v3,
    fields: [
      'dosage',
      'dose',
      'frequency',
      'intakeTiming',
      'scheduledTimes',
      'isCyclic',
      'cycleDaysOn',
      'cycleDaysOff',
    ],
  ),
  RecordSyncForm(
    'medicine_dose',
    RecordRule.value,
    formats: _v3,
    fields: ['name', 'dosage', 'scheduledTime', 'isTaken'],
    references: ['medicineId'],
  ),
  RecordSyncForm(
    'health_document',
    RecordRule.text,
    localOnly: ['encryptedFilePath'],
  ),
  // Study.
  RecordSyncForm('course', RecordRule.text, formats: _v3),
  RecordSyncForm(
    'study_plan',
    RecordRule.text,
    formats: _v3,
    references: ['courseId'],
  ),
  RecordSyncForm(
    'study_task',
    RecordRule.text,
    formats: _v3,
    references: ['trackerId'],
  ),
  RecordSyncForm('study_tracker', RecordRule.text, formats: _v3),
  RecordSyncForm('study_day_plan', RecordRule.text, formats: _v3),
  RecordSyncForm(
    'study_session',
    RecordRule.value,
    fields: ['durationMinutes'],
    references: ['courseId'],
  ),
  // Routines and plans.
  RecordSyncForm('task', RecordRule.text, formats: _v1),
  RecordSyncForm('routine', RecordRule.text),
  RecordSyncForm(
    'routine_day',
    RecordRule.value,
    fields: ['value'],
    references: ['routineId'],
  ),
  RecordSyncForm(
    'habit',
    RecordRule.text,
    formats: _v3,
    references: ['stackedAfter'],
  ),
  RecordSyncForm(
    'habit_day',
    RecordRule.value,
    formats: _v3,
    fields: ['count'],
    references: ['habitId'],
  ),
  RecordSyncForm(
    'programme_run',
    RecordRule.set,
    fields: ['completedDaysJson'],
  ),
  RecordSyncForm('pause', RecordRule.text, formats: _v3),
  RecordSyncForm('life_goal', RecordRule.text),
  RecordSyncForm(
    'goal_progress',
    RecordRule.value,
    fields: ['progressPercent', 'localDay'],
    references: ['goalId'],
  ),
  RecordSyncForm('okr_cycle', RecordRule.text, formats: _v3),
  RecordSyncForm(
    'okr_goal',
    RecordRule.text,
    formats: _v3,
    references: ['cycleId'],
  ),
  RecordSyncForm(
    'okr_result',
    RecordRule.text,
    formats: _v3,
    references: ['objectiveId'],
  ),
  RecordSyncForm('quarter_plan', RecordRule.text, formats: _v3),
  RecordSyncForm('reminder', RecordRule.text, formats: _v3),
  RecordSyncForm(
    'day_note',
    RecordRule.value,
    formats: _v3,
    fields: ['alignmentScore', 'score'],
  ),
  // Words.
  RecordSyncForm('journal_entry', RecordRule.text),
  RecordSyncForm('gratitude_line', RecordRule.text),
  RecordSyncForm('person', RecordRule.text),
  RecordSyncForm('memory_fact', RecordRule.text, beats: 'rejectionMarker'),
  RecordSyncForm('stated_fact', RecordRule.text),
  // The value of a choice that holds amounts; see [kMoneyChoices].
  RecordSyncForm('choice', RecordRule.value, formats: _v1, fields: ['value']),
];

final Map<String, RecordSyncForm> _byName = {
  for (final f in kRecordSyncForms) f.form: f,
};

/// How [form] is synced, or null: this app does not sync it.
RecordSyncForm? recordSyncFormOf(String form) => _byName[form];

/// The rule for a record of [form] with [payload].
RecordRule recordRuleOf(RecordSyncForm form, Map<String, Object?> payload) =>
    form.form == 'choice' && !kMoneyChoices.contains(payload['key'])
    ? RecordRule.text
    : form.rule;
