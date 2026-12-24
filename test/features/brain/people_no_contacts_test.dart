// L2-083 — people come only from what the person wrote and chose; the app
// has no way to read the address book: no contacts package, no contacts
// permission on either platform, no contacts call in the code.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  final contacts = RegExp(
    r'contacts_service|flutter_contacts|fast_contacts|contacts_plus'
    r'|READ_CONTACTS|WRITE_CONTACTS|NSContactsUsageDescription'
    r'|CNContactStore|ContactsContract|Permission\.contacts',
  );

  test('no contacts package or permission in the app', () {
    for (final path in [
      'pubspec.yaml',
      'pubspec.lock',
      'ios/Runner/Info.plist',
      'android/app/src/main/AndroidManifest.xml',
    ]) {
      final f = File(path);
      expect(f.existsSync(), isTrue, reason: path);
      expect(contacts.hasMatch(f.readAsStringSync()), isFalse, reason: path);
    }
  });

  test('no contacts call in the code', () {
    final hits = [
      for (final dir in ['lib', 'ios/Runner', 'android/app/src/main'])
        for (final f in Directory(dir).listSync(recursive: true))
          if (f is File &&
              RegExp(r'\.(dart|swift|kt|java|m)$').hasMatch(f.path) &&
              contacts.hasMatch(f.readAsStringSync()))
            f.path,
    ];
    expect(hits, isEmpty);
  });
}
