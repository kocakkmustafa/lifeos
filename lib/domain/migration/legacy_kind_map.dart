/// Old store → new store map (YENİ-14a/14c, L2-037; roadmap section 5.1).
///
/// PURE and `const`: opens no store, moves no data. The copy is L2-045.
///
/// Every place that can hold something of a person has exactly one entry:
/// every `@HiveType` type, every Drift table class, every brain `CellFamily`,
/// every Hive box (and every key family of a box that holds several) and
/// every settings key (secure storage, preferences, the secure settings box
/// and the personal meta box). The inventory is locked by
/// `legacy_kind_map_test.dart`: a new type, table, family, box or key without
/// an entry turns it red, and so does removing any single entry.
///
/// The rule (decided 2026-12-23): no old record of a person is deleted,
/// dropped or hidden.
/// - [LegacyOutcome.mapped]: a target kind of `kind_registry.dart`, ONLY when
///   the kind carries every field of the old value without loss
///   ([LegacyKindEntry.carries]: old field → kind or envelope field).
/// - [LegacyOutcome.protectedArea]: no kind fits without loss, or there is
///   doubt. The old value is kept as it is in the protected area
///   (`legacy_holds`), readable and exportable by its owner, with the
///   one-line reason in [LegacyKindEntry.note].
/// - [LegacyOutcome.exempt]: holds nothing of a person (cache, counter, screen
///   state, device marker, key material). It stays where it is; it is not
///   copied. Key material and access tokens are never copied or exported,
///   but they are listed here so the inventory is whole.
/// - [LegacyOutcome.split]: a box or table whose parts have entries of their
///   own ([LegacyKindEntry.parts] in [LegacyKindEntry.partStore]).
///
/// Owners. Owner refs are `'guest'`, `'acct:<scope>'`, or `''` (unclaimed).
/// Every entry has a [LegacyOwnerSource] that says where the copy reads the
/// owner of one old value: the `<scope>::<id>` key of a box (a bare key has
/// no owner), the owner field of a row (Drift `owner_ref`, finance Hive
/// `_financeOwnerV1`; finance `''` is the unclaimed device archive), the parent row of a child table, the owner
/// stamp of a brain cell, or nothing at all ([LegacyOwnerSource.device]:
/// preferences, secure storage, the secure settings box, top-level
/// `app_meta`, archive tables, bare box keys).
///
/// A value whose owner is `''` (unclaimed, or any device-source value) NEVER
/// becomes a normal record and is NEVER attributed to the active or the
/// first account of the device: [targetFor] sends it to the protected area,
/// held unclaimed with owner `''` ([heldOwnerRef]). Only its owner can claim
/// it later.
library;

import 'package:lifeos/domain/registry/kind_registry.dart';

export 'package:lifeos/domain/migration/legacy_settings_keys.dart';

/// Where the old value lives.
enum LegacyStore {
  /// `@HiveType` class or enum (name = Dart type name).
  hive,

  /// Drift table class (AppDatabase and BrainDatabase; name = class name).
  drift,

  /// Brain `CellFamily` value (name = enum value; Drift `Cells.family`).
  brain,

  /// Hive box (name = box name, or `box#part` for one key family of a box
  /// that holds several).
  box,

  /// Settings key (secure storage, preferences, secure settings box,
  /// personal meta box; name = the key or its pattern).
  setting,
}

enum LegacyOutcome { mapped, protectedArea, exempt, split }

/// Where the copy reads the owner of one old value.
enum LegacyOwnerSource {
  /// `<scope>::<id>` key of a Hive box (also `<scope>::<id>::aside`); a bare
  /// key has no owner (`''`).
  scopeKey,

  /// `<base>::<scope>` key (scope LAST, e.g. `chat_pending_notes_v1`); the
  /// bare `<base>` key has no owner.
  scopeSuffix,

  /// `<base>::<scope>::<rest>` key (scope in the MIDDLE, e.g.
  /// `capture_erase_v1`).
  scopeInfix,

  /// `<scope>::<id>` key, or an earlier `<prefix>|<scope>|<rest>` key of the
  /// same box (`smartq|<scope>|<kind>|<metric>`).
  scopeKeyOrPipe,

  /// The map key of `app_meta.meta['scopes'][<scope>]`: the slice key is the
  /// scope itself.
  sliceKey,

  /// Owner field of the row: `owner_ref` of a Drift root table, or the
  /// `_financeOwnerV1` field of a finance Hive row; `''` = unclaimed.
  ownerColumn,

  /// `o:<ownerRef>|<key>` key of an owner-qualified finance preference
  /// (`FinanceOwnerEnvelope.qualifiedKey`); a plain key names no owner
  /// ([readQualifiedKeyOwner]).
  ownerKeyPrefix,

  /// `o:<ownerRef>|<day>` key AND the `_financeOwnerV1` stamp of the value
  /// (snapshot days; the app reads a value only when both agree). Needs the
  /// value: [readOwnerRef] gives `''`; the copy calls [readQualifiedKeyOwner]
  /// with `stampRequired: true` and the stamp.
  ownerKeyAndStamp,

  /// A child table row belongs to the owner of its parent row
  /// ([LegacyKindEntry.parent]).
  parentRow,

  /// Owner stamp of a brain cell (edges: both end cells).
  ownerStamp,

  /// Device-wide: no owner is stored; always held unclaimed (`''`).
  device,
}

/// Envelope fields of `registry_envelope.dart` an old field may land in.
const Set<String> kLegacyEnvelopeFields = {
  'id',
  'ownerRef',
  'occurredAt',
  'recordedAt',
  'localDay',
  'deletedAt',
  'revision',
};

/// Owner source of a store when the entry names none.
LegacyOwnerSource defaultOwnerSource(LegacyStore store) => switch (store) {
  LegacyStore.hive => LegacyOwnerSource.scopeKey,
  LegacyStore.drift => LegacyOwnerSource.ownerColumn,
  LegacyStore.brain => LegacyOwnerSource.ownerStamp,
  LegacyStore.box => LegacyOwnerSource.scopeKey,
  LegacyStore.setting => LegacyOwnerSource.device,
};

class LegacyKindEntry {
  final LegacyStore store;
  final String name;
  final LegacyOutcome outcome;

  /// Only for [LegacyOutcome.mapped]: a `kKindRegistry` key.
  final String? kind;

  /// Only for [LegacyOutcome.mapped]: the version of [kind] the values are
  /// written in (L2-047: version 2 carries the old Drift fields).
  final int kindVersion;

  /// Only for [LegacyOutcome.mapped]: every old field → the kind payload
  /// field or envelope field ([kLegacyEnvelopeFields]) that carries it.
  final Map<String, String> carries;

  /// Only for [LegacyOutcome.mapped]: payload fields the copy sets from the
  /// SOURCE, the same for every value of it, never read from a value
  /// (L2-047 6.1.11: asset `assetClass`).
  final Map<String, String> sets;

  /// Only for [LegacyOutcome.split]: names of the part entries, all in
  /// [partStore].
  final List<String> parts;
  final LegacyStore? partStore;

  /// One line: reason of a protected or exempt entry, note of a mapped one.
  final String note;

  /// Owner source named by the entry; null = [defaultOwnerSource].
  final LegacyOwnerSource? owner;

  /// Only for [LegacyOwnerSource.parentRow]: the Drift class of the parent.
  final String? parent;

  const LegacyKindEntry.mapsTo(
    this.store,
    this.name,
    String this.kind, {
    required this.carries,
    this.kindVersion = 1,
    this.sets = const {},
    this.note = '',
    this.owner,
  }) : outcome = LegacyOutcome.mapped,
       parts = const [],
       partStore = null,
       parent = null;

  /// A child row mapped with the owner of its [parent] row.
  const LegacyKindEntry.mapsChild(
    this.store,
    this.name,
    String this.kind, {
    required this.carries,
    required String this.parent,
    this.kindVersion = 1,
    this.sets = const {},
    this.note = '',
  }) : outcome = LegacyOutcome.mapped,
       owner = LegacyOwnerSource.parentRow,
       parts = const [],
       partStore = null;

  const LegacyKindEntry.protect(
    this.store,
    this.name,
    String reason, [
    this.owner,
  ]) : outcome = LegacyOutcome.protectedArea,
       kind = null,
       carries = const {},
       kindVersion = 1,
       sets = const {},
       parts = const [],
       partStore = null,
       parent = null,
       note = reason;

  /// A child row kept in the protected area with the owner of [parent].
  const LegacyKindEntry.protectChild(
    this.store,
    this.name,
    String reason, {
    required String this.parent,
  }) : outcome = LegacyOutcome.protectedArea,
       owner = LegacyOwnerSource.parentRow,
       kind = null,
       carries = const {},
       kindVersion = 1,
       sets = const {},
       parts = const [],
       partStore = null,
       note = reason;

  const LegacyKindEntry.exempt(
    this.store,
    this.name,
    String reason, [
    this.owner,
  ]) : outcome = LegacyOutcome.exempt,
       kind = null,
       carries = const {},
       kindVersion = 1,
       sets = const {},
       parts = const [],
       partStore = null,
       parent = null,
       note = reason;

  /// A child row that holds nothing of a person; [parent] names its owner.
  const LegacyKindEntry.exemptChild(
    this.store,
    this.name,
    String reason, {
    required String this.parent,
  }) : outcome = LegacyOutcome.exempt,
       owner = LegacyOwnerSource.parentRow,
       kind = null,
       carries = const {},
       kindVersion = 1,
       sets = const {},
       parts = const [],
       partStore = null,
       note = reason;

  const LegacyKindEntry.split(
    this.store,
    this.name,
    String note_, {
    required LegacyStore this.partStore,
    required this.parts,
    this.owner,
  }) : outcome = LegacyOutcome.split,
       kind = null,
       carries = const {},
       kindVersion = 1,
       sets = const {},
       parent = null,
       note = note_;

  LegacyOwnerSource get ownerSource => owner ?? defaultOwnerSource(store);
}

/// A scope as the app writes it: `'guest'` or an account id (letters,
/// digits, `-`, `_`; no `::`, `|` or blank).
final RegExp _scopeRe = RegExp(r'^[A-Za-z0-9][A-Za-z0-9_-]*$');

/// Owner ref of [scope] as `FinanceOwnerRefs.forScope` writes it; `''` for
/// anything that is not a scope.
String ownerRefForScope(String scope) {
  if (scope == 'guest') return 'guest';
  return _scopeRe.hasMatch(scope) ? 'acct:$scope' : '';
}

/// True only for what [ownerRefForScope] produces: `'guest'` and
/// `'acct:<account id>'`. `''`, `'acct:'`, `'acct: '`, `'acct:a::b'`,
/// `'acct:guest'` and anything else are unclaimed.
bool isClaimedOwnerRef(String ownerRef) {
  if (ownerRef == 'guest') return true;
  if (!ownerRef.startsWith('acct:')) return false;
  final scope = ownerRef.substring('acct:'.length);
  return scope != 'guest' && _scopeRe.hasMatch(scope);
}

/// Owner ref of one old value whose owner [source] reads from [raw]: the
/// Hive key for the key sources, the slice key for
/// [LegacyOwnerSource.sliceKey], the stored owner for the row and stamp
/// sources. `''` when no owner is named; never the active account.
String readOwnerRef(LegacyOwnerSource source, String raw) {
  String fromScope(String scope) => ownerRefForScope(scope);
  final segs = raw.split('::');
  switch (source) {
    case LegacyOwnerSource.device:
      return '';
    case LegacyOwnerSource.scopeKey:
      return segs.length < 2 ? '' : fromScope(segs.first);
    case LegacyOwnerSource.scopeSuffix:
      return segs.length == 2 ? fromScope(segs.last) : '';
    case LegacyOwnerSource.scopeInfix:
      return segs.length >= 3 ? fromScope(segs[1]) : '';
    case LegacyOwnerSource.scopeKeyOrPipe:
      if (segs.length >= 2) return fromScope(segs.first);
      final p = raw.split('|');
      return p.length >= 4 && p.first == kLegacyPipePrefix
          ? fromScope(p[1])
          : '';
    case LegacyOwnerSource.ownerKeyPrefix:
      return readQualifiedKeyOwner(raw);
    case LegacyOwnerSource.ownerKeyAndStamp:
      return '';
    case LegacyOwnerSource.sliceKey:
      return fromScope(raw);
    case LegacyOwnerSource.ownerColumn:
    case LegacyOwnerSource.parentRow:
    case LegacyOwnerSource.ownerStamp:
      return isClaimedOwnerRef(raw) ? raw : '';
  }
}

/// First segment of the earlier `smartq|<scope>|<kind>|<metric>` keys.
const String kLegacyPipePrefix = 'smartq';

/// Owner of an `o:<ownerRef>|<key>` key; `''` for any other key or an
/// unclaimed owner. With [stampRequired] the value's `_financeOwnerV1`
/// ([stamped]) must name the same owner, else `''`; a [stamped] value that
/// names another owner is `''` in any case. Never the active account.
String readQualifiedKeyOwner(
  String key, {
  bool stampRequired = false,
  Object? stamped,
}) {
  if (!key.startsWith('o:')) return '';
  final bar = key.indexOf('|');
  if (bar < 0) return '';
  final owner = key.substring(2, bar);
  if (!isClaimedOwnerRef(owner)) return '';
  if ((stampRequired || stamped != null) && stamped != owner) return '';
  return owner;
}

/// Owner under which a value of [e] read with [ownerRef] is held: `''` for a
/// device-source entry or an unclaimed owner, never the active account.
String heldOwnerRef(LegacyKindEntry e, String ownerRef) =>
    e.ownerSource == LegacyOwnerSource.device || !isClaimedOwnerRef(ownerRef)
    ? ''
    : ownerRef;

/// Outcome for one old value of [e] whose owner reads as [ownerRef]. A
/// mapped value without a claimed owner goes to the protected area, held
/// unclaimed; every other outcome stays as the entry says.
LegacyOutcome targetFor(LegacyKindEntry e, String ownerRef) {
  if (e.outcome != LegacyOutcome.mapped) return e.outcome;
  return heldOwnerRef(e, ownerRef).isEmpty
      ? LegacyOutcome.protectedArea
      : LegacyOutcome.mapped;
}

/// Entry of an unknown settings key whose name says it holds a secret.
const String kLegacySecretLikeKey = 'secret-like key (any area)';

const LegacyStore _h = LegacyStore.hive;
const LegacyStore _d = LegacyStore.drift;
const LegacyStore _b = LegacyStore.brain;
const LegacyStore _x = LegacyStore.box;
const LegacyStore _s = LegacyStore.setting;

const LegacyOwnerSource _scope = LegacyOwnerSource.scopeKey;
const LegacyOwnerSource _suffix = LegacyOwnerSource.scopeSuffix;
const LegacyOwnerSource _infix = LegacyOwnerSource.scopeInfix;
const LegacyOwnerSource _pipe = LegacyOwnerSource.scopeKeyOrPipe;
const LegacyOwnerSource _slice = LegacyOwnerSource.sliceKey;
const LegacyOwnerSource _column = LegacyOwnerSource.ownerColumn;
const LegacyOwnerSource _keyOwner = LegacyOwnerSource.ownerKeyPrefix;
const LegacyOwnerSource _stamp = LegacyOwnerSource.ownerStamp;
const LegacyOwnerSource _device = LegacyOwnerSource.device;

const String _enumField =
    'enum value inside a record, no stored value of its own';
const String _inSummary =
    'part of DailySummary; kept whole with it in the protected area';
const String _template = 'plan or template structure; no kind fits it';
const String _profile = 'profile of the person; settings have no kind';
const String _mixed = 'mixed content; no single kind fits without loss';
const String _cache = 'cache recomputed from the source records';
const String _counter = 'counter or time stamp of the app, no content';
const String _marker = 'device or job marker, no content of a person';
const String _secret = 'key material or token; never copied or exported';
const String _journal =
    'the gate journal itself; continues in schema 27, not copied';
const String _newStore =
    'new store (schema 27): target of the copy, never its source; '
    'exported and erased per owner through OwnedRows';
const String _plan = 'user setting or plan; no kind holds its values';
const String _freeMap =
    'free-form map rows; no loss-free field list for any kind';
const String _deviceHeld =
    'device-wide value of a person; held unclaimed (owner empty)';
const String _otherKey = 'any other key; doubt, kept as found and';

/// Parts of the secure settings box (keys read and written through
/// `HiveService.read/write/deleteSecureSetting`).
const List<String> _secureSettingsParts = [
  '__failure_journal_probe__',
  'capture_erase_v1::<scope>::<id>',
  'chat_pending_notes_v1',
  'consent.pending_withdrawal.v1',
  'consent.purge_pending.v1',
  'consent.records.v1',
  'consent.records.v1.unreadable',
  'consent.server_synced.v1',
  'health_connected',
  'integrity_last_failure_time',
  'integrity_last_failure_type',
  'integrity_retry_count',
  'integrity_wipe_state',
  'mentor_persona_id',
  'on_device_llm_opt_in',
  'user.persona',
  'user.persona.<part>',
  'secure_settings#other',
];

/// Parts of the personal meta box (`PersonalMetaBox.keys`).
const List<String> _personalMetaParts = [
  'reminders',
  'permaScores',
  'swlsAssessments',
  'okrCycles',
  'okrObjectives',
  'okrKeyResults',
  'okrHealthChecks',
  'okrMetricLinks',
  'habitLogs',
  'habitStacks',
  'providerCredentialDenied',
  'providerCredentialAccountBinding',
  'hydrationGoalMl',
  'hydrationReminderMin',
  'lastHealthSyncTime',
  'reviewActiveDays',
  'reviewLastPromptAt',
  'reviewPromptCount',
  'gemmaDownloadConsentV1',
  'debugPremiumOverride',
  'app_meta_personal#other',
];

const List<LegacyKindEntry> kLegacyKindMap = [
  // ---- Hive types: today/domain/models/daily_models.dart ----
  LegacyKindEntry.protect(
    _h,
    'DailySummary',
    'day container with manual values next to computed ones',
  ),
  LegacyKindEntry.protect(_h, 'TrackedValue', _inSummary),
  LegacyKindEntry.protect(_h, 'ComputedStress', _inSummary),
  LegacyKindEntry.protect(_h, 'StressFactor', _inSummary),
  LegacyKindEntry.protect(
    _h,
    'DailyHealthData',
    'mixed day health container (measurement, event, goal)',
  ),
  LegacyKindEntry.protect(
    _h,
    'DailyMeal',
    'isCompleted defaults to false: a planned meal is no event; doubt',
  ),
  LegacyKindEntry.protect(
    _h,
    'WorkoutExercise',
    'program item or done set cannot be told apart',
  ),
  LegacyKindEntry.protect(
    _h,
    'DailyMed',
    'isTaken defaults to false: a not-taken medicine is no event; doubt',
  ),
  LegacyKindEntry.protect(_h, 'DailyEducationData', _inSummary),
  LegacyKindEntry.protect(
    _h,
    'DailyTask',
    'intent has no field for progress (0..1 next to isCompleted)',
  ),
  LegacyKindEntry.protect(_h, 'DailyFinanceData', _inSummary),
  LegacyKindEntry.protect(
    _h,
    'DailyLifeData',
    'own score next to a possibly inferred comment',
  ),
  // ---- Hive types: education/models/education_models.dart ----
  LegacyKindEntry.exempt(_h, 'CoursePriority', _enumField),
  LegacyKindEntry.exempt(_h, 'TaskStatus', _enumField),
  LegacyKindEntry.exempt(_h, 'SkillMasteryLevel', _enumField),
  LegacyKindEntry.protect(_h, 'SkillNode', 'skill graph node; no kind fits'),
  LegacyKindEntry.protect(
    _h,
    'EducationTask',
    'intent has no field for course, due date, duration, priority',
  ),
  LegacyKindEntry.protect(_h, 'EducationLesson', _template),
  LegacyKindEntry.protect(_h, 'EducationModule', _template),
  LegacyKindEntry.protect(
    _h,
    'EducationCourse',
    'intent has no field for hours, modules, skill tree, priority',
  ),
  LegacyKindEntry.protect(
    _h,
    'FocusSession',
    'event has no field for course, task, focus score, notes',
  ),
  LegacyKindEntry.protect(
    _h,
    'EducationDailySnapshot',
    'day snapshot whose sources may be gone',
  ),
  LegacyKindEntry.protect(
    _h,
    'PlannedScheduleItem',
    'intent has no field for course, weekday, time slot, recurrence',
  ),
  // ---- Hive types: education/data/models ----
  LegacyKindEntry.protect(
    _h,
    'GrowthRecommendationModel',
    'inference has no field for url, source, saved or done flags',
  ),
  LegacyKindEntry.protect(
    _h,
    'SkillMetricModel',
    'measurement has no unit for a score nor a field for the trend',
  ),
  LegacyKindEntry.protect(
    _h,
    'GrowthProfileModel',
    'profile or computed summary cannot be told apart',
  ),

  // ---- Drift: AppDatabase ----
  LegacyKindEntry.protect(_d, 'UserProfiles', _profile, _device),
  LegacyKindEntry.exempt(
    _d,
    'AppSettings',
    'theme, motion, setup flag',
    _device,
  ),
  LegacyKindEntry.exempt(_d, 'OnboardingStates', 'setup screen state', _device),
  LegacyKindEntry.exempt(_d, 'TodayCardConfigs', 'screen layout', _device),
  LegacyKindEntry.protect(
    _d,
    'HealthProfiles',
    'dated statements about health; profile, no kind',
    _device,
  ),
  LegacyKindEntry.protect(_d, 'WorkoutPrograms', _template, _device),
  LegacyKindEntry.protect(_d, 'WorkoutExercises', _template, _device),
  LegacyKindEntry.protect(
    _d,
    'DietTargets',
    'intent has no fields for calories and macro targets',
    _device,
  ),
  LegacyKindEntry.protect(
    _d,
    'HydrationTargets',
    'intent has no field for the daily ml target',
    _device,
  ),
  LegacyKindEntry.protect(
    _d,
    'SleepTargets',
    'intent has no field for the target hours',
    _device,
  ),
  LegacyKindEntry.protect(
    _d,
    'SupplementLists',
    'plan or stock cannot be told apart',
    _device,
  ),
  LegacyKindEntry.mapsTo(
    _d,
    'HealthDailyLogs',
    kKindMeasurement,
    kindVersion: 2,
    note: 'kinds v2 (L2-047): held until the handover',
    carries: {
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
  ),
  LegacyKindEntry.protect(_d, 'EducationProfiles', _profile, _device),
  LegacyKindEntry.protect(
    _d,
    'Courses',
    'intent has no field for type, dates, platform, progress, certificate',
  ),
  LegacyKindEntry.protectChild(
    _d,
    'StudyPrograms',
    _template,
    parent: 'Courses',
  ),
  LegacyKindEntry.mapsChild(
    _d,
    'StudyDailyLogs',
    kKindEvent,
    kindVersion: 2,
    parent: 'Courses',
    note: 'kinds v2 (L2-047): held until the handover',
    carries: {
      'id': 'id',
      'date': 'localDay',
      'courseId': 'courseId',
      'minutesStudied': 'durationMinutes',
      'completed': 'completed',
      'createdAt': 'recordedAt',
      'updatedAt': 'updatedAt',
      'deletedAt': 'deletedAt',
    },
  ),
  LegacyKindEntry.protect(
    _d,
    'FinanceProfiles',
    'stated income is a setting, never a movement',
  ),
  LegacyKindEntry.mapsTo(
    _d,
    'Assets',
    kKindAsset,
    kindVersion: 2,
    sets: {'assetClass': 'financial'},
    note: 'kinds v2 (L2-047): held until the handover',
    carries: {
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
  ),
  LegacyKindEntry.mapsTo(
    _d,
    'FinanceTransactions',
    kKindMovement,
    kindVersion: 2,
    note: 'kinds v2 (L2-047): held until the handover',
    carries: {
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
  ),
  LegacyKindEntry.mapsTo(
    _d,
    'PortfolioSnapshots',
    kKindAsset,
    kindVersion: 2,
    sets: {'assetClass': 'snapshot'},
    note: 'kinds v2 (L2-047): held until the handover',
    carries: {
      'ownerRef': 'ownerRef',
      'id': 'id',
      'date': 'localDay',
      'totalValue': 'totalValue',
      'dailyChange': 'dailyChange',
      'createdAt': 'recordedAt',
      'updatedAt': 'updatedAt',
      'deletedAt': 'deletedAt',
    },
  ),
  LegacyKindEntry.mapsTo(
    _d,
    'FinanceBudgets',
    kKindIntent,
    kindVersion: 2,
    note: 'kinds v2 (L2-047): held until the handover',
    carries: {
      'ownerRef': 'ownerRef',
      'id': 'id',
      'category': 'category',
      'monthlyLimit': 'monthlyLimit',
      'currency': 'currency',
      'createdAt': 'recordedAt',
      'updatedAt': 'updatedAt',
      'deletedAt': 'deletedAt',
    },
  ),
  LegacyKindEntry.mapsTo(
    _d,
    'FinanceGoals',
    kKindIntent,
    kindVersion: 2,
    note: 'kinds v2 (L2-047): held until the handover',
    carries: {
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
  ),
  LegacyKindEntry.mapsTo(
    _d,
    'Subscriptions',
    kKindIntent,
    kindVersion: 2,
    note: 'kinds v2 (L2-047): held until the handover',
    carries: {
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
  ),
  LegacyKindEntry.mapsTo(
    _d,
    'PhysicalAssets',
    kKindAsset,
    kindVersion: 2,
    sets: {'assetClass': 'physical'},
    note: 'kinds v2 (L2-047): held until the handover',
    carries: {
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
  ),
  LegacyKindEntry.mapsChild(
    _d,
    'AssetMaintenanceRecords',
    kKindEvent,
    kindVersion: 2,
    parent: 'PhysicalAssets',
    note: 'kinds v2 (L2-047): held until the handover',
    carries: {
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
  ),
  LegacyKindEntry.mapsChild(
    _d,
    'AssetReminders',
    kKindIntent,
    kindVersion: 2,
    parent: 'PhysicalAssets',
    note: 'kinds v2 (L2-047): held until the handover',
    carries: {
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
  ),
  LegacyKindEntry.protect(
    _d,
    'LifeProfiles',
    'identity text is a setting; a memory only by the person\'s choice',
    _device,
  ),
  LegacyKindEntry.mapsTo(
    _d,
    'LongTermGoals',
    kKindIntent,
    kindVersion: 2,
    note: 'kinds v2 (L2-047): held until the handover',
    carries: {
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
  ),
  LegacyKindEntry.mapsChild(
    _d,
    'GoalProgressLogs',
    kKindMeasurement,
    kindVersion: 2,
    parent: 'LongTermGoals',
    note: 'kinds v2 (L2-047): held until the handover',
    carries: {
      'id': 'id',
      'date': 'localDay',
      'goalId': 'goalId',
      'progressPercent': 'progressPercent',
      'createdAt': 'recordedAt',
      'updatedAt': 'updatedAt',
      'deletedAt': 'deletedAt',
    },
  ),
  LegacyKindEntry.protect(
    _d,
    'DailyAlignmentLogs',
    'own score next to a computed one in one row',
  ),
  LegacyKindEntry.mapsTo(
    _d,
    'Routines',
    kKindIntent,
    kindVersion: 2,
    note: 'kinds v2 (L2-047): held until the handover',
    carries: {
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
  ),
  LegacyKindEntry.mapsChild(
    _d,
    'RoutineLogs',
    kKindEvent,
    kindVersion: 2,
    parent: 'Routines',
    note: 'kinds v2 (L2-047): held until the handover',
    carries: {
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
  ),
  LegacyKindEntry.protect(_d, 'Programs', _template, _device),
  LegacyKindEntry.protect(_d, 'ProgramDays', _template, _device),
  LegacyKindEntry.mapsTo(
    _d,
    'ProgramEnrollments',
    kKindIntent,
    kindVersion: 2,
    note: 'kinds v2 (L2-047): held until the handover',
    carries: {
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
  ),
  LegacyKindEntry.protect(_d, 'DailyEntries', _mixed),
  LegacyKindEntry.protect(
    _d,
    'LegacyWeeklySummaries',
    'old scores without a source hash; sources may be gone',
    _device,
  ),
  LegacyKindEntry.protect(
    _d,
    'LegacyMonthlySummaries',
    'old scores without a source hash; sources may be gone',
    _device,
  ),
  LegacyKindEntry.protect(_d, 'DailyStatus', _mixed, _device),
  LegacyKindEntry.exempt(_d, 'WeeklySummaries', '$_cache (source hash)'),
  LegacyKindEntry.exempt(_d, 'MonthlySummaries', '$_cache (source hash)'),
  LegacyKindEntry.exempt(_d, 'AlignmentDays', '$_cache (source hash)'),
  LegacyKindEntry.protect(
    _d,
    'CaptureCandidates',
    'inference has no field for amount, unit, date, source, edit history',
  ),
  LegacyKindEntry.protect(
    _d,
    'PendingCaptureDrafts',
    'inference has no field for draft text, amount, unit, day, position',
  ),
  LegacyKindEntry.exempt(_d, 'WriteJournals', _journal, _column),
  LegacyKindEntry.exempt(_d, 'WriteJournalSteps', _journal, _device),
  LegacyKindEntry.exempt(_d, 'Records', _newStore, _column),
  LegacyKindEntry.exemptChild(
    _d,
    'RecordOutbox',
    'local sync queue of the new store; its records are in Records',
    parent: 'Records',
  ),
  LegacyKindEntry.exempt(_d, 'LegacyHolds', _newStore, _column),
  LegacyKindEntry.exempt(
    _d,
    'LegacyCopyRuns',
    'progress of the copy (schema 28): counts and digests, no content',
    _column,
  ),

  // ---- Drift: BrainDatabase ----
  LegacyKindEntry.split(
    _d,
    'Cells',
    'each cell family decides; cells carry an owner stamp',
    partStore: _b,
    parts: ['event', 'measurement', 'entity', 'concept', 'goal', 'inference'],
    owner: _stamp,
  ),
  LegacyKindEntry.protectChild(
    _d,
    'Edges',
    'no owner stamp: owner of both end cells; differ or unstamped = unclaimed',
    parent: 'Cells',
  ),
  LegacyKindEntry.exemptChild(
    _d,
    'Vectors',
    'embedding cache; recomputed',
    parent: 'Cells',
  ),

  // ---- Brain: Cells.family (columns domain, kind, label, dataJson,
  // provenance, confidence; no kind carries them all) ----
  LegacyKindEntry.protect(
    _b,
    'event',
    'event has no field for domain, dataJson, provenance, confidence',
  ),
  LegacyKindEntry.protect(
    _b,
    'measurement',
    'measurement has no field for domain, label, provenance, confidence',
  ),
  LegacyKindEntry.protect(
    _b,
    'entity',
    'vehicle, stock, illness, allergy, medicine, account mixed',
  ),
  LegacyKindEntry.protect(
    _b,
    'concept',
    'mood, label, place mixed; memory or measurement unclear',
  ),
  LegacyKindEntry.protect(
    _b,
    'goal',
    'intent has no field for domain, dataJson, provenance, confidence',
  ),
  LegacyKindEntry.protect(
    _b,
    'inference',
    'cell has no basis ids; inference needs them; dataJson kept whole',
  ),

  // ---- Hive boxes ----
  LegacyKindEntry.protect(
    _x,
    'ai_feedback',
    'the person\'s feedback on answers',
  ),
  LegacyKindEntry.split(
    _x,
    'app_meta',
    'device markers next to per-scope slices and old personal values',
    partStore: _x,
    parts: [
      'app_meta#scopes.entitlement',
      'app_meta#scopes.syncResurrectionHeld',
      'app_meta#scopes.syncResyncBackup',
      'app_meta#scopes.todayFocusAreas',
      'app_meta#scopes.userProfile',
      'app_meta#scopes.sync_state',
      'app_meta#userProfile',
      'app_meta#premium',
      'app_meta#medicalDisclaimerAccepted',
      'app_meta#ageDeclaration',
      'app_meta#consents',
      'app_meta#personal_legacy',
      'app_meta#device_marks',
      'app_meta#test_identity',
      'app_meta#scopes.other',
      'app_meta#other',
    ],
    owner: _device,
  ),
  LegacyKindEntry.protect(
    _x,
    'app_meta#consents',
    'a consent decision, kept as proof; $_deviceHeld',
    _device,
  ),
  LegacyKindEntry.protect(
    _x,
    'app_meta#personal_legacy',
    'personal meta keys not yet moved out of app_meta; $_deviceHeld',
    _device,
  ),
  LegacyKindEntry.protect(
    _x,
    'app_meta#scopes.other',
    'any other key of a scope slice; doubt, kept as found',
    _slice,
  ),
  LegacyKindEntry.protect(
    _x,
    'app_meta#other',
    'any other top-level key; doubt, $_deviceHeld',
    _device,
  ),
  LegacyKindEntry.protect(
    _x,
    'app_meta#scopes.entitlement',
    'purchase state of the account; doubt',
    _slice,
  ),
  LegacyKindEntry.protect(
    _x,
    'app_meta#scopes.syncResurrectionHeld',
    'records held back from sync (kResurrectionHeldMetaKey)',
    _slice,
  ),
  LegacyKindEntry.protect(
    _x,
    'app_meta#scopes.syncResyncBackup',
    'old copies of records waiting for a new sync',
    _slice,
  ),
  LegacyKindEntry.protect(
    _x,
    'app_meta#scopes.todayFocusAreas',
    'old chosen focus areas; a setting',
    _slice,
  ),
  LegacyKindEntry.protect(_x, 'app_meta#scopes.userProfile', _profile, _slice),
  LegacyKindEntry.protect(
    _x,
    'app_meta#scopes.sync_state',
    'sync and backup state and choices of the account (legacyBackupKeep, '
        'syncLogs, lastBackupPath); doubt',
    _slice,
  ),
  LegacyKindEntry.protect(
    _x,
    'app_meta#userProfile',
    'old top-level profile; $_deviceHeld',
    _device,
  ),
  LegacyKindEntry.protect(
    _x,
    'app_meta#premium',
    'old isPremium, subscriptionTier, premium*; $_deviceHeld',
    _device,
  ),
  LegacyKindEntry.protect(
    _x,
    'app_meta#medicalDisclaimerAccepted',
    'a declaration of the person; $_deviceHeld',
    _device,
  ),
  LegacyKindEntry.protect(
    _x,
    'app_meta#ageDeclaration',
    'a declaration of the person; $_deviceHeld',
    _device,
  ),
  LegacyKindEntry.protect(
    _x,
    'app_meta#test_identity',
    'sign-in name of a test build; the restore counts it as the person\'s; '
        'doubt, $_deviceHeld',
    _device,
  ),
  LegacyKindEntry.exempt(
    _x,
    'app_meta#device_marks',
    'versions, appearance, onboarding, claim and adoption marks',
    _device,
  ),
  LegacyKindEntry.split(
    _x,
    'app_meta_personal',
    'each key has an entry',
    partStore: _s,
    parts: _personalMetaParts,
  ),
  LegacyKindEntry.protect(
    _x,
    'ai_memory_facts',
    'memory has no field for category, confidence, sensitive, sources',
  ),
  LegacyKindEntry.exempt(_x, 'ai_summary_cache', _cache),
  LegacyKindEntry.exempt(
    _x,
    'app_health_logs',
    'app error codes, no content',
    _device,
  ),
  LegacyKindEntry.protect(_x, 'bloodwork_entries', _freeMap),
  LegacyKindEntry.protect(
    _x,
    'brain_hidden_insights',
    'the person\'s choice to hide insights (also smartq|<scope>|... keys)',
    _pipe,
  ),
  LegacyKindEntry.protect(
    _x,
    'conflict_audits',
    'sync conflict log may hold earlier values',
  ),
  LegacyKindEntry.protect(_x, 'daily_log_entries', _freeMap),
  LegacyKindEntry.protect(_x, 'daily_summaries', 'boxes of DailySummary'),
  LegacyKindEntry.protect(
    _x,
    'education_daily_completion',
    'day progress whose sources may be gone',
  ),
  LegacyKindEntry.protect(
    _x,
    'education_daily_progress',
    'day progress whose sources may be gone',
  ),
  LegacyKindEntry.protect(_x, 'education_plans', _freeMap),
  LegacyKindEntry.protect(_x, 'education_routine_templates', _template),
  LegacyKindEntry.protect(
    _x,
    'education_settings',
    'per-account key settings: study preferences; no kind holds them',
  ),
  LegacyKindEntry.protect(_x, 'education_task_entities', _freeMap),
  LegacyKindEntry.protect(_x, 'education_tasks', _freeMap),
  LegacyKindEntry.protect(_x, 'education_trackers', _freeMap),
  LegacyKindEntry.protect(
    _x,
    'finance_bridge_journal',
    'finance bridge log may hold amounts',
    _column,
  ),
  LegacyKindEntry.protect(
    _x,
    'finance_daily_entries',
    '$_freeMap; converters exist (L2-045 decides)',
    _column,
  ),
  LegacyKindEntry.protect(_x, 'finance_portfolio_assets', _freeMap, _column),
  LegacyKindEntry.protect(
    _x,
    'finance_portfolio_snapshots',
    'same as PortfolioSnapshots (o:<owner>|<day> key and owner stamp)',
    LegacyOwnerSource.ownerKeyAndStamp,
  ),
  LegacyKindEntry.protect(
    _x,
    'finance_prefs',
    '$_plan (o:<owner>|<key> key)',
    _keyOwner,
  ),
  LegacyKindEntry.protect(
    _x,
    'finance_rules',
    'the person\'s own rules',
    _column,
  ),
  LegacyKindEntry.protect(
    _x,
    'health_baselines_rolling',
    'raw biometric history of the person, not only a cache',
  ),
  LegacyKindEntry.protect(_x, 'health_daily_entries', _freeMap),
  LegacyKindEntry.protect(
    _x,
    'health_inventory',
    'medicine stock or plan cannot be told apart',
  ),
  LegacyKindEntry.split(
    _x,
    'health_v2_cache',
    'per-owner box of health records (HealthRecordsStore); key families',
    partStore: _x,
    parts: [
      'health_v2_cache#workouts_list',
      'health_v2_cache#cardio_list',
      'health_v2_cache#nutrition_list',
      'health_v2_cache#bloodTests_list',
      'health_v2_cache#medDocs_list',
      'health_v2_cache#medications_list',
      'health_v2_cache#bodyMeasure_list',
      'health_v2_cache#mood_list',
      'health_v2_cache#snapshots_list',
      'health_v2_cache#bio_list_<metric>',
      'health_v2_cache#routine_<y>_<m>_<d>',
      'health_v2_cache#meds_<y>_<m>_<d>',
      'health_v2_cache#fitness_<y>_<m>_<d>',
      'health_v2_cache#pss10_list',
      'health_v2_cache#health_meds_management',
      'health_v2_cache#health_nutrition_plans',
      'health_v2_cache#health_routines',
      'health_v2_cache#health_training_programs',
      'health_v2_cache#other',
    ],
  ),
  LegacyKindEntry.protect(
    _x,
    'health_v2_cache#other',
    'any other key of the health box; doubt, kept as found',
  ),
  LegacyKindEntry.protect(
    _x,
    'health_v2_cache#workouts_list',
    'workout records with sets; no kind fits',
  ),
  LegacyKindEntry.protect(
    _x,
    'health_v2_cache#cardio_list',
    'cardio records with distance and pace; no kind fits',
  ),
  LegacyKindEntry.protect(
    _x,
    'health_v2_cache#nutrition_list',
    'meal records with nutrients; no kind fits',
  ),
  LegacyKindEntry.protect(
    _x,
    'health_v2_cache#bloodTests_list',
    'lab results with several values; no kind fits',
  ),
  LegacyKindEntry.protect(
    _x,
    'health_v2_cache#medDocs_list',
    'medical documents of the person',
  ),
  LegacyKindEntry.protect(
    _x,
    'health_v2_cache#medications_list',
    'medicines of the person; plan or intake unclear',
  ),
  LegacyKindEntry.protect(
    _x,
    'health_v2_cache#bodyMeasure_list',
    'body measurements with several values per row',
  ),
  LegacyKindEntry.protect(
    _x,
    'health_v2_cache#mood_list',
    'mood records with notes; no kind fits',
  ),
  LegacyKindEntry.protect(
    _x,
    'health_v2_cache#snapshots_list',
    'health snapshots whose sources may be gone',
  ),
  LegacyKindEntry.protect(
    _x,
    'health_v2_cache#bio_list_<metric>',
    'biometric readings per metric; unit and source fields vary',
  ),
  LegacyKindEntry.protect(
    _x,
    'health_v2_cache#routine_<y>_<m>_<d>',
    'day record of the health routine',
  ),
  LegacyKindEntry.protect(
    _x,
    'health_v2_cache#meds_<y>_<m>_<d>',
    'day medicine schedule; taken or not unclear',
  ),
  LegacyKindEntry.protect(
    _x,
    'health_v2_cache#fitness_<y>_<m>_<d>',
    'day fitness record of the person',
  ),
  LegacyKindEntry.protect(
    _x,
    'health_v2_cache#pss10_list',
    'stress questionnaire answers (PSS-10)',
  ),
  LegacyKindEntry.protect(_x, 'health_v2_cache#health_meds_management', _plan),
  LegacyKindEntry.protect(_x, 'health_v2_cache#health_nutrition_plans', _plan),
  LegacyKindEntry.protect(_x, 'health_v2_cache#health_routines', _plan),
  LegacyKindEntry.protect(
    _x,
    'health_v2_cache#health_training_programs',
    _plan,
  ),
  LegacyKindEntry.protect(
    _x,
    'l3_capture_events',
    'parse quality counts of the person\'s captures; no kind fits',
  ),
  LegacyKindEntry.protect(_x, 'nutrition_meal_entries', _freeMap),
  LegacyKindEntry.protect(_x, 'nutrition_daily_goals', _freeMap),
  LegacyKindEntry.protect(_x, 'life_habit_logs', _freeMap),
  LegacyKindEntry.protect(_x, 'life_habits', _freeMap),
  LegacyKindEntry.protect(
    _x,
    'lifecenter_alignment_snapshots',
    'own and computed scores together',
  ),
  LegacyKindEntry.protect(_x, 'lifecenter_entries', _mixed),
  LegacyKindEntry.split(
    _x,
    'lifeos',
    'main box: journal and people cards; each key family has an entry',
    partStore: _x,
    parts: ['lifeos#journal_entries', 'lifeos#people_cards_v1', 'lifeos#other'],
  ),
  LegacyKindEntry.protect(
    _x,
    'lifeos#other',
    'any other key of the main box; doubt, kept as found',
  ),
  LegacyKindEntry.protect(
    _x,
    'lifeos#journal_entries',
    'journal text of the person (<scope>::journal_entries; bare = unclaimed)',
  ),
  LegacyKindEntry.protect(
    _x,
    'lifeos#people_cards_v1',
    'people cards under one bare key; $_deviceHeld',
    _device,
  ),
  LegacyKindEntry.protect(
    _x,
    'lifeos_categories',
    'trackers: the person\'s own grouping, target, unit, scale; no kind',
  ),
  LegacyKindEntry.protect(
    _x,
    'lifeos_category_entries',
    'tracker entries: measurement has no field for bool, text, note, meta',
  ),
  LegacyKindEntry.protect(
    _x,
    'lifeos_category_plans',
    'tracker plans; intent holds only title and status',
  ),
  LegacyKindEntry.protect(_x, 'lifeos_daily', 'old day box; content mixed'),
  LegacyKindEntry.protect(_x, 'lifeos_lifestyle', _freeMap),
  LegacyKindEntry.exempt(
    _x,
    'lifeos_tombstones',
    'deletion marks; the copy reads them to skip deleted records',
  ),
  LegacyKindEntry.protect(
    _x,
    'onboarding_flags',
    'answers of the person during setup may be in it; doubt',
  ),
  LegacyKindEntry.protect(_x, 'quarterly_plans', _freeMap),
  LegacyKindEntry.exempt(_x, 'restore_intent_v1', _marker, _device),
  LegacyKindEntry.protect(
    _x,
    'resync_backups',
    'copies of records waiting for a new sync',
  ),
  LegacyKindEntry.split(
    _x,
    'secure_settings',
    'device-wide box; each key has an entry',
    partStore: _s,
    parts: _secureSettingsParts,
    owner: _device,
  ),
  LegacyKindEntry.protect(
    _x,
    'streak_day_statuses',
    'day marks may hold the person\'s own pauses',
  ),
  LegacyKindEntry.protect(
    _x,
    'streak_user_status',
    'the person\'s own rest or sick status',
  ),
  LegacyKindEntry.protect(_x, 'today_focus', 'chosen focus areas; a setting'),
  LegacyKindEntry.protect(_x, 'user_identity', _profile),
  LegacyKindEntry.protect(_x, 'user_profile', _profile),
  LegacyKindEntry.protect(_x, 'vehicles_data', _freeMap),
  LegacyKindEntry.protect(
    _x,
    'weekly_insights',
    'insights shown to the person; sources may be gone',
  ),
  LegacyKindEntry.exempt(_x, 'box_cipher_registry', _marker, _device),
  LegacyKindEntry.exempt(_x, 'hive_encryption_migration', _marker, _device),
  LegacyKindEntry.protect(
    _x,
    'lifeos_events',
    'earlier versions wrote JSON records here; kept as found',
  ),
  LegacyKindEntry.protect(
    _x,
    'lifeos_snapshots',
    'earlier versions wrote JSON records here; kept as found',
  ),

  // ---- Settings keys: personal meta box (PersonalMetaBox.keys) ----
  LegacyKindEntry.protect(
    _s,
    'reminders',
    'the person\'s reminders and texts',
    _scope,
  ),
  LegacyKindEntry.protect(_s, 'permaScores', 'questionnaire answers', _scope),
  LegacyKindEntry.protect(
    _s,
    'swlsAssessments',
    'questionnaire answers',
    _scope,
  ),
  LegacyKindEntry.protect(_s, 'okrCycles', _plan, _scope),
  LegacyKindEntry.protect(_s, 'okrObjectives', _plan, _scope),
  LegacyKindEntry.protect(_s, 'okrKeyResults', _plan, _scope),
  LegacyKindEntry.protect(_s, 'okrHealthChecks', _plan, _scope),
  LegacyKindEntry.protect(_s, 'okrMetricLinks', _plan, _scope),
  LegacyKindEntry.protect(
    _s,
    'habitLogs',
    'habit log inside a setting',
    _scope,
  ),
  LegacyKindEntry.protect(_s, 'habitStacks', _plan, _scope),
  LegacyKindEntry.exempt(
    _s,
    'providerCredentialDenied',
    'which provider refused; no content of a person',
  ),
  LegacyKindEntry.exempt(
    _s,
    'providerCredentialAccountBinding',
    'binding of a credential to the device account; re-created',
  ),
  LegacyKindEntry.protect(_s, 'hydrationGoalMl', _plan, _scope),
  LegacyKindEntry.protect(_s, 'hydrationReminderMin', _plan, _scope),
  LegacyKindEntry.protect(
    _s,
    'lastHealthSyncTime',
    'time of the person\'s own health sync; doubt',
    _scope,
  ),
  LegacyKindEntry.exempt(_s, 'reviewActiveDays', _counter),
  LegacyKindEntry.exempt(_s, 'reviewLastPromptAt', _counter),
  LegacyKindEntry.exempt(_s, 'reviewPromptCount', _counter),
  LegacyKindEntry.protect(
    _s,
    'gemmaDownloadConsentV1',
    'a consent decision, kept as proof; $_deviceHeld',
  ),
  LegacyKindEntry.exempt(_s, 'debugPremiumOverride', 'developer hook'),
  LegacyKindEntry.protect(
    _s,
    'app_meta_personal#other',
    '$_otherKey $_deviceHeld',
  ),

  // ---- Settings keys: secure storage, secure settings box, preferences ----
  LegacyKindEntry.exempt(_s, '__failure_journal_probe__', _marker),
  LegacyKindEntry.exempt(_s, 'app_lock.enabled', 'device lock switch'),
  LegacyKindEntry.exempt(
    _s,
    'capture_erase_v1::<scope>::<id>',
    'state of a running capture erase (no value of the capture); stays in place',
    _infix,
  ),
  LegacyKindEntry.protect(
    _s,
    'chat_pending_notes_v1',
    'pending chat notes (<base>::<scope>; bare key = unclaimed)',
    _suffix,
  ),
  LegacyKindEntry.exempt(
    _s,
    'consent.pending_withdrawal.v1',
    'state of a running privacy job; stays in place',
  ),
  LegacyKindEntry.exempt(
    _s,
    'consent.purge_pending.v1',
    'state of a running privacy job; stays in place',
  ),
  LegacyKindEntry.protect(
    _s,
    'consent.records.v1',
    'consent history, kept as proof; $_deviceHeld',
  ),
  LegacyKindEntry.protect(
    _s,
    'consent.records.v1.unreadable',
    'unreadable consent history, kept as found; $_deviceHeld',
  ),
  LegacyKindEntry.exempt(_s, 'consent.server_synced.v1', _marker),
  LegacyKindEntry.protect(
    _s,
    'gratitude_<day>_l<n>',
    'gratitude lines (secure storage, old preferences); $_deviceHeld',
  ),
  LegacyKindEntry.exempt(_s, 'health_connected', 'device health link switch'),
  LegacyKindEntry.exempt(_s, 'integrity_last_failure_time', _counter),
  LegacyKindEntry.exempt(_s, 'integrity_last_failure_type', _counter),
  LegacyKindEntry.exempt(_s, 'integrity_retry_count', _counter),
  LegacyKindEntry.exempt(_s, 'integrity_stuck_starts', _counter),
  LegacyKindEntry.exempt(_s, 'leftover_source_proven', _marker),
  LegacyKindEntry.exempt(_s, 'lifeos_db_active_key_id', _secret),
  LegacyKindEntry.exempt(_s, 'lifeos_db_key_<id>', _secret),
  LegacyKindEntry.exempt(_s, 'lifeos_device_id', _marker),
  LegacyKindEntry.exempt(_s, 'lifeos_entitlement_check', _marker),
  LegacyKindEntry.exempt(_s, 'lifeos_hive_encryption_key', _secret),
  LegacyKindEntry.exempt(_s, 'lifeos_set_aside_erase_pending', _marker),
  LegacyKindEntry.exempt(_s, 'lifeos_temp_erase_before_ms', _marker),
  LegacyKindEntry.exempt(_s, 'lifeos.provider_credential.v1.<suffix>', _secret),
  LegacyKindEntry.exempt(
    _s,
    'lifeos.sync_recovery.device_key.v1.<binding>',
    _secret,
  ),
  LegacyKindEntry.protect(
    _s,
    'mcp.tokens.v1',
    'history of the person\'s sharing grants (no secret); $_deviceHeld',
  ),
  LegacyKindEntry.exempt(_s, 'mcp.key.<tokenId>', _secret),
  LegacyKindEntry.protect(
    _s,
    'memory.sensitive.<category>',
    'the person\'s choice to share sensitive memory; $_deviceHeld',
  ),
  LegacyKindEntry.exempt(_s, 'memory_facts.last_purge_at', _counter),
  LegacyKindEntry.exempt(_s, 'mentor.notice.frequency', 'screen preference'),
  LegacyKindEntry.exempt(_s, 'mentor_persona_id', 'screen preference'),
  LegacyKindEntry.exempt(_s, 'receipt.scan.rationale.seen', _marker),
  LegacyKindEntry.exempt(_s, 'reminder_texts_version', _marker),
  LegacyKindEntry.exempt(_s, 'streak.enabled', 'feature switch'),
  LegacyKindEntry.protect(
    _s,
    'streak.pausedRanges',
    'the person\'s own pauses of the streak; $_deviceHeld',
  ),
  LegacyKindEntry.protect(
    _s,
    'streak.pausedSince',
    'the person\'s own pause of the streak; $_deviceHeld',
  ),
  LegacyKindEntry.exempt(_s, 'supabase.auth.token', _secret),
  LegacyKindEntry.exempt(_s, 'supabase.auth.token-code-verifier', _secret),
  LegacyKindEntry.exempt(_s, 'sb-<ref>-auth-token', _secret),
  LegacyKindEntry.protect(
    _s,
    'on_device_llm_opt_in',
    'a consent decision (old key), kept as proof; $_deviceHeld',
  ),
  LegacyKindEntry.protect(
    _s,
    'user.persona',
    'the person\'s chosen persona (old key); $_deviceHeld',
  ),
  LegacyKindEntry.protect(
    _s,
    'user.persona.<part>',
    'parts of the chosen persona (old keys); $_deviceHeld',
  ),
  LegacyKindEntry.protect(_s, 'preferences#other', '$_otherKey $_deviceHeld'),
  LegacyKindEntry.protect(
    _s,
    'secure_storage#other',
    '$_otherKey $_deviceHeld',
  ),
  LegacyKindEntry.protect(
    _s,
    'secure_settings#other',
    '$_otherKey $_deviceHeld',
  ),
  LegacyKindEntry.protect(
    _s,
    kLegacySecretLikeKey,
    'unknown preference or secure storage key whose name says secret: held '
    'by its name; the value stays sealed in place, never copied, shown, '
    'exported or logged',
  ),
  LegacyKindEntry.exempt(
    _s,
    'integrity_wipe_state',
    'state of a running wipe; stays in place',
  ),
  LegacyKindEntry.exempt(
    _s,
    'lifeos_sync_key_active_version_<account>',
    _secret,
  ),
  LegacyKindEntry.exempt(_s, 'lifeos_sync_key_v<n>_<account>', _secret),
];

/// Entry for (store, name); null when there is none.
LegacyKindEntry? lookupLegacyKind(LegacyStore store, String name) {
  for (final e in kLegacyKindMap) {
    if (e.store == store && e.name == name) return e;
  }
  return null;
}
