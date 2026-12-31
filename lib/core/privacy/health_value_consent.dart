/// L2-173 — the consent asked before a health value the person gives is kept.
///
/// Asked where the values are saved, not on one screen: the chat, the day
/// screens, the mood card and an import all end in the same few writers, and
/// each of them calls [HealthValueConsent.require]. Deleting and taking back
/// need no consent. The question itself (the sheet) and the record are bound
/// at the start of the app ([HealthValueConsent.gate], `lib/app/di/`).
library;

import 'dart:convert';

import 'package:lifeos/core/services/scope_service.dart';

/// Answers for one scope (`ScopeService`): an account's or the guest's.
abstract interface class HealthValueGate {
  /// The consent of [scope] stands now.
  bool allows(String scope);

  /// Asks the person; true when the consent of [scope] stands afterwards.
  /// Says to the person that nothing was saved when it does not.
  Future<bool> ask(String scope);
}

/// The person did not agree: the health value was not saved, and they were
/// told so. Nothing else of the app is concerned.
final class HealthValueNotAllowed implements Exception {
  const HealthValueNotAllowed();
  @override
  String toString() => 'HealthValueNotAllowed';
}

/// Error text of a gate write refused for the same reason.
const kHealthValueNotAllowed = 'health_consent';

abstract final class HealthValueConsent {
  /// Null before the start of the app bound it (and in tests of one store):
  /// nothing is asked then.
  static HealthValueGate? gate;

  /// True while a new health value of [scope] may not be saved yet.
  static bool blocks(String scope) => !(gate?.allows(scope) ?? true);

  /// Asks when it is needed; false: the value must not be saved.
  static Future<bool> given([String? scope]) async {
    final of = scope ?? ScopeService.currentScope();
    if (!blocks(of)) return true;
    final asked = gate;
    return asked == null || await asked.ask(of) && !blocks(of);
  }

  /// [given], or throws [HealthValueNotAllowed].
  static Future<void> require([String? scope]) async {
    if (!await given(scope)) throw const HealthValueNotAllowed();
  }

  /// [save] after [require]. While the consent stands [save] starts at once,
  /// so writers keep the order in which they were called.
  static Future<T> guard<T>(Future<T> Function() save, [String? scope]) {
    final of = scope ?? ScopeService.currentScope();
    return blocks(of) ? require(of).then((_) => save()) : save();
  }

  /// [save], or [refused] when the person did not agree (they were told).
  static Future<T> orElse<T>(T refused, Future<T> Function() save) async {
    try {
      return await save();
    } on HealthValueNotAllowed {
      return refused;
    }
  }

  /// Whether [after] holds an element that [before] does not hold exactly so.
  /// A list that only lost elements brings no new value.
  static bool addsTo(Object? before, Object? after) {
    if (after is! List) return true;
    final had = {
      if (before is List)
        for (final e in before) jsonEncode(e),
    };
    return after.any((e) => !had.contains(jsonEncode(e)));
  }
}
