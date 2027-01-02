/// Keys inside the old `app_meta` map and the settings areas, resolved to
/// the entries of `legacy_kind_map.dart` (L2-037). Pure; opens no store.
library;

import 'package:lifeos/domain/migration/legacy_kind_map.dart';

/// Catch-all key: every key of the box or slice that no other part names.
const String kLegacyOtherKeys = '*';

/// Keys of the `app_meta.meta` map each part covers: top-level keys, or the
/// keys inside one scope slice for `app_meta#scopes.*`. Bound to the code by
/// `legacy_kind_map_test.dart` (every key written there is named here, and
/// every key named here is in the code). The `#other` parts take what is
/// left, so the copy never drops an unnamed key.
const Map<String, List<String>> kLegacyPartKeys = {
  'app_meta#scopes.entitlement': ['entitlement'],
  'app_meta#scopes.syncResurrectionHeld': ['syncResurrectionHeld'],
  'app_meta#scopes.syncResyncBackup': ['syncResyncBackup'],
  'app_meta#scopes.todayFocusAreas': ['todayFocusAreas'],
  'app_meta#scopes.userProfile': ['userProfile'],
  'app_meta#scopes.sync_state': [
    'syncEnabled',
    'syncStatus',
    'syncLogs',
    'lastSyncError',
    'lastSyncAtEpochMs',
    'syncQuotaBlockedAtEpochMs',
    'syncServicePausedAtEpochMs',
    'encryptedSyncEnabled',
    'encryptedPullAfter',
    'encryptedPullRefused',
    'syncSendQueue',
    'syncRunAtEpochMs',
    'syncSeenChange',
    'syncSentVersions',
    'syncOldCopiesTimed',
    'syncPullRefusals',
    'trackerErasurePending',
    'trackerErasureReadPlace',
    'lastBackupPath',
    'lastBackupAtEpochMs',
    'legacyBackupKeep',
    'uncategorizedCategoryId',
  ],
  'app_meta#scopes.other': [kLegacyOtherKeys],
  'app_meta#userProfile': ['userProfile'],
  'app_meta#premium': [
    'isPremium',
    'subscriptionTier',
    'premiumVerified',
    'premiumUnverifiedSince',
    'premiumTransactionId',
    'premiumExpiresAt',
  ],
  'app_meta#medicalDisclaimerAccepted': ['medicalDisclaimerAccepted'],
  'app_meta#test_identity': ['e2eAuthUser'],
  'app_meta#ageDeclaration': ['ageDeclaration'],
  'app_meta#consents': ['crashReportingEnabled'],
  'app_meta#personal_legacy': [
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
    'story_origins',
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
    'source_status',
    'story_bubbles_closed',
    'story_ask_first',
    'assistant_save_allowed',
    'assistant_memory_allowed',
    'weekly_goals',
    'experiments',
    'import_undo',
    'correction_rules',
    // L2-190: kişinin dış anlam hizmetine ayrı izni.
    'meaning_consent',
    // L2-102: kişinin sabah ve akşam ritüeli günleri ve kapatma seçimi.
    'ritual_days',
    'own_marks',
    'nutrition_targets',
    'sick_day_answer',
  ],
  'app_meta#device_marks': [
    'schemaVersion',
    'lastMigrationAt',
    'lastSelfCheckAt',
    'lastSelfCheckSummary',
    'reduceMotion',
    'reduceGlass',
    'appearanceTheme',
    'uiLocaleTag',
    'onboardingCompleted',
    'onboardingExitMode',
    'diagnosticsVerbosity',
    'diagnosticsEnabled',
    'deviceId',
    'entitlementScopeAdopted',
    'entitlementAdoptedBy',
    'guestDataClaim',
    'guestDataClaimedAt',
    'accountSeenBehindLock',
    'brainLegacyClaim',
    'memoryLegacyClaim',
    'journalScopeAdopted',
    'journalAdoptedBy',
    'healthEntriesScopeAdopted',
    'healthEntriesAdoptedBy',
    'profileStreakScopeAdopted',
    'profileStreakAdoptedBy',
  ],
  'app_meta#other': [kLegacyOtherKeys],
};

/// Keys a part covers: [kLegacyPartKeys], else the name after `#` (one key
/// family of a box: `health_v2_cache#mood_list`, `lifeos#other` = `*`).
List<String> legacyPartKeys(String part) {
  final listed = kLegacyPartKeys[part];
  if (listed != null) return listed;
  final family = part.substring(part.indexOf('#') + 1);
  return [family == 'other' ? kLegacyOtherKeys : family];
}

/// Top-level `app_meta` key that holds the per-scope slices. It has no part
/// of its own: the copy reads it slice by slice ([legacyAppMetaPart] with
/// `inSlice`), and no exempt part may name it.
const String kLegacySliceContainer = 'scopes';

/// Part that holds the whole value of [kLegacySliceContainer] when it is not
/// a map (damaged or an older form): `app_meta#other`; null for a map, which
/// is read slice by slice. A slice that is not a map is held whole in
/// `app_meta#scopes.other`.
String? legacyAppMetaContainerPart(Object? scopes) =>
    scopes is Map ? null : 'app_meta#other';

/// Part of `app_meta` that holds the top-level [key], or the slice [key] when
/// [inSlice]; the `#other` part of the level for a key no part names. Throws
/// for [kLegacySliceContainer] at top level: it is read slice by slice.
String legacyAppMetaPart(String key, {bool inSlice = false}) {
  if (!inSlice && key == kLegacySliceContainer) {
    throw ArgumentError.value(key, 'key', 'read slice by slice');
  }
  for (final p in lookupLegacyKind(LegacyStore.box, 'app_meta')!.parts) {
    if (p.startsWith('app_meta#scopes.') != inSlice) continue;
    if (legacyPartKeys(p).contains(key)) return p;
  }
  return inSlice ? 'app_meta#scopes.other' : 'app_meta#other';
}

/// Where a settings key lives.
enum LegacySettingsArea {
  preferences,
  secureStorage,
  secureSettings,
  personalMeta,
}

/// Catch-all entry of each settings area: every key no other entry names.
const Map<LegacySettingsArea, String> kLegacySettingsCatchAll = {
  LegacySettingsArea.preferences: 'preferences#other',
  LegacySettingsArea.secureStorage: 'secure_storage#other',
  LegacySettingsArea.secureSettings: 'secure_settings#other',
  LegacySettingsArea.personalMeta: 'app_meta_personal#other',
};

final RegExp _secretLikeName = RegExp(
  r'token|secret|password|passphrase|credential|verifier|private.?key|'
  r'api.?key|encryption.?key',
  caseSensitive: false,
);

/// Setting entries that name keys (no catch-all), each with the pattern of
/// the keys it covers: `<…>` stands for one or more characters; a
/// [LegacyOwnerSource.scopeSuffix] entry also covers `<name>::<scope>`.
final List<(LegacyKindEntry, RegExp)> _namedSettings = [
  for (final e in kLegacyKindMap)
    if (e.store == LegacyStore.setting &&
        e.name != kLegacySecretLikeKey &&
        !kLegacySettingsCatchAll.containsValue(e.name))
      (
        e,
        RegExp(
          '^${e.name.split(RegExp('<[^>]+>')).map(RegExp.escape).join('.+')}'
          '${e.ownerSource == LegacyOwnerSource.scopeSuffix ? '(::.+)?' : ''}'
          r'$',
        ),
      ),
];

/// Entry of one concrete settings [key] of [area]. Never null, so no key is
/// without an entry: the entry that names it (exactly or by its pattern; in
/// the personal meta box also as `<scope>::<key>` of its own scope-keyed
/// keys), else, in preferences and secure storage only,
/// [kLegacySecretLikeKey] when its name says secret (held by name, the value
/// never copied), else the catch-all of the area (protected, held
/// unclaimed).
LegacyKindEntry legacySettingEntry(LegacySettingsArea area, String key) {
  for (final (e, _) in _namedSettings) {
    if (e.name == key) return e;
  }
  for (final (e, re) in _namedSettings) {
    if (re.hasMatch(key)) return e;
  }
  final cut = key.indexOf('::');
  if (area == LegacySettingsArea.personalMeta && cut > 0) {
    final rest = key.substring(cut + 2);
    final own = lookupLegacyKind(LegacyStore.box, 'app_meta_personal')!.parts;
    for (final (e, _) in _namedSettings) {
      if (e.name == rest &&
          own.contains(rest) &&
          e.ownerSource == LegacyOwnerSource.scopeKey) {
        return e;
      }
    }
  }
  final secretArea =
      area == LegacySettingsArea.preferences ||
      area == LegacySettingsArea.secureStorage;
  final name = secretArea && _secretLikeName.hasMatch(key)
      ? kLegacySecretLikeKey
      : kLegacySettingsCatchAll[area]!;
  return lookupLegacyKind(LegacyStore.setting, name)!;
}
