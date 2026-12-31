import 'package:flutter/foundation.dart';
import 'package:lifeos/core/privacy/health_value_consent.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/private_data_lifetime.dart';
import 'package:lifeos/data/repositories/lifestyle_gate_writer.dart';
import 'package:lifeos/features/today/domain/models/lifestyle_factor_model.dart';

/// Offline-first repository for lifestyle factor entries.
/// Uses the existing HiveService lifestyle box for persistence.
class LifestyleRepository {
  final _lifetime = PrivateDataLifetime();

  // ── CREATE / UPDATE ────────────────────────────────────────────

  /// Caffeine, alcohol, stress of a day: asks for the consent (L2-173).
  Future<void> save(LifestyleFactor factor) => HealthValueConsent.guard(
    () => _lifetime.run(() async {
      await LifestyleGateWriter.write('lf_${factor.dateKey}', factor.toJson());
      debugPrint(
        'LifestyleRepo: Saved lifestyle factors for ${factor.dateKey}',
      );
    }),
  );

  // ── READ ───────────────────────────────────────────────────────

  /// Get lifestyle factor for a specific date.
  LifestyleFactor? getByDate(DateTime date) {
    if (!_lifetime.isCurrent) return null;
    final dateKey = date.toIso8601String().split('T')[0];
    final all = HiveService.readLifestyleActivities();
    for (final raw in all) {
      try {
        final map = Map<String, dynamic>.from(raw);
        final entryDate = DateTime.parse(
          map['date'] as String,
        ).toIso8601String().split('T')[0];
        if (entryDate == dateKey) {
          return LifestyleFactor.fromJson(map);
        }
      } catch (e) {
        debugPrint('LifestyleRepo: corrupt entry: $e');
      }
    }
    return null;
  }

  /// Get lifestyle factors for today.
  LifestyleFactor? getToday() => getByDate(DateTime.now());

  /// Get lifestyle factors for a date range (inclusive).
  /// Useful for the correlation engine.
  List<LifestyleFactor> getByDateRange(DateTime start, DateTime end) {
    if (!_lifetime.isCurrent) return [];
    final startKey = start.toIso8601String().split('T')[0];
    final endKey = end.toIso8601String().split('T')[0];
    final all = HiveService.readLifestyleActivities();
    final results = <LifestyleFactor>[];

    for (final raw in all) {
      try {
        final map = Map<String, dynamic>.from(raw);
        final entryDateStr = DateTime.parse(
          map['date'] as String,
        ).toIso8601String().split('T')[0];
        if (entryDateStr.compareTo(startKey) >= 0 &&
            entryDateStr.compareTo(endKey) <= 0) {
          results.add(LifestyleFactor.fromJson(map));
        }
      } catch (e) {
        debugPrint('LifestyleRepo: corrupt entry: $e');
      }
    }

    results.sort((a, b) => b.date.compareTo(a.date));
    return results;
  }

  /// Get recent N days of lifestyle factors.
  List<LifestyleFactor> getRecent(int days) {
    final end = DateTime.now();
    final start = end.subtract(Duration(days: days));
    return getByDateRange(start, end);
  }

  // ── DELETE ─────────────────────────────────────────────────────

  Future<void> delete(DateTime date) => _lifetime.run(() async {
    final dateKey = date.toIso8601String().split('T')[0];
    // Silme kapıdan GEÇMEZ (LIFE-099c2d, sert silme): kayıt kilidi altında
    // silinir, sonra günlük ters bilgisi boşaltılır (LifestyleGateWriter.erase).
    await LifestyleGateWriter.erase('lf_$dateKey');
    debugPrint('LifestyleRepo: Deleted lifestyle factors for $dateKey');
  });
}
