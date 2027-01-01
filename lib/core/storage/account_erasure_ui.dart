import 'package:flutter/foundation.dart';

/// Content-free state outside the private provider/widget tree being erased.
/// A retry retains only the explicit wipe operation, never a private UI model.
@immutable
class AccountErasureUiState {
  const AccountErasureUiState({
    this.busy = false,
    this.failed = false,
    this.remoteDeletionUnconfirmed = false,
    this.generation = 0,
    this.retry,
    this.eraseAll,
  });
  final bool busy;
  final bool failed;

  /// Outcome only: no error, account identity, token, or receipt survives erasure.
  final bool remoteDeletionUnconfirmed;
  final int generation;
  final Future<void> Function()? retry;

  /// Erases everything the app has on this phone. Only there when the records
  /// of a deleted account could not be erased on their own; runs only when the
  /// person chooses it.
  final Future<void> Function()? eraseAll;
}

abstract final class AccountErasureUi {
  static final state = ValueNotifier(const AccountErasureUiState());
  static int _holds = 0;
  static bool? _result;
  static bool _remoteDeletionUnconfirmed = false;
  static Future<void> Function()? _eraseAll;

  /// Account deletion keeps the private tree detached through auth sign-out.
  static void hold() {
    if (_holds == 0) {
      _result = null;
      _remoteDeletionUnconfirmed = false;
    }
    _holds++;
  }

  /// Recorded before local erasure, but presented only after its outcome.
  static void recordRemoteDeletionResult({required bool succeeded}) {
    _remoteDeletionUnconfirmed = !succeeded;
  }

  /// Offered with the failure of the running attempt, never beyond it.
  static void offerEraseAll(Future<void> Function() eraseAll) {
    _eraseAll = eraseAll;
  }

  static void release() {
    _holds--;
    final result = _result;
    if (_holds == 0 && result != null) finish(result);
  }

  static void begin(Future<void> Function() retry) {
    _result = null;
    _eraseAll = null;
    state.value = AccountErasureUiState(
      busy: true,
      remoteDeletionUnconfirmed: _remoteDeletionUnconfirmed,
      generation: state.value.generation + 1,
      retry: retry,
    );
  }

  static void finish(bool success) {
    _result = success;
    if (_holds != 0) return;
    state.value = AccountErasureUiState(
      failed: !success,
      remoteDeletionUnconfirmed: _remoteDeletionUnconfirmed,
      generation: state.value.generation,
      retry: success ? null : state.value.retry,
      eraseAll: success ? null : _eraseAll,
    );
  }

  static void acknowledgeRemoteDeletionNotice() {
    if (state.value.busy || state.value.failed) return;
    _remoteDeletionUnconfirmed = false;
    state.value = AccountErasureUiState(generation: state.value.generation);
  }

  @visibleForTesting
  static void resetForTesting() {
    _holds = 0;
    _result = null;
    _remoteDeletionUnconfirmed = false;
    _eraseAll = null;
    state.value = const AccountErasureUiState();
  }
}
