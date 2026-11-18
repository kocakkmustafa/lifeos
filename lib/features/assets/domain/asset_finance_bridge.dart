import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/features/assets/providers/assets_providers.dart';
import 'package:lifeos/features/finance/data/models/finance_models.dart';
import 'package:lifeos/features/finance/domain/finance_entry_service.dart';
import 'package:lifeos/features/finance/domain/providers/finance_today_providers.dart';

/// v2 L5.4 — varlık→finans köprüsü.
///
/// Tek-giriş-çoklu-görünüm: bir bakım/gider kaydı, kullanıcı sheet'teki
/// görünür toggle'ı AÇIK bırakırsa Finans'a da (Hive+Drift, tek-yazar
/// köprüden — [FinanceEntryService]) harcama olarak yazılır. SESSİZ yazım
/// YOK — onay her zaman kullanıcının kendi gördüğü toggle'dır.
///
/// Çift-kayıt imkânsız: [bridgeRecord] çağrılırken kayıtta zaten bir
/// `financeTxId` varsa (ör. edit akışı) yeni bir finans satırı YAZILMAZ,
/// var olan id AYNEN döndürülür. T15 (silme-senkron) zemini: [onRecordDeleted]
/// köprülü bir kayıt silinirken finans tarafını da (Hive+Drift) soft-delete
/// eder; köprüsüz kayıtta no-op'tur.
typedef RecordFinanceExpense =
    Future<String> Function({
      required double amount,
      required String category,
      required String note,
      required DateTime date,
    });
typedef DeleteFinanceBothSurfaces =
    Future<void> Function({required String txId, required DateTime day});
typedef SetRecordFinanceTx =
    Future<void> Function(String recordId, String? txId);

class AssetFinanceBridge {
  const AssetFinanceBridge(this._record, this._delete, this._setLink);

  final RecordFinanceExpense _record;
  final DeleteFinanceBothSurfaces _delete;
  final SetRecordFinanceTx _setLink;

  /// Bir bakım/gider kaydını finansa köprüler. `existingFinanceTxId` doluysa
  /// (kayıt zaten köprülü) İKİNCİ bir finans satırı yazmadan onu döndürür.
  /// `amount` null/≤0 ise köprülenecek bir tutar yok — yazım yapılmaz.
  ///
  /// `categoryLabel`: finans katmanı kategoriyi HAM gösterdiği ve mevcut
  /// konvansiyon lokalize etiket yazmak olduğu için (quick-entry deseni),
  /// UI varlığın türünden lokalize kategori etiketini geçirir — ham makine
  /// anahtarı yazılmaz (mühür denetimi P1-A).
  Future<String?> bridgeRecord({
    required String recordId,
    required String? existingFinanceTxId,
    required double? amount,
    required DateTime date,
    required String assetName,
    required String recordTypeKey,
    required String categoryLabel,
  }) async {
    if (existingFinanceTxId != null) return existingFinanceTxId; // T15
    if (amount == null || amount <= 0) return null;

    final txId = await _record(
      amount: amount,
      category: categoryLabel,
      note: '$assetName — $recordTypeKey',
      date: date,
    );
    await _setLink(recordId, txId);
    return txId;
  }

  /// Köprülü bir kayıt silinince finans tarafını (Hive+Drift) da temizler.
  /// `financeTxId` null ise (köprülenmemiş kayıt) no-op.
  Future<void> onRecordDeleted({
    required String? financeTxId,
    required DateTime date,
  }) async {
    if (financeTxId == null) return;
    final day = DateTime(date.year, date.month, date.day);
    await _delete(txId: financeTxId, day: day);
  }
}

final assetFinanceBridgeProvider = Provider<AssetFinanceBridge>((ref) {
  return AssetFinanceBridge(
    ({required amount, required category, required note, required date}) => ref
        .read(financeEntryServiceProvider)
        .record(
          type: FinanceEntryType.expense,
          amount: amount,
          category: category,
          note: note,
          date: date,
        ),
    ({required txId, required day}) async {
      await ref
          .read(financeWriteRepositoryProvider)
          .softDeleteTransaction(txId);
      await ref.read(financeEntriesProvider(day).notifier).deleteEntry(txId);
    },
    (recordId, txId) =>
        ref.read(assetsRepositoryProvider).setRecordFinanceTx(recordId, txId),
  );
});
