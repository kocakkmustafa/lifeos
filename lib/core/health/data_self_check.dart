import 'package:uuid/uuid.dart';

import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/record_write_lock.dart';

class SelfCheckReport {
  final int categoriesChecked;
  final int entriesChecked;
  final int plansChecked;
  final int journalChecked;
  final int invalidCount;
  final List<String> issues;
  final List<String> fixesApplied;

  const SelfCheckReport({
    required this.categoriesChecked,
    required this.entriesChecked,
    required this.plansChecked,
    required this.journalChecked,
    required this.invalidCount,
    required this.issues,
    required this.fixesApplied,
  });

  Map<String, dynamic> toJson() {
    return {
      'categoriesChecked': categoriesChecked,
      'entriesChecked': entriesChecked,
      'plansChecked': plansChecked,
      'journalChecked': journalChecked,
      'invalidCount': invalidCount,
      'issues': issues,
      'fixesApplied': fixesApplied,
    };
  }

  String toHumanString() {
    return 'categories=$categoriesChecked, entries=$entriesChecked, '
        'plans=$plansChecked, journal=$journalChecked, '
        'invalid=$invalidCount, fixes=${fixesApplied.length}, '
        'issues=${issues.length}';
  }
}

Future<SelfCheckReport> runSelfCheck({void Function()? checkCurrent}) async {
  checkCurrent?.call();
  final issues = <String>[];
  final fixes = <String>[];
  int invalid = 0;
  final now = DateTime.now().millisecondsSinceEpoch;
  final deviceId = await HiveService.getOrCreateDeviceId();
  checkCurrent?.call();

  final trackerRecords = HiveService.readTrackerRecords();
  final trackerIds = <String>{};
  String? uncategorizedId;

  for (final record in trackerRecords) {
    final map = Map<String, dynamic>.from(record.value);
    final id = map['id']?.toString().trim();
    if (id == null || id.isEmpty) {
      invalid++;
      issues.add('category missing id');
      await _lockedWrite(
        record.storageKey,
        checkCurrent,
        () => _unchanged('trackers', record),
        () => HiveService.deleteTrackerByStorageKey(record.storageKey),
      );
      continue;
    }
    trackerIds.add(id);
    bool changed = false;
    final title = map['title']?.toString().trim() ?? '';
    if (title.isEmpty) {
      map['title'] = 'Untitled';
      changed = true;
    }
    if ((map['colorHex']?.toString().trim().isEmpty ?? true)) {
      map['colorHex'] = '#5B8DEF';
      changed = true;
    }
    if ((map['icon']?.toString().trim().isEmpty ?? true)) {
      map['icon'] = 'category';
      changed = true;
    }
    if (map['sortOrder'] == null) {
      map['sortOrder'] = map['orderIndex'] ?? 0;
      changed = true;
    }
    final hasPinned = map.containsKey('pinnedRank');
    final pinnedRank = _parseInt(map['pinnedRank']);
    if (hasPinned && pinnedRank == null) {
      map['pinnedRank'] = null;
      changed = true;
    } else if (pinnedRank != null && pinnedRank < 0) {
      map['pinnedRank'] = null;
      changed = true;
    }
    if (map['isArchived'] == null) {
      final isDeleted = map['isDeleted'] as bool? ?? false;
      final isActive = map['isActive'] as bool? ?? true;
      map['isArchived'] = isDeleted || !isActive;
      changed = true;
    }
    final targetDirection = map['targetDirection']?.toString();
    if (targetDirection == null ||
        !const ['atLeast', 'atMost', 'exact'].contains(targetDirection)) {
      map['targetDirection'] = 'atLeast';
      changed = true;
    }
    final aggregation = map['aggregation']?.toString();
    if (aggregation == null ||
        !const ['sum', 'avg', 'last'].contains(aggregation)) {
      map['aggregation'] = 'sum';
      changed = true;
    }
    if (map['targetValue'] is String) {
      final parsed = double.tryParse(
        (map['targetValue'] as String).replaceAll(',', '.'),
      );
      map['targetValue'] = parsed;
      changed = true;
    } else if (map['targetValue'] is num) {
      map['targetValue'] = (map['targetValue'] as num).toDouble();
      changed = true;
    }
    final valueType = map['valueType']?.toString();
    if (valueType == null ||
        !const ['numeric', 'boolean', 'text', 'scale'].contains(valueType)) {
      map['valueType'] = 'numeric';
      changed = true;
    }
    if (map['unit'] == null) {
      map['unit'] = '';
      changed = true;
    }
    final createdAt = _parseInt(map['createdAtEpochMs']);
    final updatedAt = _parseInt(map['updatedAtEpochMs']);
    if (createdAt == null) {
      map['createdAtEpochMs'] = updatedAt ?? now;
      changed = true;
    }
    if (updatedAt == null) {
      map['updatedAtEpochMs'] = createdAt ?? now;
      changed = true;
    }
    if (map['deviceId'] == null) {
      map['deviceId'] = deviceId;
      changed = true;
    }
    if (changed) {
      final written = await _lockedWrite(
        id,
        checkCurrent,
        () => _unchanged('trackers', record),
        () => HiveService.writeTracker(id, map),
      );
      if (written && title.isEmpty) {
        fixes.add('category:$id title defaulted');
      }
    }
    if (title.toLowerCase() == 'uncategorized') {
      uncategorizedId = id;
    }
  }

  if (uncategorizedId == null) {
    checkCurrent?.call();
    final scopedMeta = HiveService.readScopedMeta();
    final savedId = scopedMeta['uncategorizedCategoryId']?.toString();
    if (savedId != null && savedId.isNotEmpty) {
      uncategorizedId = savedId;
      if (!trackerIds.contains(savedId)) {
        final written = await _lockedWrite(
          savedId,
          checkCurrent,
          () => !_trackerStored(savedId),
          () => HiveService.writeTracker(
            savedId,
            _defaultCategoryMap(savedId, deviceId, now),
          ),
        );
        trackerIds.add(savedId);
        if (written) fixes.add('uncategorized created');
      }
    }
  }

  checkCurrent?.call();
  final entryRecords = HiveService.readEntryRecords();
  for (final record in entryRecords) {
    final map = Map<String, dynamic>.from(record.value);
    final id = map['id']?.toString().trim();
    if (id == null || id.isEmpty) {
      invalid++;
      issues.add('entry missing id');
      await _lockedWrite(
        record.storageKey,
        checkCurrent,
        () => _unchanged('tracker_entries', record),
        () => HiveService.deleteEntryByStorageKey(record.storageKey),
      );
      continue;
    }
    bool changed = false;
    String? trackerId =
        map['trackerId']?.toString().trim() ??
        map['categoryId']?.toString().trim();
    // Yetim kararı izci anlık görüntüsüne dayanır; kilit içinde yeniden bakılır.
    final statedParent = trackerId;
    var orphanFixed = false;
    if (trackerId == null ||
        trackerId.isEmpty ||
        !trackerIds.contains(trackerId)) {
      checkCurrent?.call();
      uncategorizedId ??= await _ensureUncategorized(
        trackerIds,
        deviceId,
        now,
        checkCurrent: checkCurrent,
      );
      checkCurrent?.call();
      trackerId = uncategorizedId;
      if (trackerId != null) {
        map['trackerId'] = trackerId;
        map['categoryId'] = trackerId;
        changed = true;
        orphanFixed = true;
      }
    }
    final occurredAt =
        _parseInt(map['occurredAtEpochMs']) ??
        _parseInt(map['dateEpochMs']) ??
        _parseInt(map['entryDateEpochMs']);
    final occurredAtMs = occurredAt ?? now;
    if (map['occurredAtEpochMs'] == null) {
      map['occurredAtEpochMs'] = occurredAtMs;
      changed = true;
    }
    final entryDate = DateTime.fromMillisecondsSinceEpoch(occurredAtMs);
    final entryDateMs = DateTime(
      entryDate.year,
      entryDate.month,
      entryDate.day,
    ).millisecondsSinceEpoch;
    if (map['entryDateEpochMs'] == null) {
      map['entryDateEpochMs'] = entryDateMs;
      changed = true;
    }
    final valueNum = map['valueNum'];
    if (valueNum is String) {
      final parsed = double.tryParse(valueNum.replaceAll(',', '.'));
      if (parsed != null) {
        map['valueNum'] = parsed;
        changed = true;
      }
    }
    final legacyValue = map['value'];
    if (map['valueNum'] == null && legacyValue is num) {
      map['valueNum'] = legacyValue.toDouble();
      changed = true;
    }
    if (map['valueBool'] is String) {
      final raw = (map['valueBool'] as String).toLowerCase();
      map['valueBool'] = raw == 'true';
      changed = true;
    }
    if (map['valueText'] != null && map['valueText'] is! String) {
      map['valueText'] = map['valueText'].toString();
      changed = true;
    }
    if (map['isDeleted'] == null) {
      map['isDeleted'] = false;
      changed = true;
    }
    final createdAt = _parseInt(map['createdAtEpochMs']);
    final updatedAt = _parseInt(map['updatedAtEpochMs']);
    if (createdAt == null) {
      map['createdAtEpochMs'] = updatedAt ?? now;
      changed = true;
    }
    if (updatedAt == null) {
      map['updatedAtEpochMs'] = createdAt ?? now;
      changed = true;
    }
    if (map['deviceId'] == null) {
      map['deviceId'] = deviceId;
      changed = true;
    }
    if (map['meta'] != null && map['meta'] is! Map) {
      map['meta'] = null;
      changed = true;
    }
    if (changed) {
      final written = await _lockedWrite(
        id,
        checkCurrent,
        () =>
            _unchanged('tracker_entries', record) &&
            !(orphanFixed && _trackerStored(statedParent)) &&
            (!orphanFixed || _trackerPresent(trackerId)),
        () => HiveService.writeTrackerEntry(id, map),
      );
      if (written && orphanFixed) {
        issues.add('entry:$id orphaned tracker fixed');
      }
    }
  }

  checkCurrent?.call();
  final planRecords = HiveService.readPlanRecords();
  for (final record in planRecords) {
    final map = Map<String, dynamic>.from(record.value);
    final id = map['id']?.toString().trim();
    if (id == null || id.isEmpty) {
      invalid++;
      issues.add('plan missing id');
      await _lockedWrite(
        record.storageKey,
        checkCurrent,
        () => _unchanged('tracker_plans', record),
        () => HiveService.deletePlanByStorageKey(record.storageKey),
      );
      continue;
    }
    bool changed = false;
    String? trackerId =
        map['trackerId']?.toString().trim() ??
        map['categoryId']?.toString().trim();
    if (trackerId == null ||
        trackerId.isEmpty ||
        !trackerIds.contains(trackerId)) {
      issues.add('plan:$id orphaned tracker');
    } else {
      map['trackerId'] = trackerId;
      changed = true;
    }
    final cadence = map['cadence']?.toString();
    if (cadence == null ||
        !const ['daily', 'weekly', 'monthly', 'yearly'].contains(cadence)) {
      map['cadence'] = 'daily';
      changed = true;
    }
    final title = map['title']?.toString().trim() ?? '';
    if (title.isEmpty) {
      map['title'] = 'Untitled';
      changed = true;
    }
    final createdAt = _parseInt(map['createdAtEpochMs']);
    final updatedAt = _parseInt(map['updatedAtEpochMs']);
    if (createdAt == null) {
      map['createdAtEpochMs'] = updatedAt ?? now;
      changed = true;
    }
    if (updatedAt == null) {
      map['updatedAtEpochMs'] = createdAt ?? now;
      changed = true;
    }
    if (map['deviceId'] == null) {
      map['deviceId'] = deviceId;
      changed = true;
    }
    if (changed) {
      await _lockedWrite(
        id,
        checkCurrent,
        () => _unchanged('tracker_plans', record),
        () => HiveService.writeTrackerPlan(id, map),
      );
    }
  }

  // v2 L-089: legacy not onarımı kalktı — günlük `journal_entries`
  // listesinde yaşıyor ve JournalProvider tarafından yönetiliyor. Burada
  // yalnız bütünlük SAYILIR (tarih ayrıştırılamayan girdi = invalid);
  // silme/onarma yapılmaz — kullanıcı verisine kendi kendine dokunulmaz.
  checkCurrent?.call();
  final journalRecords = HiveService.readJournalEntriesRaw();
  for (final map in journalRecords) {
    final date = DateTime.tryParse(map['date']?.toString() ?? '');
    if (date == null) {
      invalid++;
      issues.add('journal entry with unparseable date');
    }
  }

  final report = SelfCheckReport(
    categoriesChecked: trackerRecords.length,
    entriesChecked: entryRecords.length,
    plansChecked: planRecords.length,
    journalChecked: journalRecords.length,
    invalidCount: invalid,
    issues: issues,
    fixesApplied: fixes,
  );
  return report;
}

/// Tek kayıt yazımı/silmesi: paylaşılan kayıt kilidi altında, hesap denetimi
/// (`checkCurrent`) kilit İÇİNDE ve yazımdan hemen önce. Geri alma verisi yazmaz.
///
/// LIFE-099c2f2: karar kilitten ÖNCE alınmış anlık görüntüye dayanır;
/// [stillValid] belirleyici okumayı kilit İÇİNDE yeniden yapar. `false` ise
/// (satır beklerken değişti/silindi) yazım ATLANIR ve `false` döner; sıradaki
/// öz denetim güncel satırı yeniden değerlendirir. Okuma ile yazım arasında
/// `await` yoktur.
Future<bool> _lockedWrite(
  String lockId,
  void Function()? checkCurrent,
  bool Function() stillValid,
  Future<void> Function() write,
) {
  return RecordWriteLock.run<bool>([lockId], () async {
    checkCurrent?.call();
    if (!stillValid()) return false;
    await write();
    return true;
  });
}

/// Kilit içi yeniden okuma: [record] depolama anahtarındaki satır hâlâ kilitten
/// önce okunan içerikle birebir aynı mı ([box]: `readRecordByStorageKey` adı).
bool _unchanged(
  String box,
  ({String storageKey, Map<String, dynamic> value}) record,
) => _sameValue(readRecordByStorageKey(box, record.storageKey), record.value);

/// Kilit içi yeniden okuma: [id] anahtarında, gövde kimliği de [id] olan bir
/// izci satırı şu an var mı (`trackerIds` anlık görüntüsünün güncel karşılığı).
bool _trackerStored(String? id) =>
    id != null &&
    id.isNotEmpty &&
    HiveService.readTracker(id)?['id']?.toString().trim() == id;

/// Kilit içi yeniden okuma: yetim girdinin taşınacağı hedef izci (anlık
/// görüntüden gelen Uncategorized kimliği) şu an var mı. Önce O(1) anahtar
/// okuması; yalnız o bulamazsa (hedef silinmiş ya da satırın anahtarı gövde
/// kimliğinden farklı) izci satırları `trackerIds` ile aynı kuralla taranır.
bool _trackerPresent(String? id) =>
    id != null &&
    id.isNotEmpty &&
    (_trackerStored(id) ||
        HiveService.readTrackerRecords().any(
          (r) => r.value['id']?.toString().trim() == id,
        ));

bool _sameValue(Object? a, Object? b) {
  if (identical(a, b)) return true;
  if (a is Map && b is Map) {
    if (a.length != b.length) return false;
    for (final key in a.keys) {
      if (!b.containsKey(key) || !_sameValue(a[key], b[key])) return false;
    }
    return true;
  }
  if (a is List && b is List) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (!_sameValue(a[i], b[i])) return false;
    }
    return true;
  }
  return a == b;
}

Future<String?> _ensureUncategorized(
  Set<String> trackerIds,
  String deviceId,
  int now, {
  void Function()? checkCurrent,
}) async {
  checkCurrent?.call();
  if (trackerIds.isNotEmpty) {
    final existing = trackerIds.firstWhere(
      (id) => id.toLowerCase().contains('uncategorized'),
      orElse: () => '',
    );
    if (existing.isNotEmpty) return existing;
  }
  final scopedMeta = HiveService.readScopedMeta();
  final savedId = scopedMeta['uncategorizedCategoryId']?.toString();
  if (savedId != null && savedId.isNotEmpty) {
    if (!trackerIds.contains(savedId)) {
      await _lockedWrite(
        savedId,
        checkCurrent,
        () => !_trackerStored(savedId),
        () => HiveService.writeTracker(
          savedId,
          _defaultCategoryMap(savedId, deviceId, now),
        ),
      );
      trackerIds.add(savedId);
    }
    return savedId;
  }
  final id = const Uuid().v4();
  // Yeni üretilmiş kimlik: kilitten önce okunmuş satır yok, kilit içinde yalnız
  // "bu anahtar boş" doğrulanır.
  await _lockedWrite(
    id,
    checkCurrent,
    () => HiveService.readTracker(id) == null,
    () => HiveService.writeTracker(id, _defaultCategoryMap(id, deviceId, now)),
  );
  checkCurrent?.call();
  await HiveService.updateScopedMeta({'uncategorizedCategoryId': id});
  trackerIds.add(id);
  return id;
}

Map<String, dynamic> _defaultCategoryMap(String id, String deviceId, int now) {
  return {
    'id': id,
    'title': 'Uncategorized',
    'icon': 'category',
    'colorHex': '#5B8DEF',
    'sortOrder': 0,
    'isArchived': false,
    'pinnedRank': null,
    'targetValue': null,
    'targetDirection': 'atLeast',
    'aggregation': 'sum',
    'valueType': 'numeric',
    'unit': '',
    'createdAtEpochMs': now,
    'updatedAtEpochMs': now,
    'deviceId': deviceId,
  };
}

int? _parseInt(Object? value) {
  if (value is int) return value;
  if (value is num) return value.toInt();
  if (value is String) return int.tryParse(value);
  return null;
}
