import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/services/connectivity_service.dart';

void main() {
  ConnectivityState state(List<ConnectivityResult> r) =>
      ConnectivityService.stateFromResults(r);

  test('real transports are online', () {
    for (final c in [
      ConnectivityResult.wifi,
      ConnectivityResult.mobile,
      ConnectivityResult.ethernet,
    ]) {
      expect(state([c]), ConnectivityState.online, reason: '$c');
    }
  });

  test('vpn, other and bluetooth are online (no false offline banner)', () {
    // The iOS Simulator and VPN setups report these while the network works.
    for (final c in [
      ConnectivityResult.vpn,
      ConnectivityResult.other,
      ConnectivityResult.bluetooth,
    ]) {
      expect(state([c]), ConnectivityState.online, reason: '$c');
    }
    expect(
      state([ConnectivityResult.none, ConnectivityResult.vpn]),
      ConnectivityState.online,
    );
  });

  test('only "none" or an empty report is offline', () {
    expect(state([ConnectivityResult.none]), ConnectivityState.offline);
    expect(state(const []), ConnectivityState.offline);
  });
}
