import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/guest_data_claim.dart';
import 'package:lifeos/core/storage/journal_store.dart';
import 'package:lifeos/core/storage/owned_box.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';

/// What the readable export of one account shows of `app_meta`: the settings
/// of the device and the slice of that account. Personal values without an
/// owner belong to the first account of the device ([OwnedBox.ownsBare]).
abstract final class AppMetaExport {
  static const _scopes = 'scopes';

  /// Marks of the device that hold the id of an account.
  static const _marks = <String>{
    ...GuestDataClaim.installMetaKeys,
    ...JournalStore.metaFlagKeys,
    'entitlementAdoptedBy',
  };

  /// Values of a person that older layouts keep at the top level.
  static const _personal = <String>{
    'userProfile',
    'isPremium',
    'subscriptionTier',
    'subscriptionProductId',
  };

  static bool _isPersonal(String key) =>
      PersonalMetaBox.personalKeys.contains(key) ||
      _personal.contains(key) ||
      key.startsWith('premium');

  static Map<String, dynamic> of(Map<dynamic, dynamic> meta, String scope) {
    final ownsBare = OwnedBox.ownsBare(scope);
    return {
      for (final MapEntry(key: k, :value) in meta.entries)
        if (k == _scopes)
          _scopes: {
            if (value is Map && value.containsKey(scope)) scope: value[scope],
          }
        else if (_marks.contains(k))
          '$k': _mark(value, scope)
        else if (ownsBare || !_isPersonal('$k'))
          '$k': value,
    };
  }

  /// A mark without the id in it, unless it is the one of [scope].
  static Object? _mark(Object? value, String scope) => switch (value) {
    String() when value != scope && value != ScopeService.guestScope => null,
    Map() => {
      for (final e in value.entries)
        if (e.key != GuestDataClaim.ownerField || e.value == scope)
          '${e.key}': e.value,
    },
    _ => value,
  };
}
