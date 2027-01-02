import 'dart:async';
import 'dart:convert';

import 'package:lifeos/core/privacy/consent_store.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/guest_data_claim.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/core/storage/journal_store.dart';
import 'package:lifeos/domain/consent/consent.dart';
import 'package:lifeos/domain/consent/consent_codec.dart';

/// What one trace says about an account on this phone.
enum TraceAnswer {
  /// Read in full: no account.
  nothing,

  /// An account is named.
  something,

  /// There, but not (or not wholly) in a form this version knows.
  unreadable,
}

typedef TraceReader = FutureOr<TraceAnswer> Function();

/// L2-225: did only the guest ever use this phone? A closed rule: every trace
/// has to answer [TraceAnswer.nothing]. An account, a record in an unknown
/// form, an error and an answer that does not come all mean "not proved".
/// A new trace belongs into the map its caller hands over; a test asks for
/// the unreadable form of each.
abstract final class GuestOnlyProof {
  static const limit = Duration(seconds: 20);

  static Future<bool> holds(
    Map<String, TraceReader> traces, {
    Duration within = limit,
  }) async {
    for (final read in traces.values) {
      try {
        final answer = await Future<TraceAnswer>.sync(read).timeout(within);
        if (answer != TraceAnswer.nothing) return false;
      } catch (_) {
        return false;
      }
    }
    return traces.isNotEmpty;
  }

  /// The marks of the install in `app_meta` that name an account.
  static Map<String, TraceReader> get marks => {
    // Written on the first start and kept by every erase: without it the
    // others are not all there.
    'version of the marks': () => _mark(
      'schemaVersion',
      (v) => v is int ? TraceAnswer.nothing : TraceAnswer.unreadable,
      needed: true,
    ),
    'first account': () => _mark(GuestDataClaim.metaKey, _firstAccount),
    // Written only together with a first account.
    'time of the first account': () =>
        _mark(GuestDataClaim.claimedAtKey, _anyMap),
    // Behind the age lock an account leaves this one alone.
    'account behind the lock': () => _mark(
      GuestDataClaim.behindLockKey,
      (v) => v == true ? TraceAnswer.something : TraceAnswer.unreadable,
    ),
    for (final key in [
      ...GuestDataClaim.legacyOwnerKeys,
      JournalStore.adoptedByKey,
      'entitlementAdoptedBy',
    ])
      key: () => _mark(key, _name),
    for (final key in [
      GuestDataClaim.brainLegacyMetaKey,
      GuestDataClaim.memoryLegacyMetaKey,
    ])
      key: () =>
          _mark(key, (v) => _name(v is Map ? v[GuestDataClaim.ownerField] : v)),
    'account slices': () => _mark('scopes', _slices),
  };

  /// What the consent record keeps, as it lies on the phone.
  static Map<String, TraceReader> get consents => {
    'consent events': () =>
        _stored(SecureSettingsConsentStore.recordsKey, _events),
    // A record that did not read when it was replaced.
    'consent events set aside': () => _stored(
      SecureSettingsConsentStore.unreadableKey,
      (_) => TraceAnswer.unreadable,
    ),
    'consent told to the server': () =>
        _stored(SecureSettingsConsentStore.syncedKey, _synced),
  };

  static TraceAnswer _mark(
    String key,
    TraceAnswer Function(Object?) read, {
    bool needed = false,
  }) {
    final meta = HiveService.readAppMeta(orThrow: true);
    if (meta == null) return TraceAnswer.unreadable;
    if (meta.containsKey(key)) return read(meta[key]);
    return needed ? TraceAnswer.unreadable : TraceAnswer.nothing;
  }

  static TraceAnswer _name(Object? value) => switch (value) {
    ScopeService.guestScope => TraceAnswer.nothing,
    String() => TraceAnswer.something,
    _ => TraceAnswer.unreadable,
  };

  static TraceAnswer _anyMap(Object? value) =>
      value is Map ? TraceAnswer.something : TraceAnswer.unreadable;

  static TraceAnswer _firstAccount(Object? value) {
    if (value is! Map) return TraceAnswer.unreadable;
    if (value.containsKey(GuestDataClaim.ownerField)) {
      return _name(value[GuestDataClaim.ownerField]);
    }
    // Without an owner only the note about the old journal is known.
    return value.keys.every((k) => k == GuestDataClaim.journalLegacyField)
        ? TraceAnswer.nothing
        : TraceAnswer.unreadable;
  }

  static TraceAnswer _slices(Object? value) {
    if (value is! Map || value.keys.any((k) => k is! String)) {
      return TraceAnswer.unreadable;
    }
    return value.keys.every((k) => k == ScopeService.guestScope)
        ? TraceAnswer.nothing
        : TraceAnswer.something;
  }

  static TraceAnswer _stored(String key, TraceAnswer Function(Object) read) {
    if (!HiveService.isSecureSettingsOpen) return TraceAnswer.unreadable;
    if (!HiveService.secureSettingKeys.contains(key)) {
      return TraceAnswer.nothing;
    }
    final value = HiveService.readSecureSetting(key);
    return value == null ? TraceAnswer.unreadable : read(value);
  }

  static TraceAnswer _events(Object raw) {
    final record = ConsentCodec.decodeWhole(raw);
    if (record == null) return TraceAnswer.unreadable;
    return record.accountIds(ConsentPurpose.values.toSet()).isEmpty
        ? TraceAnswer.nothing
        : TraceAnswer.something;
  }

  static TraceAnswer _synced(Object raw) {
    final Object? accounts = raw is String ? jsonDecode(raw) : null;
    if (accounts is! Map || accounts.values.any((v) => v is! String)) {
      return TraceAnswer.unreadable;
    }
    return accounts.isEmpty ? TraceAnswer.nothing : TraceAnswer.something;
  }
}
