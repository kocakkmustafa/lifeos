import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/core/services/finance_rules_service.dart';
import 'package:lifeos/domain/finance/finance_rule.dart' as rules_domain;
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
  const FinanceEntryService(this._hiveAdd, this._driftInsert, [this._rules]);

  final HiveEntryAdd _hiveAdd;
  final DriftTxInsert _driftInsert;

  /// v2 L-042 — oto-kategori motoru (opsiyonel: testlerde verilmeyebilir).
  final FinanceRulesService? _rules;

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
    final revision = BackupLifecycle.revision;
    void checkOwner() {
      if (BackupLifecycle.isWiping || revision != BackupLifecycle.revision) {
        throw const BackupOperationCancelled();
      }
    }

    checkOwner();
    // Reject invalid numeric payloads before either persistence callback.
    // Finite zero/negative values keep this service's existing contract.
    if (!amount.isFinite) {
      throw ArgumentError.value(amount, 'amount', 'Amount must be finite.');
    }
    final now = DateTime.now();
    final d = date ?? now;
    final day = DateTime(d.year, d.month, d.day);

    // v2 L-042 — OTO-KATEGORİ KURALLARI burada devreye girer.
    //
    // `FinanceRulesService.apply()` yazılmıştı ama lib içinde 0 çağıranı
    // vardı: kullanıcı kural tanımlıyor, hiçbir işlem kategorilenmiyordu.
    // Kullanıcı kategoriyi KENDİ seçtiyse ona dokunulmaz — kural yalnız
    // boş/`general` kategoriyi doldurur. Uygulamada ayrı bir "merchant"
    // alanı yok; serbest metin `note` hem satıcı hem açıklama yerine geçer,
    // bu yüzden iki alana da o beslenir (`account` alanı bu sürümde boştur).
    var resolvedCategory = category;
    if (resolvedCategory == null ||
        resolvedCategory.trim().isEmpty ||
        resolvedCategory == 'general') {
      final match = _rules?.apply(
        rules_domain.FinanceTransaction(
          merchant: note ?? '',
          description: note ?? '',
          amount: amount,
        ),
      );
      if (match?.category != null) resolvedCategory = match!.category;
    }

    final entry = DailyFinanceEntry(
      date: day,
      type: type,
      amount: amount,
      category: resolvedCategory,
      targetAssetId: targetAssetId,
      note: note,
    );
    checkOwner();
    await _hiveAdd(entry);
    checkOwner();
    await _driftInsert(
      FinanceTransaction(
        id: entry.id, // iki yüzeyde AYNI id — ileride mutabakat için
        date: _dayStr(day),
        type: type,
        amount: amount,
        category: resolvedCategory ?? 'general',
        note: note ?? '',
        createdAt: entry.createdAt,
        updatedAt: entry.createdAt,
      ),
    );
    checkOwner();
    return entry.id;
  }
}

final financeEntryServiceProvider = Provider<FinanceEntryService>((ref) {
  return FinanceEntryService(
    (entry) {
      final day = DateTime(entry.date.year, entry.date.month, entry.date.day);
      return ref.read(financeEntriesProvider(day).notifier).addEntry(entry);
    },
    (tx) => ref.read(financeWriteRepositoryProvider).insertTransaction(tx),
    ref.read(financeRulesServiceProvider),
  );
});
