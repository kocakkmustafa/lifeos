import 'dart:async';
import 'dart:convert';
import 'dart:ffi';
import 'dart:io' show Platform;
import 'dart:isolate';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:lifeos/core/services/app_health_logger.dart';
import 'package:lifeos/core/storage/backup_lifecycle.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos_rust/lifeos_rust.dart';

/// `version` in `rust/crate/Cargo.toml` (kept equal by `rust/crate/tests/gate.rs`).
/// Raise both when a bridge function changes its result, its signature or a type
/// it carries. The bridge's own content hash covers the function names only.
const String kRustCoreVersion = '0.2.0';

enum RustCoreState {
  idle,
  starting,
  ready,

  /// This platform ships no library (macOS, Linux, `flutter test`).
  unsupported,

  /// The file is missing, damaged or built for another processor.
  notLoaded,

  /// A library was loaded, but it does not belong to this app version.
  wrongVersion,

  /// Loading did not end in time.
  timeout,
  failed,
}

/// Loads the Rust core (LIFE-204) and decides who calculates: Rust when it
/// answered with the right version, the existing Dart code in every other case.
///
/// Nothing here throws or delays the start. The state belongs to one isolate:
/// a background isolate that never called [start] uses the Dart code. One that
/// wants Rust starts its own [RustCore.inHelper].
class RustCore {
  RustCore({
    String? library,
    this.limit = const Duration(seconds: 3),
    this.log,
    this._preload = _preloadInBackground,
    this._connect = _connectBridge,
  }) : _library = library ?? _packagedLibrary;

  /// For a background isolate: [library] is the one [running] already loaded
  /// into this process, so nothing has to be loaded ahead.
  RustCore.inHelper(String library, {void Function(String message)? log})
    : this(library: library, log: log, preload: _alreadyLoaded);

  /// The core that is ready on this isolate, or null: then Dart calculates.
  static RustCore? get running => _running;
  static RustCore? _running;

  final Duration limit;

  /// Receives the reason for a fallback: state and error type, never a message
  /// or a value, because both can contain what the user wrote.
  final void Function(String message)? log;

  final String? _library;
  final Future<void> Function(String library) _preload;
  final Future<void> Function(String library) _connect;

  RustCoreState _state = RustCoreState.idle;
  Future<RustCoreState>? _start;
  bool _callFailureLogged = false;

  RustCoreState get state => _state;

  /// The library this core loads; null where the platform ships none.
  String? get library => _library;

  /// Repeated calls share the first attempt, also after a failure.
  Future<RustCoreState> start() => _start ??= _run();

  /// The result of [rust] when the core is ready. The result of [dart] when it
  /// is not, or when [rust] throws (a Rust panic arrives as an exception).
  /// Only for synchronous bridge functions: a later error of a `Future` would
  /// pass by unseen.
  T use<T>({required T Function() rust, required T Function() dart}) {
    if (_state != RustCoreState.ready) return dart();
    try {
      return rust();
    } catch (e) {
      if (!_callFailureLogged) {
        _callFailureLogged = true;
        report('Rust call failed, Dart result used (${e.runtimeType})');
      }
      return dart();
    }
  }

  Future<RustCoreState> _run() async {
    final library = _library;
    if (library == null) return _state = RustCoreState.unsupported;
    _state = RustCoreState.starting;
    try {
      await _preload(library).timeout(limit);
      await _connect(library).timeout(limit);
      _running = this;
      return _state = RustCoreState.ready;
    } catch (e) {
      _state = switch (e) {
        TimeoutException() => RustCoreState.timeout,
        RustCoreException(:final state) => state,
        _ => RustCoreState.failed,
      };
      final cause = e is RustCoreException ? e.cause : e.runtimeType;
      report('Rust core not in use, Dart code active: ${_state.name} ($cause)');
      return _state;
    }
  }

  /// Hands a reason for a fallback to [log].
  void report(String message) {
    try {
      log?.call(message);
    } catch (_) {
      // A broken log must not break the start.
    }
  }

  static String? get _packagedLibrary {
    if (Platform.isAndroid) return 'liblifeos_rust.so';
    if (Platform.isIOS) return 'lifeos_rust.framework/lifeos_rust';
    return null;
  }

  static Future<void> _alreadyLoaded(String _) async {}

  static Future<void> _preloadInBackground(String library) =>
      Isolate.run(() => preloadLibrary(library));

  static Future<void> _connectBridge(String library) async {
    // A second instance (rebuilt provider container) finds the bridge running.
    if (!rustBridgeRunning) {
      final ExternalLibrary opened;
      try {
        opened = ExternalLibrary.open(library);
      } catch (e) {
        throw RustCoreException(RustCoreState.notLoaded, e.runtimeType);
      }
      try {
        await RustLib.init(externalLibrary: opened);
      } catch (e) {
        // Missing bridge functions (ArgumentError) or another content hash.
        throw RustCoreException(RustCoreState.wrongVersion, e.runtimeType);
      }
    }
    if (!coreInfo().startsWith('lifeos_rust $kRustCoreVersion ')) {
      throw const RustCoreException(RustCoreState.wrongVersion, StateError);
    }
  }
}

class RustCoreException implements Exception {
  const RustCoreException(this.state, this.cause);

  final RustCoreState state;
  final Type cause;
}

/// Loads [library] with the system's own `dlopen` and ignores the outcome; the
/// verdict comes from the bridge, which then opens a library already in memory.
///
/// `DynamicLibrary.open` cannot be used for this: it stops every isolate until
/// it returns, so a hanging library would freeze the screen even from a helper
/// isolate (measured: 4.3 s for a library that needs 4 s). A call through FFI
/// does not.
///
/// Returns whether the system loaded it, for the test only: a refusal here must
/// not switch off a library that the bridge could still open.
@visibleForTesting
bool preloadLibrary(String library) {
  final process = DynamicLibrary.process();
  final malloc = process
      .lookupFunction<
        Pointer<Uint8> Function(Size),
        Pointer<Uint8> Function(int)
      >('malloc');
  final free = process
      .lookupFunction<
        Void Function(Pointer<Uint8>),
        void Function(Pointer<Uint8>)
      >('free');
  final dlopen = process
      .lookupFunction<
        Pointer<Void> Function(Pointer<Uint8>, Int),
        Pointer<Void> Function(Pointer<Uint8>, int)
      >('dlopen');
  const lazy = 1; // RTLD_LAZY, the same value on iOS, Android, macOS and Linux
  final path = utf8.encode(library);
  final name = malloc(path.length + 1);
  if (name == nullptr) return false;
  name.asTypedList(path.length + 1)
    ..setAll(0, path)
    ..[path.length] = 0;
  final handle = dlopen(name, lazy);
  free(name);
  return handle != nullptr;
}

/// How often a waiting reason looks whether the health log is open.
const Duration kRustCoreLogRetry = Duration(seconds: 1);

/// The core starts while the storage is still closed, and a closed health log
/// drops entries without a word. A reason therefore waits until it can be kept.
final rustCoreProvider = Provider<RustCore>((ref) {
  final waiting = <String>[];
  Timer? timer;
  var disposed = false;

  void flush() {
    // Do not write into, or create, a log that is being erased.
    if (!HiveService.isInitialized || BackupLifecycle.isWiping) return;
    timer?.cancel();
    timer = null;
    final logger = ref.read(appHealthLoggerProvider);
    for (final message in waiting) {
      logger.logWarn('rust_core', message);
    }
    waiting.clear();
  }

  ref.onDispose(() {
    disposed = true;
    timer?.cancel();
  });
  return RustCore(
    log: (message) {
      if (disposed) return;
      waiting.add(message);
      flush();
      if (waiting.isNotEmpty) {
        timer ??= Timer.periodic(kRustCoreLogRetry, (_) => flush());
      }
    },
  );
});
