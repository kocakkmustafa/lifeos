import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';

/// Offline-first repository for Finance data.
/// Three Hive boxes: entries, portfolio assets, portfolio snapshots.
class FinanceRepository {
  static const String entriesBoxName = 'finance_daily_entries';
  static const String assetsBoxName = 'finance_portfolio_assets';
  static const String snapshotsBoxName = 'finance_portfolio_snapshots';

  Box<Map>? _entriesBox;
  Box<Map>? _assetsBox;
  Box<Map>? _snapshotsBox;

  Future<void> ensureBoxOpen() async {
    _entriesBox ??= Hive.isBoxOpen(entriesBoxName)
        ? Hive.box<Map>(entriesBoxName)
        : await Hive.openBox<Map>(entriesBoxName);
    _assetsBox ??= Hive.isBoxOpen(assetsBoxName)
        ? Hive.box<Map>(assetsBoxName)
        : await Hive.openBox<Map>(assetsBoxName);
    _snapshotsBox ??= Hive.isBoxOpen(snapshotsBoxName)
        ? Hive.box<Map>(snapshotsBoxName)
        : await Hive.openBox<Map>(snapshotsBoxName);
  }

  bool get isReady =>
      (_entriesBox?.isOpen ?? false) &&
      (_assetsBox?.isOpen ?? false) &&
      (_snapshotsBox?.isOpen ?? false);

  Box<Map> get _entries {
    if (_entriesBox == null) {
      throw StateError(
        'FinanceRepository: _entriesBox is null. '
        'Call ensureBoxOpen() before accessing entries.',
      );
    }
    return _entriesBox!;
  }

  Box<Map> get _assets {
    if (_assetsBox == null) {
      throw StateError(
        'FinanceRepository: _assetsBox is null. '
        'Call ensureBoxOpen() before accessing assets.',
      );
    }
    return _assetsBox!;
  }

  Box<Map> get _snapshots {
    if (_snapshotsBox == null) {
      throw StateError(
        'FinanceRepository: _snapshotsBox is null. '
        'Call ensureBoxOpen() before accessing snapshots.',
      );
    }
    return _snapshotsBox!;
  }

  // ── ENTRIES ────────────────────────────────────────────────────

  Future<DailyFinanceEntry> addEntry(DailyFinanceEntry entry) async {
    await ensureBoxOpen();
    await _entries.put(entry.id, entry.toJson());
    debugPrint('FinanceRepo: Added ${entry.type} ₺${entry.amount}');
    return entry;
  }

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
      } catch (e) {
        debugPrint('FinanceRepo: corrupt entry $key: $e');
      }
    }
    return results;
  }

  Future<void> deleteEntry(String id) async {
    await ensureBoxOpen();
    await _entries.delete(id);
  }

  // ── PORTFOLIO ASSETS ───────────────────────────────────────────

  List<PortfolioAsset> listAssets() {
    if (!isReady) return [];
    final results = <PortfolioAsset>[];
    for (final key in _assets.keys) {
      final raw = _assets.get(key);
      if (raw == null) continue;
      try {
        results.add(PortfolioAsset.fromJson(Map<String, dynamic>.from(raw)));
      } catch (e) {
        debugPrint('FinanceRepo: corrupt asset $key: $e');
      }
    }
    return results;
  }

  Future<PortfolioAsset> saveAsset(PortfolioAsset asset) async {
    await ensureBoxOpen();
    await _assets.put(asset.id, asset.toJson());
    return asset;
  }

  Future<void> increaseAssetValue(String assetId, double amount) async {
    await ensureBoxOpen();
    final raw = _assets.get(assetId);
    if (raw == null) return;
    final asset = PortfolioAsset.fromJson(Map<String, dynamic>.from(raw));
    final updated = asset.copyWith(
      currentValue: asset.currentValue + amount,
      lastUpdated: DateTime.now(),
    );
    await _assets.put(assetId, updated.toJson());
    debugPrint(
        'FinanceRepo: Asset "${asset.name}" +₺$amount = ₺${updated.currentValue}');
  }

  double totalPortfolioValue() {
    final assets = listAssets();
    double total = 0;
    for (final a in assets) {
      total += a.currentValue;
    }
    return total;
  }

  Future<void> seedAssetsIfEmpty() async {
    await ensureBoxOpen();
    if (_assets.isNotEmpty) return;
    final assets = [
      PortfolioAsset(
          name: 'BIST 100 ETF', type: AssetType.stock, currentValue: 12500),
      PortfolioAsset(
          name: 'Bitcoin', type: AssetType.crypto, currentValue: 8200),
      PortfolioAsset(
          name: 'Gold (gram)', type: AssetType.gold, currentValue: 15000),
      PortfolioAsset(
          name: 'Emergency Fund', type: AssetType.cash, currentValue: 25000),
    ];
    for (final a in assets) {
      await _assets.put(a.id, a.toJson());
    }
    debugPrint('FinanceRepo: Seeded ${assets.length} portfolio assets');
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

  Future<void> saveSnapshot(PortfolioSnapshot snapshot) async {
    await ensureBoxOpen();
    await _snapshots.put(_snapshotKey(snapshot.date), snapshot.toJson());
  }

  /// Ensures yesterday's snapshot exists for daily gain computation.
  Future<void> ensureYesterdaySnapshot() async {
    await ensureBoxOpen();
    final yesterday = DateTime.now().subtract(const Duration(days: 1));
    final existing = getSnapshot(yesterday);
    if (existing != null) return;
    final total = totalPortfolioValue();
    await saveSnapshot(PortfolioSnapshot(date: yesterday, totalValue: total));
    debugPrint('FinanceRepo: Created yesterday snapshot ₺$total');
  }
}
