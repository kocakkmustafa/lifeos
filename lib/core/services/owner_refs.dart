import 'package:lifeos/core/services/scope_service.dart';

/// Owner references persisted on finance records (A/1 decision, 2026-10-20).
///
/// Every finance row written from schema v22 on carries the owner of the
/// account or device-guest area that wrote it. Rows written before carry no
/// owner: they are the locked, unclaimed device archive. They are preserved
/// byte-for-byte, never shown, summed, exported per account or attributed to
/// the first, current or last account or to the guest area. Only the erase of a
/// guest who alone ever used the phone takes them (L2-225).
abstract final class FinanceOwnerRefs {
  /// SQL `owner_ref` of a legacy row. Hive legacy rows simply lack the
  /// envelope key; both mean "unclaimed".
  static const unclaimed = '';

  /// The single device-local guest area.
  static const guest = 'guest';

  static String forScope(String scope) =>
      scope == ScopeService.guestScope ? guest : 'acct:$scope';
}
