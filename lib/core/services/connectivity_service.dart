import 'dart:async';

import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter/foundation.dart' show visibleForTesting;
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// Bağlantı durumu — wifi / mobile / yok.
enum ConnectivityState { online, offline }

/// İnternet bağlantısı izleyicisi. Supabase çağrıları, bulut sync ve AI
/// servisleri kullanmadan önce bu provider'ı dinleyerek offline durumunda
/// graceful fallback yapılabilir.
class ConnectivityService {
  ConnectivityService._();

  static final _connectivity = Connectivity();
  static final _controller = StreamController<ConnectivityState>.broadcast();
  static ConnectivityState _current = ConnectivityState.online;
  static StreamSubscription<List<ConnectivityResult>>? _subscription;

  /// Mevcut durum (anlık).
  static ConnectivityState get current => _current;

  /// Stream halinde değişiklikler.
  static Stream<ConnectivityState> get stream => _controller.stream;

  /// Sadece bool kontrol için yardımcı.
  static bool get isOnline => _current == ConnectivityState.online;
  static bool get isOffline => _current == ConnectivityState.offline;

  /// Uygulama başlangıcında çağrılır. Başlangıç durumunu okur ve
  /// stream subscription'ı başlatır.
  static Future<void> init() async {
    try {
      final results = await _connectivity.checkConnectivity();
      _current = stateFromResults(results);
    } catch (_) {
      _current = ConnectivityState.online; // assume online if check fails
    }

    _subscription?.cancel();
    _subscription = _connectivity.onConnectivityChanged.listen((results) {
      final next = stateFromResults(results);
      if (next != _current) {
        _current = next;
        _controller.add(next);
      }
    }, onError: (_) {});
  }

  /// Cleanup.
  static Future<void> dispose() async {
    await _subscription?.cancel();
    await _controller.close();
  }

  /// Offline only when the platform reports no transport at all. `vpn`,
  /// `other` and `bluetooth` are real connections: the iOS Simulator and VPN
  /// setups report `other`/`vpn` while online, which used to raise a false
  /// "offline" banner.
  @visibleForTesting
  static ConnectivityState stateFromResults(List<ConnectivityResult> r) {
    if (r.isEmpty || r.every((c) => c == ConnectivityResult.none)) {
      return ConnectivityState.offline;
    }
    return ConnectivityState.online;
  }
}

/// Riverpod stream provider — UI'da `ref.watch(connectivityProvider)` ile kullan.
final connectivityProvider = StreamProvider<ConnectivityState>((ref) async* {
  yield ConnectivityService.current;
  yield* ConnectivityService.stream;
});
