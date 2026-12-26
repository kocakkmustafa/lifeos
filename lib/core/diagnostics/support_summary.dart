import 'dart:convert';

enum SupportOsFamily {
  android,
  ios,
  macos,
  windows,
  linux,
  fuchsia,
  web,
  unknown,
}

enum SupportSyncStatus {
  disabled('disabled'),
  enabledIdle('enabled_idle'),
  syncing('syncing'),
  success('success'),

  /// Done, except for records that need a newer version of the app (L2-132).
  updateApp('update_app'),
  error('error'),
  unknown('unknown');

  const SupportSyncStatus(this.code);
  final String code;
}

enum SupportSyncErrorCode {
  notCollected('not_collected'),
  syncError('sync_error');

  const SupportSyncErrorCode(this.code);
  final String code;
}

/// Untrusted inputs. Never stringify, spread or serialize these fields directly.
/// The metadata adapter selects five exact keys; the builder validates values.
final class SupportSummaryFields {
  const SupportSummaryFields({
    this.appVersion,
    this.buildNumber,
    this.schemaVersion,
    this.syncEnabled,
    this.syncStatus,
  });

  factory SupportSummaryFields.fromMetadata({
    required Map<String, dynamic>? appMeta,
    required Map<String, dynamic>? scopedMeta,
  }) => SupportSummaryFields(
    appVersion: appMeta?['appVersion'],
    buildNumber: appMeta?['buildNumber'],
    schemaVersion: appMeta?['schemaVersion'],
    syncEnabled: scopedMeta?['syncEnabled'],
    syncStatus: scopedMeta?['syncStatus'],
  );

  final Object? appVersion;
  final Object? buildNumber;
  final Object? schemaVersion;
  final Object? syncEnabled;
  final Object? syncStatus;
}

abstract interface class SupportSummaryMetadataSource {
  SupportSummaryFields read();
}

/// Closed, immutable output. No raw map, error, note, log, ID or path is retained.
final class SupportSummary {
  const SupportSummary._({
    required this.appVersion,
    required this.buildNumber,
    required this.osFamily,
    required this.generatedAtUtc,
    required this.schemaVersion,
    required this.syncStatus,
    required this.syncErrorCode,
  });

  final String? appVersion;
  final String? buildNumber;
  final SupportOsFamily osFamily;
  final DateTime generatedAtUtc;
  final int? schemaVersion;
  final SupportSyncStatus syncStatus;
  final SupportSyncErrorCode syncErrorCode;

  Map<String, Object?> toJsonMap() => {
    'app_version': appVersion,
    'build_number': buildNumber,
    'os_family': osFamily.name,
    'generated_at_utc': generatedAtUtc.toIso8601String(),
    'schema_version': schemaVersion,
    'sync_status': syncStatus.code,
    'sync_error_code': syncErrorCode.code,
  };

  String toJson() => const JsonEncoder.withIndent('  ').convert(toJsonMap());
}

/// Pure allowlist projection. Missing or invalid values stay null/unknown.
/// Sync status is a saved local snapshot, not a live connectivity/health check.
SupportSummary buildSupportSummary({
  required SupportSummaryFields fields,
  required SupportOsFamily osFamily,
  required DateTime generatedAt,
}) {
  final status = _syncStatus(fields.syncEnabled, fields.syncStatus);
  return SupportSummary._(
    appVersion: _appVersion(fields.appVersion),
    buildNumber: _buildNumber(fields.buildNumber),
    osFamily: osFamily,
    generatedAtUtc: generatedAt.toUtc(),
    schemaVersion: _schemaVersion(fields.schemaVersion),
    syncStatus: status,
    // Never read lastSyncError. A recorded "error" only yields this fixed code.
    syncErrorCode: status == SupportSyncStatus.error
        ? SupportSyncErrorCode.syncError
        : SupportSyncErrorCode.notCollected,
  );
}

String? _appVersion(Object? value) {
  if (value is! String || value.length > 11) return null;
  final format = RegExp(
    r'^(0|[1-9][0-9]{0,2})\.(0|[1-9][0-9]{0,2})\.(0|[1-9][0-9]{0,2})$',
  );
  final match = format.firstMatch(value);
  return match != null && match.end == value.length ? value : null;
}

String? _buildNumber(Object? value) {
  if (value is int) {
    return value >= 1 && value <= 999999999 ? value.toString() : null;
  }
  if (value is! String || value.length > 9) return null;
  final match = RegExp(r'^[1-9][0-9]{0,8}$').firstMatch(value);
  return match != null && match.end == value.length ? value : null;
}

int? _schemaVersion(Object? value) =>
    value is int && value >= 0 && value <= 999999 ? value : null;

SupportSyncStatus _syncStatus(Object? enabled, Object? status) {
  if (enabled is! bool) return SupportSyncStatus.unknown;
  if (!enabled) return SupportSyncStatus.disabled;
  if (identical(status, null)) return SupportSyncStatus.enabledIdle;
  // Type-check before equality: arbitrary objects must not run custom == code.
  if (status is! String) return SupportSyncStatus.unknown;
  switch (status) {
    case 'syncing':
      return SupportSyncStatus.syncing;
    case 'success':
      return SupportSyncStatus.success;
    case 'update_app':
      return SupportSyncStatus.updateApp;
    case 'error':
    case 'quota_exceeded':
      return SupportSyncStatus.error;
    default:
      return SupportSyncStatus.unknown;
  }
}
