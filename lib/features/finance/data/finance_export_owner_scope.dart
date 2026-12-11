import 'package:lifeos/core/export/export_finance_scope.dart';
import 'package:lifeos/features/finance/domain/finance_owner_scope.dart';

/// Okunabilir dışa aktarım için finans sahibi: o anki sahibi yakalar ve var
/// olan zarf/önek kurallarını (FinanceOwnerEnvelope, finance_owner_purge ile
/// aynı) kullanır. Sahip hazır değilse [ownerRef] null'dır.
final class FinanceExportOwnerScope implements ExportFinanceOwnerScope {
  FinanceExportOwnerScope.capture() : this._(FinanceOwner.tryCapture());

  FinanceExportOwnerScope._(this._owner) : ownerRef = _owner?.ref;

  final FinanceOwner? _owner;

  /// Yakalama anında bir kez okunur; sonradan sahip değişirse [check] atar.
  @override
  final String? ownerRef;

  @override
  bool ownsRow(Object? value) {
    final ref = ownerRef;
    return ref != null && value is Map && FinanceOwnerEnvelope.owns(value, ref);
  }

  @override
  bool ownsKey(Object? key) {
    final ref = ownerRef;
    return ref != null &&
        key.toString().startsWith(FinanceOwnerEnvelope.qualifiedKey(ref, ''));
  }

  @override
  void check() => _owner?.check();
}
