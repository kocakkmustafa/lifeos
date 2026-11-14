import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:lifeos/core/security/ios_simulator_keychain.dart';

void main() {
  test('-34018 is recognised as a keychain entitlement error', () {
    expect(
      isKeychainEntitlementError(
        'PlatformException(Unexpected security result code, Code: -34018, '
        'Message: x, -34018, null)',
      ),
      isTrue,
    );
    expect(isKeychainEntitlementError('BadPaddingException'), isFalse);
  });

  test('never engages on non-iOS hosts (device/release safety)', () async {
    expect(
      await iosSimulatorKeychainUnavailable(const FlutterSecureStorage()),
      isFalse,
    );
  });
}
