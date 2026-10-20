import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';

/// Offline-first repository for Finance data.
/// Three Hive boxes: entries, portfolio assets, portfolio snapshots.
class FinanceRepository {
  final _lifetime = PrivateDataLifetime();
  static const String entriesBoxName = 'finance_daily_entries';
  static const String assetsBoxName = 'finance_portfolio_assets';
  static const String snapshotsBoxName = 'finance_portfolio_snapshots';

  Box<Map>? _entriesBox;
  Box<Map>? _assetsBox;
  Box<Map>? _snapshotsBox;

  // Bind a single write attempt to the account lifetime before opening boxes.
  // Opening an encrypted box awaits its key; cancellation after action() is
  // too late to prevent a stale put/delete from reaching the shared file.
  Future<T> _write<T>(Future<T> Function() action) => _lifetime.run(() async {
    final revision = BackupLifecycle.revision;
    await _ensureBoxOpen();
    if (BackupLifecycle.isWiping || revision != BackupLifecycle.revision) {
      throw const BackupOperationCancelled();
    }
    return await action();
  });

  Future<void> ensureBoxOpen() => _lifetime.run(_ensureBoxOpen);

  Future<void> _ensureBoxOpen() async {
    _lifetime.checkCurrent();
    _entriesBox ??= Hive.isBoxOpen(entriesBoxName)
        ? Hive.box<Map>(entriesBoxName)
        : await EncryptedBoxOpener.open<Map>(entriesBoxName);
    _lifetime.checkCurrent();
    _assetsBox ??= Hive.isBoxOpen(assetsBoxName)
        ? Hive.box<Map>(assetsBoxName)
        : await EncryptedBoxOpener.open<Map>(assetsBoxName);
    _lifetime.checkCurrent();
    _snapshotsBox ??= Hive.isBoxOpen(snapshotsBoxName)
        ? Hive.box<Map>(snapshotsBoxName)
        : await EncryptedBoxOpener.open<Map>(snapshotsBoxName);
  }

  bool get isReady =>
      _lifetime.isCurrent &&
      (_entriesBox?.isOpen ?? false) &&
      (_assetsBox?.isOpen ?? false) &&
      (_snapshotsBox?.isOpen ?? false);

  Box<Map> get _entries {
    _lifetime.checkCurrent();
    if (_entriesBox == null) {
      throw StateError(
        'FinanceRepository: _entriesBox is null. '
        'Call ensureBoxOpen() before accessing entries.',
      );
    }
    return _entriesBox!;
  }

  Box<Map> get _assets {
    _lifetime.checkCurrent();
    if (_assetsBox == null) {
      throw StateError(
        'FinanceRepository: _assetsBox is null. '
        'Call ensureBoxOpen() before accessing assets.',
      );
    }
    return _assetsBox!;
  }

  Box<Map> get _snapshots {
    _lifetime.checkCurrent();
    if (_snapshotsBox == null) {
      throw StateError(
        'FinanceRepository: _snapshotsBox is null. '
        'Call ensureBoxOpen() before accessing snapshots.',
      );
    }
    return _snapshotsBox!;
  }

  // ── ENTRIES ────────────────────────────────────────────────────

  Future<DailyFinanceEntry> addEntry(DailyFinanceEntry entry) =>
      _write(() async {
        await _entries.put(entry.id, entry.toJson());
        debugPrint('FinanceRepo: Added entry');
        return entry;
      });

  List<DailyFinanceEntry> listEntriesByDate(DateTime date) {
    if (!isReady) return [];
    final bucket = DateTime(date.year, date.month, date.day);
    final results = <DailyFinanceEntry>[];
    for (final key in _entries.keys) {
      final raw = _entries.get(key);
      if (raw == null) continue;
      try {
        final map = Map<String, dynamic>.from(raw);
        final d = DateTime.parse(map['date'] as String);
        if (d.year == bucket.year &&
            d.month == bucket.month &&
            d.day == bucket.day) {
          results.add(DailyFinanceEntry.fromJson(map));
        }
      } catch (_) {
        debugPrint('FinanceRepo: Skipped corrupt entry');
      }
    }
    return results;
  }

  Future<void> deleteEntry(String id) => _write(() async {
    await _entries.delete(id);
  });

  // ── PORTFOLIO ASSETS ───────────────────────────────────────────

  List<PortfolioAsset> listAssets() {
    if (!isReady) return [];
    final results = <PortfolioAsset>[];
    for (final key in _assets.keys) {
      final raw = _assets.get(key);
      if (raw == null) continue;
      try {
        results.add(PortfolioAsset.fromJson(Map<String, dynamic>.from(raw)));
      } catch (_) {
        debugPrint('FinanceRepo: Skipped corrupt asset');
      }
    }
    return results;
  }

  Future<PortfolioAsset> saveAsset(PortfolioAsset asset) =>
      _write(() async {
        await _assets.put(asset.id, asset.toJson());
        return asset;
      });

  Future<void> increaseAssetValue(String assetId, double amount) =>
      _write(() async {
        final raw = _assets.get(assetId);
        if (raw == null) return;
        final asset = PortfolioAsset.fromJson(Map<String, dynamic>.from(raw));
        final updated = asset.copyWith(
          currentValue: asset.currentValue + amount,
          lastUpdated: DateTime.now(),
        );
        await _assets.put(assetId, updated.toJson());
        debugPrint('FinanceRepo: Updated asset value');
      });

  double totalPortfolioValue() {
    final assets = listAssets();
    double total = 0;
    for (final a in assets) {
      total += a.currentValue;
    }
    return total;
  }

  // ── PORTFOLIO SNAPSHOTS ────────────────────────────────────────

  String _snapshotKey(DateTime date) =>
      DateTime(date.year, date.month, date.day).toIso8601String();

  PortfolioSnapshot? getSnapshot(DateTime date) {
    if (!isReady) return null;
    final raw = _snapshots.get(_snapshotKey(date));
    if (raw == null) return null;
    return PortfolioSnapshot.fromJson(Map<String, dynamic>.from(raw));
  }

  Future<void> saveSnapshot(PortfolioSnapshot snapshot) =>
      _write(() async {
        await _snapshots.put(_snapshotKey(snapshot.date), snapshot.toJson());
      });

  /// Ensures yesterday's snapshot exists for daily gain computation.
  Future<void> ensureYesterdaySnapshot() => _write(() async {
    _lifetime.checkCurrent();
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    final existing = getSnapshot(yesterday);
    if (existing != null) return;
    final total = totalPortfolioValue();
    await _snapshots.put(
      _snapshotKey(yesterday),
      PortfolioSnapshot(date: yesterday, totalValue: total).toJson(),
    );
    debugPrint('FinanceRepo: Created yesterday snapshot');
  });
}
