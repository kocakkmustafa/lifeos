// ignore_for_file: constant_identifier_names
import 'package:lifeos/core/domain/category_models.dart';
import 'package:lifeos/core/health/data_self_check.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/record_write_lock.dart';

class MigrationRunner {
  static const int CURRENT_SCHEMA_VERSION = 4;

  static Future<void> run() => ensureUpToDate();

  static Future<void> ensureUpToDate({void Function()? checkCurrent}) async {
    checkCurrent?.call();
    final storedVersion = HiveService.readSchemaVersion();
    if (storedVersion > CURRENT_SCHEMA_VERSION) {
      await _log(
        'error',
        'schema_version_ahead',
        data: {'stored': storedVersion, 'current': CURRENT_SCHEMA_VERSION},
      );
      return;
    }

    await _log(
      'info',
      'migration_start',
      data: {'stored': storedVersion, 'current': CURRENT_SCHEMA_VERSION},
    );

    final lastStep = storedVersion;
    final steps = _steps;
    for (var next = storedVersion + 1; next <= CURRENT_SCHEMA_VERSION; next++) {
      checkCurrent?.call();
      final step = steps.firstWhere(
        (s) => s.to == next && s.from == next - 1,
        orElse: () => _NoopStep(from: next - 1, to: next),
      );
      final start = DateTime.now();
      try {
        await step.run(checkCurrent: checkCurrent);
        checkCurrent?.call();
        await HiveService.writeSchemaVersion(next);
        checkCurrent?.call();
        await _log(
          'info',
          'migration_step_complete',
          data: {
            'from': step.from,
            'to': step.to,
            'elapsedMs': DateTime.now().difference(start).inMilliseconds,
          },
        );
      } on BackupOperationCancelled {
        rethrow;
      } catch (error) {
        checkCurrent?.call();
        await _log(
          'error',
          'migration_step_failed',
          data: {'from': step.from, 'to': step.to, 'error': error.toString()},
        );
        return;
      }
    }

    checkCurrent?.call();
    final meta = HiveService.readAppMeta() ?? {};
    final lastCheckStr = meta['lastSelfCheckAt'] as String?;
    final lastCheck = lastCheckStr != null
        ? DateTime.tryParse(lastCheckStr)
        : null;
    final needsCheck =
        lastStep != CURRENT_SCHEMA_VERSION ||
        lastCheck == null ||
        DateTime.now().difference(lastCheck).inHours > 24;

    if (needsCheck) {
      final report = await runSelfCheck(checkCurrent: checkCurrent);
      checkCurrent?.call();
      await HiveService.writeAppMeta({
        ...HiveService.readAppMeta() ?? {},
        'schemaVersion': CURRENT_SCHEMA_VERSION,
        'lastMigrationAt': DateTime.now().toIso8601String(),
        'lastSelfCheckAt': DateTime.now().toIso8601String(),
        'lastSelfCheckSummary': report.toJson(),
      });
      checkCurrent?.call();
      await _log(
        'info',
        'self_check_complete',
        data: {
          'summary': report.toHumanString(),
          'issues': report.issues.take(3).toList(),
          'fixes': report.fixesApplied.take(3).toList(),
        },
      );
    } else {
      await HiveService.writeAppMeta({
        ...meta,
        'schemaVersion': CURRENT_SCHEMA_VERSION,
      });
    }

    checkCurrent?.call();
    await _log(
      'info',
      'migration_complete',
      data: {
        'schemaVersion': CURRENT_SCHEMA_VERSION,
        'selfCheckSkipped': !needsCheck,
      },
    );
  }

  static Future<void> _migrationV2({void Function()? checkCurrent}) async {
    checkCurrent?.call();
    final trackers = HiveService.readTrackerRecords();
    final entries = HiveService.readEntryRecords();
    final now = DateTime.now().millisecondsSinceEpoch;

    for (final record in trackers) {
      await _lockedRewrite(
        'trackers',
        record,
        checkCurrent,
        (raw, id) => _isTrackerAlreadyMigrated(raw)
            ? null
            : _v2Tracker(raw, id, now).toMap(),
        HiveService.writeTracker,
      );
    }

    for (final record in entries) {
      await _lockedRewrite(
        'tracker_entries',
        record,
        checkCurrent,
        (raw, id) => _isEntryAlreadyMigrated(raw)
            ? null
            : _v2Entry(raw, id, now).toMap(),
        HiveService.writeTrackerEntry,
      );
    }
  }

  static Tracker _v2Tracker(Map<String, dynamic> raw, String id, int now) {
    return Tracker(
      id: id,
      title: raw['title']?.toString() ?? '',
      icon: raw['icon']?.toString() ?? 'category',
      colorHex: raw['colorHex']?.toString() ?? '#5B8DEF',
      sortOrder: raw['orderIndex'] as int? ?? 0,
      isArchived:
          (raw['isDeleted'] as bool? ?? false) ||
          !(raw['isActive'] as bool? ?? true),
      pinnedRank: null,
      targetValue: null,
      targetDirection: 'atLeast',
      aggregation: 'sum',
      valueType: _mapValueType(raw['valueType']?.toString()),
      unit: raw['unit']?.toString() ?? '',
      scaleMin: null,
      scaleMax: null,
      deviceId: raw['deviceId']?.toString(),
      createdAtEpochMs: raw['createdAtEpochMs'] as int? ?? now,
      updatedAtEpochMs: raw['updatedAtEpochMs'] as int? ?? now,
    );
  }

  static TrackerEntry _v2Entry(Map<String, dynamic> raw, String id, int now) {
    final dateEpochMs = raw['dateEpochMs'] as int? ?? 0;
    final occurredAt = DateTime.fromMillisecondsSinceEpoch(dateEpochMs);
    final entryDate = DateTime(
      occurredAt.year,
      occurredAt.month,
      occurredAt.day,
    );
    return TrackerEntry(
      id: id,
      trackerId: raw['categoryId']?.toString() ?? '',
      occurredAt: occurredAt,
      entryDate: entryDate,
      valueNum: (raw['value'] as num?)?.toDouble(),
      valueBool: null,
      valueText: null,
      note: raw['note'] as String?,
      meta: raw['source'] != null ? {'source': raw['source']} : null,
      createdAtEpochMs: raw['createdAtEpochMs'] as int? ?? now,
      updatedAtEpochMs: raw['updatedAtEpochMs'] as int? ?? now,
      deviceId: raw['deviceId']?.toString(),
      isDeleted: raw['isDeleted'] as bool? ?? false,
    );
  }

  static Future<void> _migrationV3({void Function()? checkCurrent}) async {
    checkCurrent?.call();
    for (final record in HiveService.readTrackerRecords()) {
      await _lockedRewrite(
        'trackers',
        record,
        checkCurrent,
        (raw, id) => raw.containsKey('pinnedRank')
            ? null
            : (Map<String, dynamic>.from(raw)..['pinnedRank'] = null),
        HiveService.writeTracker,
      );
    }
  }

  static Future<void> _migrationV4({void Function()? checkCurrent}) async {
    checkCurrent?.call();
    for (final record in HiveService.readTrackerRecords()) {
      await _lockedRewrite('trackers', record, checkCurrent, (raw, id) {
        final next = Map<String, dynamic>.from(raw);
        if (!next.containsKey('targetValue')) next['targetValue'] = null;
        if (!next.containsKey('targetDirection')) {
          next['targetDirection'] = 'atLeast';
        }
        if (!next.containsKey('aggregation')) next['aggregation'] = 'sum';
        return next;
      }, HiveService.writeTracker);
    }
  }

  /// LIFE-099c2f1 (adlı muafiyet "göç"): kayıt kilidi + hesap denetimi kilit
  /// İÇİNDE, yazımdan hemen önce; geri alma verisi yok.
  ///
  /// LIFE-099c2f2: [snapshot] kilitten ÖNCE okunmuştur ve yalnız ön eleme
  /// içindir (yapacak işi olmayan satır için kilit alınmaz). Belirleyici okuma
  /// kilit İÇİNDE, aynı depolama anahtarıyla yeniden yapılır ve yazılacak
  /// harita [build] ile O okumadan kurulur: beklerken değişen satırın yeni
  /// içeriği korunur; silinen ya da başka kayıtla değişen satır yazılmaz
  /// (diriltme yok). [build] `null` = bu satırda iş yok.
  static Future<void> _lockedRewrite(
    String box,
    ({String storageKey, Map<String, dynamic> value}) snapshot,
    void Function()? checkCurrent,
    Map<String, dynamic>? Function(Map<String, dynamic> raw, String id) build,
    Future<void> Function(String id, Map<String, dynamic> next) write,
  ) async {
    final id = snapshot.value['id']?.toString();
    if (id == null || build(snapshot.value, id) == null) return;
    await RecordWriteLock.run<void>([id], () async {
      checkCurrent?.call();
      final fresh = readRecordByStorageKey(box, snapshot.storageKey);
      if (fresh == null || fresh['id']?.toString() != id) return;
      final next = build(fresh, id);
      if (next == null) return;
      await write(id, next);
    });
  }

  static bool _isTrackerAlreadyMigrated(Map<String, dynamic> raw) {
    return raw.containsKey('sortOrder') ||
        raw.containsKey('isArchived') ||
        raw.containsKey('scaleMin') ||
        raw.containsKey('scaleMax');
  }

  static bool _isEntryAlreadyMigrated(Map<String, dynamic> raw) {
    return raw.containsKey('trackerId') ||
        raw.containsKey('occurredAtEpochMs') ||
        raw.containsKey('entryDateEpochMs') ||
        raw.containsKey('valueNum') ||
        raw.containsKey('valueBool') ||
        raw.containsKey('valueText');
  }

  static TrackerValueType _mapValueType(String? raw) {
    switch (raw) {
      case 'boolean':
        return TrackerValueType.boolean;
      case 'text':
        return TrackerValueType.text;
      case 'scale':
        return TrackerValueType.scale;
      default:
        return TrackerValueType.numeric;
    }
  }

  static Future<void> _log(
    String level,
    String message, {
    Map<String, dynamic>? data,
  }) async {
    await HiveService.appendLog({
      'level': level,
      'tag': 'migration',
      'message': message,
      'timestamp': DateTime.now().toIso8601String(),
      'data': ?data,
    });
  }
}

abstract class MigrationStep {
  int get from;
  int get to;
  Future<void> run({void Function()? checkCurrent});
}

class _NoopStep extends MigrationStep {
  _NoopStep({required this.from, required this.to});
  @override
  final int from;
  @override
  final int to;
  @override
  Future<void> run({void Function()? checkCurrent}) async {
    checkCurrent?.call();
  }
}

class _MigrationV1Step extends MigrationStep {
  _MigrationV1Step();
  @override
  int get from => 0;
  @override
  int get to => 1;
  @override
  Future<void> run({void Function()? checkCurrent}) async {
    checkCurrent?.call();
  }
}

class _MigrationV2Step extends MigrationStep {
  _MigrationV2Step();
  @override
  int get from => 1;
  @override
  int get to => 2;
  @override
  Future<void> run({void Function()? checkCurrent}) async {
    await MigrationRunner._migrationV2(checkCurrent: checkCurrent);
  }
}

class _MigrationV3Step extends MigrationStep {
  _MigrationV3Step();
  @override
  int get from => 2;
  @override
  int get to => 3;
  @override
  Future<void> run({void Function()? checkCurrent}) async {
    await MigrationRunner._migrationV3(checkCurrent: checkCurrent);
  }
}

class _MigrationV4Step extends MigrationStep {
  _MigrationV4Step();
  @override
  int get from => 3;
  @override
  int get to => 4;
  @override
  Future<void> run({void Function()? checkCurrent}) async {
    await MigrationRunner._migrationV4(checkCurrent: checkCurrent);
  }
}

final List<MigrationStep> _steps = [
  _MigrationV1Step(),
  _MigrationV2Step(),
  _MigrationV3Step(),
  _MigrationV4Step(),
];
