import 'package:hive_ce/hive.dart';

import 'package:lifeos/core/security/encrypted_box_opener.dart';

/// LIFE-234: `EncryptedBoxOpener` anahtar yokken kutuyu düz metin AÇMAZ.
/// Keychain'siz test ortamında EncryptedBoxOpener'a dolaylı yaslanan testler
/// setUp'ta bunu çağırır; tearDown'da [clearTestBoxCipher].
void useTestBoxCipher() {
  EncryptedBoxOpener.debugCipherProvider = () async =>
      HiveAesCipher(List<int>.generate(32, (i) => i * 7 % 256));
}

void clearTestBoxCipher() {
  EncryptedBoxOpener.debugCipherProvider = null;
}
