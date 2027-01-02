import 'dart:async';

import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';

/// An explicit capability for one ID and one captured account lifetime.
/// Repositories accept this token instead of acquiring their own same-ID lock.
final class FinanceEntryWriteToken {
  FinanceEntryWriteToken._(this.id, this.scope, this._operation);

  final String id;
  final String scope;
  final BackupOperation _operation;
  bool _active = true;

  void check(String expectedId) {
    if (!_active || expectedId != id || scope != ScopeService.currentScope()) {
      throw const BackupOperationCancelled();
    }
    _operation.checkCurrent();
  }
}

/// Serializes only the same physical finance ID, across provider instances.
/// The lease is captured BEFORE waiting, so queued A work cannot become B work.
abstract final class FinanceEntryWriteLock {
  static final _tails = <String, Future<void>>{};
  static final Object _zoneKey = Object();

  /// Whether a write of any entry is under way or waits. The handover of the
  /// money entries (L2-229) asks it before it reads the old stores.
  static bool get anyHeld => _tails.isNotEmpty;

  static Future<T> run<T>(
    String id,
    Future<T> Function(FinanceEntryWriteToken token) action,
  ) {
    // This is explicit rejection, never an implicit/reentrant lock bypass.
    if (Zone.current[_zoneKey] == id) {
      return Future<T>.error(
        StateError('Reentrant finance write for the same ID'),
      );
    }
    final BackupOperation operation;
    try {
      operation = BackupLifecycle.begin();
    } catch (error, stack) {
      return Future<T>.error(error, stack);
    }
    final token = FinanceEntryWriteToken._(
      id,
      ScopeService.currentScope(),
      operation,
    );
    final previous = _tails[id] ?? Future<void>.value();
    final result = () async {
      try {
        await previous;
        token.check(id);
        final value = await runZoned(
          () => action(token),
          zoneValues: {_zoneKey: id},
        );
        token.check(id);
        return value;
      } finally {
        token._active = false;
        operation.close();
      }
    }();
    // A failed attempt releases the next waiter without swallowing its error.
    final tail = result.then<void>(
      (_) {},
      onError: (Object _, StackTrace _) {},
    );
    _tails[id] = tail;
    unawaited(
      tail.then((_) {
        if (identical(_tails[id], tail)) _tails.remove(id);
      }),
    );
    return result;
  }
}
