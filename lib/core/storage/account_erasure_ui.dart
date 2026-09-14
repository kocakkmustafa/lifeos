import 'package:flutter/foundation.dart';

/// Content-free state outside the private provider/widget tree being erased.
/// A retry retains only the explicit wipe operation, never a private UI model.
@immutable
class AccountErasureUiState {
  const AccountErasureUiState({
    this.busy = false,
    this.failed = false,
    this.generation = 0,
    this.retry,
  });
  final bool busy;
  final bool failed;
  final int generation;
  final Future<void> Function()? retry;
}

abstract final class AccountErasureUi {
  static final state = ValueNotifier(const AccountErasureUiState());
  static int _holds = 0;
  static bool? _result;

  /// Account deletion keeps the private tree detached through auth sign-out.
  static void hold() => _holds++;
  static void release() {
    _holds--;
    final result = _result;
    if (_holds == 0 && result != null) finish(result);
  }

  static void begin(Future<void> Function() retry) {
    _result = null;
    state.value = AccountErasureUiState(
      busy: true,
      generation: state.value.generation + 1,
      retry: retry,
    );
  }

  static void finish(bool success) {
    _result = success;
    if (_holds != 0) return;
    state.value = AccountErasureUiState(
      failed: !success,
      generation: state.value.generation,
      retry: success ? null : state.value.retry,
    );
  }

  @visibleForTesting
  static void resetForTesting() {
    _holds = 0;
    _result = null;
    state.value = const AccountErasureUiState();
  }
}
