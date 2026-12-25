/// L2-190 — the separate consent of an account to send the texts the search
/// may read to an outside meaning service. It is its own decision, apart
/// from every consent purpose of the consent center, stored per owner in the
/// personal meta of the owner's scope (encrypted box `app_meta_personal`).
///
/// Absent, unreadable, a closed box, the guest, or a consent given to an
/// older text all mean off.
library;

import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';

/// Personal meta key. Value: `{'v': <text version>, 'granted': bool,
/// 'at': <ISO time>}`.
const String meaningConsentKey = 'meaning_consent';

/// Version of the consent text shown now. A consent given to another
/// version does not count: the person is asked again.
const String meaningConsentVersion = 'meaning-v1';

class MeaningConsentStore {
  const MeaningConsentStore({
    this.read = PersonalMetaBox.read,
    this.write = PersonalMetaBox.write,
    this.isOpen = _boxOpen,
    this.clock = DateTime.now,
  });

  /// [PersonalMetaBox.read]; tests give their own.
  final Map<String, dynamic> Function({String? scope}) read;

  /// [PersonalMetaBox.write]; tests give their own.
  final Future<void> Function(Map<String, dynamic> data, {String? scope}) write;

  /// Whether the box is open; closed reads as off.
  final bool Function() isOpen;

  final DateTime Function() clock;

  static bool _boxOpen() => Hive.isBoxOpen(PersonalMetaBox.boxName);

  /// True only when the account of [scope] consented to the text of now.
  /// Never throws.
  bool granted({required String scope}) {
    if (scope == ScopeService.guestScope) return false;
    try {
      if (!isOpen()) return false;
      final v = read(scope: scope)[meaningConsentKey];
      return v is Map &&
          v['v'] == meaningConsentVersion &&
          v['granted'] == true;
    } catch (_) {
      return false;
    }
  }

  Future<void> grant({required String scope}) => _set(true, scope);

  Future<void> withdraw({required String scope}) => _set(false, scope);

  Future<void> _set(bool value, String scope) async {
    if (scope == ScopeService.guestScope) {
      throw StateError('The guest has no meaning consent.');
    }
    // [PersonalMetaBox.write] opens the box itself, and throws without the
    // data key (nothing written).
    await write({
      meaningConsentKey: {
        'v': meaningConsentVersion,
        'granted': value,
        'at': clock().toUtc().toIso8601String(),
      },
    }, scope: scope);
  }
}
