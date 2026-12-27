/// L2-190 — accounts whose records leave this phone while the outside
/// meaning service may still hold their texts. The withdrawal's own mark
/// lives in the consent record of the owner; an erasure takes that record
/// away, so the owed deletion is kept here until the service confirms it.
///
/// Only the owner key is kept (`acct:<account>`), in the plain preferences,
/// because the encrypted boxes and their key go with a device wipe. Nothing
/// is ever written for an account that never agreed.
library;

import 'package:flutter/foundation.dart';
import 'package:hive_ce/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/core/search/meaning/meaning_switch.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/personal_meta_box.dart';
import 'package:lifeos/core/storage/record_erasure_hook.dart';
import 'package:lifeos/data/search/meaning_consent_store.dart';

abstract final class MeaningForgetDebts {
  /// Survives a device wipe (`PrivatePreferencesErasure`).
  static const String preferenceKey = 'meaning_forget_owed';

  /// An unreadable consent counts as given only while a service is bound.
  @visibleForTesting
  static bool serviceBound = kMeaningSearch && kMeaningRemote;

  /// Not on the disk yet: written with the next change, asked for anyway.
  static final Set<String> _unsaved = {};

  /// How often a deletion was noted for an account in this process: one noted
  /// while the service answers an earlier request is not settled by it.
  static final Map<String, int> _times = {};

  static const Duration _limit = Duration(seconds: 5);

  /// Before the records of [scope] are erased. Never throws and never holds
  /// the erasure up for long.
  static Future<void> noteOwner(String scope) => _note(() => [scope]);

  /// Before the whole device is erased: every owner with a record here.
  static Future<void> noteAll() =>
      _note(() => {...ownersWithRecord(), ?ScopeService.currentUserId()});

  /// Accounts a deletion is owed for, whose records are gone, each with the
  /// mark [paid] needs.
  static Future<Map<String, int>> read() async => {
    for (final account in await _owed()) account: _times[account] ?? 0,
  };

  static Future<Set<String>> _owed() async {
    final prefs = await SharedPreferences.getInstance();
    return {...?prefs.getStringList(preferenceKey), ..._unsaved};
  }

  /// The service confirmed the deletion for [account] that was read with
  /// [mark]. One noted since stays owed.
  static Future<void> paid(String account, int mark) => _serial(() async {
    final rest = (await _owed()).difference({account});
    if ((_times[account] ?? 0) != mark) return;
    _unsaved.removeAll({account});
    await _store(rest);
  });

  /// One change of the list at a time: none is lost to another.
  static Future<void> _tail = Future<void>.value();

  static Future<void> _serial(Future<void> Function() body) {
    final next = _tail.then((_) => body());
    _tail = next.then<void>((_) {}, onError: (Object _) {});
    return next;
  }

  /// Owners (scopes) with a meaning consent record in the open box.
  static List<String> ownersWithRecord() {
    try {
      if (!Hive.isBoxOpen(PersonalMetaBox.boxName)) return const [];
      const end = '::$meaningConsentKey';
      return [
        for (final k in PersonalMetaBox.store.openKeys)
          if (k is String && k.endsWith(end))
            k.substring(0, k.length - end.length),
      ];
    } catch (_) {
      return const [];
    }
  }

  static Future<void> _note(Iterable<String> Function() scopes) async {
    try {
      final owed = {
        for (final scope in scopes())
          if (scope != ScopeService.guestScope && _mayHold(scope))
            RecordErasureHook.ownerRefOfScope(scope),
      };
      if (owed.isEmpty) return;
      _unsaved.addAll(owed);
      for (final account in owed) {
        _times[account] = (_times[account] ?? 0) + 1;
      }
      await _serial(() async => _store(await _owed())).timeout(_limit);
    } catch (e) {
      debugPrint('MeaningForgetDebts: not stored: ${e.runtimeType}');
    }
  }

  static bool _mayHold(String scope) {
    try {
      if (!Hive.isBoxOpen(PersonalMetaBox.boxName)) return serviceBound;
      final v = PersonalMetaBox.read(scope: scope)[meaningConsentKey];
      return v is Map && (v['granted'] == true || v['forget'] == true);
    } catch (_) {
      return serviceBound;
    }
  }

  static Future<void> _store(Set<String> accounts) async {
    final prefs = await SharedPreferences.getInstance();
    final done = accounts.isEmpty
        ? await prefs.remove(preferenceKey)
        : await prefs.setStringList(preferenceKey, accounts.toList()..sort());
    if (!done) throw StateError('not persisted');
    _unsaved.removeAll(accounts);
  }

  /// A new process in a test.
  @visibleForTesting
  static void debugReset() {
    _unsaved.clear();
    _times.clear();
    _tail = Future<void>.value();
    serviceBound = kMeaningSearch && kMeaningRemote;
  }
}
