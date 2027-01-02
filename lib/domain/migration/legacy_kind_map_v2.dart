// L2-047: the old Drift sources carried by kinds version 2 (contract
// `requests/L2-045.md` section 6.3). Every old field has a target; the
// missing-field test of `legacy_kind_map_test.dart` decides. Plain data only:
// the library builds the entries (`_legacyDriftV2`), every one a mapped
// entry of kind version 2, a child entry when it names a `parent`.
part of 'legacy_kind_map.dart';

/// [_kLegacyMapTail] and the settings entries that stand here because the
/// main file is at its size limit.
const List<LegacyKindEntry> _kLegacyMapEnd = [
  // Schema 31: the sync of the new store.
  LegacyKindEntry.exempt(
    _d,
    'RecordSync',
    'sync state of the new store; its records are in Records',
    _column,
  ),
  LegacyKindEntry.exempt(
    _d,
    'RecordSyncNames',
    'index of RecordSync, no content',
    _column,
  ),
  LegacyKindEntry.exempt(
    _d,
    'RecordSyncPlaces',
    'how far the sync of the new store has read, no content',
    _column,
  ),
  ..._kLegacyMapTail,
  LegacyKindEntry.protect(
    _s,
    'nehir.sensitive::<scope>',
    'the person\'s choice to show sensitive records in the day stream',
    _suffix,
  ),
];

const List<Map<String, Object?>> _kLegacyDriftV2 = [
  {
    'name': 'HealthDailyLogs',
    'kind': 'measurement',
    'carries': {
      'ownerRef': 'ownerRef',
      'id': 'id',
      'date': 'localDay',
      'caloriesConsumed': 'caloriesConsumed',
      'protein': 'protein',
      'carbs': 'carbs',
      'fats': 'fats',
      'waterMl': 'waterMl',
      'sleepHours': 'sleepHours',
      'workoutCompleted': 'workoutCompleted',
      'cardioMinutes': 'cardioMinutes',
      'stretchCompleted': 'stretchCompleted',
      'createdAt': 'recordedAt',
      'updatedAt': 'updatedAt',
      'deletedAt': 'deletedAt',
    },
  },
  {
    'name': 'StudyDailyLogs',
    'kind': 'event',
    'parent': 'Courses',
    'carries': {
      'id': 'id',
      'date': 'localDay',
      'courseId': 'courseId',
      'minutesStudied': 'durationMinutes',
      'completed': 'completed',
      'note': 'note',
      'createdAt': 'recordedAt',
      'updatedAt': 'updatedAt',
      'deletedAt': 'deletedAt',
    },
  },
  {
    'name': 'Assets',
    'kind': 'asset',
    'sets': {'assetClass': 'financial'},
    'carries': {
      'ownerRef': 'ownerRef',
      'id': 'id',
      'assetName': 'name',
      'assetType': 'assetType',
      'quantity': 'quantity',
      'avgPrice': 'avgPrice',
      'currentValueOverride': 'currentValueOverride',
      'createdAt': 'recordedAt',
      'updatedAt': 'updatedAt',
      'deletedAt': 'deletedAt',
    },
  },
  {
    'name': 'FinanceTransactions',
    'kind': 'movement',
    'carries': {
      'ownerRef': 'ownerRef',
      'id': 'id',
      'date': 'localDay',
      'type': 'txType',
      'amount': 'amount',
      'category': 'category',
      'note': 'note',
      'createdAt': 'recordedAt',
      'updatedAt': 'updatedAt',
      'deletedAt': 'deletedAt',
    },
  },
  {
    'name': 'PortfolioSnapshots',
    'kind': 'asset',
    'sets': {'assetClass': 'snapshot'},
    'carries': {
      'ownerRef': 'ownerRef',
      'id': 'id',
      'date': 'localDay',
      'totalValue': 'totalValue',
      'dailyChange': 'dailyChange',
      'createdAt': 'recordedAt',
      'updatedAt': 'updatedAt',
      'deletedAt': 'deletedAt',
    },
  },
  {
    'name': 'FinanceBudgets',
    'kind': 'intent',
    'carries': {
      'ownerRef': 'ownerRef',
      'id': 'id',
      'category': 'category',
      'monthlyLimit': 'monthlyLimit',
      'currency': 'currency',
      'createdAt': 'recordedAt',
      'updatedAt': 'updatedAt',
      'deletedAt': 'deletedAt',
    },
  },
  {
    'name': 'FinanceGoals',
    'kind': 'intent',
    'carries': {
      'ownerRef': 'ownerRef',
      'id': 'id',
      'name': 'title',
      'targetAmount': 'targetAmount',
      'currentAmount': 'currentAmount',
      'monthlyContribution': 'monthlyContribution',
      'targetDate': 'targetDate',
      'currency': 'currency',
      'createdAt': 'recordedAt',
      'updatedAt': 'updatedAt',
      'deletedAt': 'deletedAt',
    },
  },
  {
    'name': 'Subscriptions',
    'kind': 'intent',
    'carries': {
      'ownerRef': 'ownerRef',
      'id': 'id',
      'title': 'title',
      'amount': 'amount',
      'period': 'period',
      'category': 'category',
      'nextChargeDate': 'nextChargeDate',
      'currency': 'currency',
      'kind': 'subscriptionKind',
      'txType': 'txType',
      'createdAt': 'recordedAt',
      'updatedAt': 'updatedAt',
      'deletedAt': 'deletedAt',
    },
  },
  {
    'name': 'PhysicalAssets',
    'kind': 'asset',
    'sets': {'assetClass': 'physical'},
    'carries': {
      'ownerRef': 'ownerRef',
      'id': 'id',
      'name': 'name',
      'kind': 'physicalKind',
      'purchaseDate': 'purchaseDate',
      'purchaseCost': 'purchaseCost',
      'currency': 'currency',
      'warrantyUntil': 'warrantyUntil',
      'insuranceRenewal': 'insuranceRenewal',
      'serialNo': 'serialNo',
      'make': 'make',
      'model': 'model',
      'modelYear': 'modelYear',
      'mileageKm': 'mileageKm',
      'fuelType': 'fuelType',
      'createdAt': 'recordedAt',
      'updatedAt': 'updatedAt',
      'deletedAt': 'deletedAt',
    },
  },
  {
    'name': 'AssetMaintenanceRecords',
    'kind': 'event',
    'parent': 'PhysicalAssets',
    'carries': {
      'id': 'id',
      'date': 'localDay',
      'assetId': 'assetId',
      'type': 'maintenanceType',
      'amount': 'amount',
      'odometerKm': 'odometerKm',
      'energyKwh': 'energyKwh',
      'note': 'note',
      'financeTxId': 'financeTxId',
      'createdAt': 'recordedAt',
      'updatedAt': 'updatedAt',
      'deletedAt': 'deletedAt',
    },
  },
  {
    'name': 'AssetReminders',
    'kind': 'intent',
    'parent': 'PhysicalAssets',
    'carries': {
      'id': 'id',
      'assetId': 'assetId',
      'kind': 'reminderKind',
      'title': 'title',
      'dueDate': 'dueDate',
      'dueMileageKm': 'dueMileageKm',
      'createdAt': 'recordedAt',
      'updatedAt': 'updatedAt',
      'deletedAt': 'deletedAt',
    },
  },
  {
    'name': 'LongTermGoals',
    'kind': 'intent',
    'carries': {
      'ownerRef': 'ownerRef',
      'id': 'id',
      'horizon': 'horizon',
      'title': 'title',
      'description': 'description',
      'targetDate': 'targetDate',
      'linkedModule': 'linkedModule',
      'measurableTarget': 'measurableTarget',
      'milestonesJson': 'milestonesJson',
      'createdAt': 'recordedAt',
      'updatedAt': 'updatedAt',
      'deletedAt': 'deletedAt',
    },
  },
  {
    'name': 'GoalProgressLogs',
    'kind': 'measurement',
    'parent': 'LongTermGoals',
    'carries': {
      'id': 'id',
      'date': 'localDay',
      'goalId': 'goalId',
      'progressPercent': 'progressPercent',
      'createdAt': 'recordedAt',
      'updatedAt': 'updatedAt',
      'deletedAt': 'deletedAt',
    },
  },
  {
    'name': 'Routines',
    'kind': 'intent',
    'carries': {
      'ownerRef': 'ownerRef',
      'id': 'id',
      'moduleType': 'moduleType',
      'name': 'title',
      'frequency': 'frequency',
      'frequencyType': 'frequencyType',
      'specificDays': 'specificDaysJson',
      'critical': 'critical',
      'streakType': 'streakType',
      'metadataJson': 'metadataJson',
      'createdAt': 'recordedAt',
      'updatedAt': 'updatedAt',
      'deletedAt': 'deletedAt',
    },
  },
  {
    'name': 'RoutineLogs',
    'kind': 'event',
    'parent': 'Routines',
    'carries': {
      'id': 'id',
      'date': 'localDay',
      'routineId': 'routineId',
      'completed': 'completed',
      'skipped': 'skipped',
      'value': 'value',
      'note': 'note',
      'createdAt': 'recordedAt',
      'updatedAt': 'updatedAt',
      'deletedAt': 'deletedAt',
    },
  },
  {
    'name': 'ProgramEnrollments',
    'kind': 'intent',
    'carries': {
      'ownerRef': 'ownerRef',
      'id': 'id',
      'programId': 'programId',
      'startDate': 'startDate',
      'status': 'status',
      'completedDaysJson': 'completedDaysJson',
      'createdAt': 'recordedAt',
      'updatedAt': 'updatedAt',
      'deletedAt': 'deletedAt',
    },
  },
];

// L2-224: the decision screens' choices of the person in the personal meta
// (in the lists of the library, after the assistant permissions); L2-085:
// the rules the person chose to learn from a correction; L2-190: the
// person's own consent to the outside meaning service.
const List<String> _kDecisionMetaNames = [
  'weekly_goals',
  'experiments',
  'correction_rules',
  'meaning_consent',
  'ritual_days',
  'own_marks',
  'nutrition_targets',
  'sick_day_answer',
];
const List<LegacyKindEntry> _kDecisionMetaEntries = [
  LegacyKindEntry.protect(
    _s,
    'weekly_goals',
    'which of the app\'s closed goals the person watches week by week; a '
        'choice of the person',
    _scope,
  ),
  LegacyKindEntry.protect(
    _s,
    'experiments',
    'the personal experiment the person started and agreed to (two of the '
        'app\'s closed metric names and a start day); a choice of the person',
    _scope,
  ),
  LegacyKindEntry.protect(
    _s,
    'correction_rules',
    'rules the person chose to learn from a correction (kind, field, value, '
        'words); a decision of the person',
    _scope,
  ),
  // L2-190: the person's own consent to the outside meaning service.
  LegacyKindEntry.protect(
    _s,
    'meaning_consent',
    'whether the person consented to send the texts the search may read to '
        'an outside meaning service (text version, yes or no, time, mark of '
        'the phone); a decision of the person',
    _scope,
  ),
  LegacyKindEntry.protect(
    _s,
    'ritual_days',
    'which ritual slots (morning, evening) the person started, finished or '
        'skipped and which questions were asked on each of the last 14 dates, '
        'and the person\'s choice to switch the ritual off; never a word of an '
        'answer',
    _scope,
  ),
  LegacyKindEntry.protect(
    _s,
    'own_marks',
    'which places of the phone without an owner (gratitude lines, the '
        'mentor\'s manner) the person wrote, each with a digest; never the text',
    _scope,
  ),
  LegacyKindEntry.protect(
    _s,
    'nutrition_targets',
    'the calories and macros a day the person set for themselves; a choice of '
        'the person',
    _scope,
  ),
  LegacyKindEntry.protect(
    _s,
    'sick_day_answer',
    'whether the person put today\'s plans off on a day they marked as a sick '
        'day (the day, the answer, ids of what was put off); never a word',
    _scope,
  ),
  // L2-088: which start screen `/home` shows first (a device setting of the
  // screen, no record; nothing stored means the former start screen).
  LegacyKindEntry.exempt(_s, 'start.screen', 'screen preference'),
  // L2-190: accounts whose records left the phone with a deletion still owed.
  LegacyKindEntry.exempt(
    _s,
    'meaning_forget_owed',
    'accounts the outside meaning service must still forget; stays in place',
  ),
  // The age lock over an erase of the whole phone; gone at the next start.
  LegacyKindEntry.exempt(
    _s,
    'age_lock_kept',
    'the age lock held before an erase; stays in place',
  ),
  // L2-190: which phone a meaning consent was given on.
  LegacyKindEntry.exempt(
    _s,
    'meaning_phone_mark',
    'random mark of this phone; stays in place',
  ),
];
