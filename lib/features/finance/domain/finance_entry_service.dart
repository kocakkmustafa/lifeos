import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/domain/models/finance/finance_transaction.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/finance/domain/providers/finance_today_providers.dart';

/// v2 L4.0 — finans TEK-YAZAR köprüsü (canlı KN1 ikizlik fix'i).
///
/// Keşif bulgusu: Today/quick-entry/L3-capture Hive'a yazıyordu; Finance hub
/// zaman çizelgesi, bütçe gerçekleşeni ve geçmiş Drift okuyordu — kullanıcının
/// elle girdiği kayıt hub'da HİÇ görünmüyordu. Bu servis her manuel/onaylı
/// kaydı iki yüzeye birden, AYNI id ile yazar; tek karar noktası burasıdır.
/// Yeni finans yazımı ekleyen HER akış (quick-entry, L3 capture, L4
/// tekrarlayan-onay) buradan geçmek zorunda — doğrudan Hive/Drift yazma.
///
/// Kanonik type seti = Hive sabitleri: income | expense | savings |
/// investment_allocation ('saving' TEKİL YAZILMAZ — eski AI kayıtları görüntü
/// katmanında toleranslı okunur).
typedef HiveEntryAdd = Future<void> Function(DailyFinanceEntry entry);
typedef DriftTxInsert = Future<void> Function(FinanceTransaction tx);

class FinanceEntryService {
  const FinanceEntryService(this._hiveAdd, this._driftInsert);

  final HiveEntryAdd _hiveAdd;
  final DriftTxInsert _driftInsert;

  static String _dayStr(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  /// Kaydı iki yüzeye birden yazar; yazılan entry id'sini döndürür (v2 L5.4 —
  /// çağıran taraf bu id'yi köprü/mutabakat için tutabilir; dönüşü yok sayan
  /// eski çağıranlar kırılmaz).
  Future<String> record({
    required String type,
    required double amount,
    String? category,
    String? note,
    String? targetAssetId,
    DateTime? date,
  }) async {
    final now = DateTime.now();
    final d = date ?? now;
    final day = DateTime(d.year, d.month, d.day);

    final entry = DailyFinanceEntry(
      date: day,
      type: type,
      amount: amount,
      category: category,
      targetAssetId: targetAssetId,
      note: note,
    );
    await _hiveAdd(entry);
    await _driftInsert(FinanceTransaction(
      id: entry.id, // iki yüzeyde AYNI id — ileride mutabakat için
      date: _dayStr(day),
      type: type,
      amount: amount,
      category: category ?? 'general',
      note: note ?? '',
      createdAt: entry.createdAt,
      updatedAt: entry.createdAt,
    ));
    return entry.id;
  }
}

final financeEntryServiceProvider = Provider<FinanceEntryService>((ref) {
  return FinanceEntryService(
    (entry) {
      final day =
          DateTime(entry.date.year, entry.date.month, entry.date.day);
      return ref.read(financeEntriesProvider(day).notifier).addEntry(entry);
    },
    (tx) => ref.read(financeWriteRepositoryProvider).insertTransaction(tx),
  );
});
