/// L2-190 — the separate consent of an account to send the texts the search
/// may read to an outside meaning service. It is its own decision, apart
/// from every consent purpose of the consent center, stored per owner in the
/// personal meta of the owner's scope (encrypted box `app_meta_personal`).
///
/// Absent, unreadable, a closed box, the guest, a consent given to an older
/// text, or one given on another phone all mean off.
library;

import 'package:hive_ce/hive.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/data/search/meaning_phone_mark.dart';

/// Personal meta key. Value: `{'v': <text version>, 'granted': bool,
/// 'at': <ISO time>, 'forget': bool, 'phone': <mark>}`; `forget` is true while
/// the service has not confirmed the deletion asked for by a withdrawal;
/// `phone` (only in a consent) is the mark of the phone it was given on.
const String meaningConsentKey = 'meaning_consent';

/// Version of the consent text shown now. A consent given to another
/// version does not count: the person is asked again.
const String meaningConsentVersion = 'meaning-v1';

class MeaningConsentStore {
  const MeaningConsentStore({
    this.read = PersonalMetaBox.read,
    this.write = PersonalMetaBox.write,
    this.isOpen = _boxOpen,
    this.ensureOpen = PersonalMetaBox.ensureOpen,
    this.clock = DateTime.now,
    this.phone = MeaningPhoneMark.current,
    this.ensurePhone = MeaningPhoneMark.ensure,
  });

  /// [PersonalMetaBox.read]; tests give their own.
  final Map<String, dynamic> Function({String? scope}) read;

  /// [PersonalMetaBox.write]; tests give their own.
  final Future<void> Function(Map<String, dynamic> data, {String? scope}) write;

  /// Whether the box is open; closed reads as off.
  final bool Function() isOpen;

  final DateTime Function() clock;

  /// Asked when the box is closed; false = it does not open now.
  final Future<bool> Function() ensureOpen;

  /// The mark of this phone; null = none, or not known yet.
  final String? Function() phone;

  /// The mark of this phone, made when there is none; throws when it cannot
  /// be kept.
  final Future<String> Function() ensurePhone;

  static bool _boxOpen() => Hive.isBoxOpen(PersonalMetaBox.boxName);

  /// True only when the account of [scope] consented to the text of now, on
  /// this phone. Never throws.
  bool granted({required String scope}) {
    if (scope == ScopeService.guestScope) return false;
    try {
      if (!isOpen()) return false;
      final v = read(scope: scope)[meaningConsentKey];
      return v is Map &&
          v['v'] == meaningConsentVersion &&
          v['granted'] == true &&
          _givenHere(v['phone']);
    } catch (_) {
      return false;
    }
  }

  bool _givenHere(Object? mark) =>
      mark is String && mark.isNotEmpty && mark == phone();

  /// True while the service has not confirmed the deletion asked for by a
  /// withdrawal of the account of [scope]. Never throws.
  bool forgetPending({required String scope}) {
    if (scope == ScopeService.guestScope) return false;
    try {
      if (!isOpen()) return false;
      final v = read(scope: scope)[meaningConsentKey];
      return v is Map && v['forget'] == true;
    } catch (_) {
      return false;
    }
  }

  /// Stores the consent of now, for this phone. A deletion still owed by the
  /// service stays marked. Throws, with nothing stored, when the mark of this
  /// phone cannot be kept.
  Future<void> grant({required String scope}) async {
    if (!isOpen()) await ensureOpen();
    final mark = await ensurePhone();
    await _write(scope, {
      'v': meaningConsentVersion,
      'granted': true,
      'at': clock().toUtc().toIso8601String(),
      'forget': forgetPending(scope: scope),
      'phone': mark,
    });
  }

  /// Stores the withdrawal, with the deletion at the service marked as owed
  /// until [forgotten] is called: a stop in between does not lose it.
  /// Returns the time stored, which names this withdrawal.
  Future<String> withdraw({required String scope}) async {
    final at = clock().toUtc().toIso8601String();
    // A withdrawal is never refused because the box was closed.
    if (!isOpen()) await ensureOpen();
    await _write(scope, {
      'v': meaningConsentVersion,
      'granted': false,
      'at': at,
      'forget': true,
    });
    return at;
  }

  /// The service confirmed the deletion asked for by the withdrawal stored
  /// at [withdrawnAt]. A later withdrawal keeps its own mark.
  Future<void> forgotten({
    required String scope,
    required String withdrawnAt,
  }) async {
    final v = _value(scope);
    if (v == null || v['forget'] != true || v['at'] != withdrawnAt) return;
    await _write(scope, {...v, 'forget': false});
  }

  /// Time of the withdrawal whose deletion is still owed; null when none.
  String? owedSince({required String scope}) {
    final v = _value(scope);
    return v != null && v['forget'] == true && v['at'] is String
        ? v['at'] as String
        : null;
  }

  /// True when the account of [scope] consented to any text version, also
  /// an older one, or on another phone: it can still withdraw.
  bool grantedAnyVersion({required String scope}) {
    if (scope == ScopeService.guestScope) return false;
    try {
      if (!isOpen()) return false;
      final v = read(scope: scope)[meaningConsentKey];
      return v is Map && v['granted'] == true;
    } catch (_) {
      return false;
    }
  }

  Map<String, dynamic>? _value(String scope) {
    try {
      final v = read(scope: scope)[meaningConsentKey];
      return v is Map ? Map<String, dynamic>.from(v) : null;
    } catch (_) {
      return null;
    }
  }

  Future<void> _write(String scope, Map<String, dynamic> value) async {
    if (scope == ScopeService.guestScope) {
      throw StateError('The guest has no meaning consent.');
    }
    // [PersonalMetaBox.write] opens the box itself, and throws without the
    // data key (nothing written).
    await write({meaningConsentKey: value}, scope: scope);
  }
}
