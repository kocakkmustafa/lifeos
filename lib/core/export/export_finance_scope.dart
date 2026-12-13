/// Okunabilir dışa aktarımın finans sahibi süzgeci için çekirdek sözleşmesi
/// (çekirdek, features'a bağlanamaz; gerçek gerçekleme
/// `features/finance/data/finance_export_owner_scope.dart`).
///
/// Finans kayıtları yalnız o anki finans sahibine aittir. Sahibi belirlenemeyen
/// ya da başka sahibin (ya da sahipsiz arşivin) kaydı dışa aktarılmaz.
abstract interface class ExportFinanceOwnerScope {
  /// Dışa aktarım başında yakalanan sahip; yoksa null (finans boş çıkar).
  String? get ownerRef;

  /// Satır kutuları: değer, sahibin zarfını taşıyor mu?
  bool ownsRow(Object? value);

  /// Anahtarlı kutular (anlık görüntü, tercih): anahtar sahibin önekini taşıyor mu?
  bool ownsKey(Object? key);

  /// Sahip değiştiyse atar; dışa aktarım iptal olur.
  void check();
}

/// Varsayılan: sahip yok. Finans türleri boş çıkar (güvenli taraf).
final class NoFinanceOwnerScope implements ExportFinanceOwnerScope {
  const NoFinanceOwnerScope();

  @override
  String? get ownerRef => null;
  @override
  bool ownsRow(Object? value) => false;
  @override
  bool ownsKey(Object? key) => false;
  @override
  void check() {}
}
