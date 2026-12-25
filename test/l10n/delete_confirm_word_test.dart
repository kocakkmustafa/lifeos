// The account deletion dialog compares what the person types with
// settingsDeleteConfirmWord. The prompt must quote exactly that word in every
// language, otherwise following the prompt can never delete the account.
import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

void main() {
  test('the delete prompt quotes the word the dialog compares with', () {
    final files = Directory('lib/l10n').listSync().whereType<File>().where(
      (f) => RegExp(r'app_[A-Za-z0-9_]+\.arb$').hasMatch(f.path),
    );
    expect(files.length, 17);
    for (final f in files) {
      final arb = jsonDecode(f.readAsStringSync()) as Map<String, dynamic>;
      final word = arb['settingsDeleteConfirmWord'] as String;
      final prompt = arb['settingsDeleteConfirmPrompt'] as String;
      expect(word.trim(), isNotEmpty, reason: f.path);
      expect(prompt, contains(word), reason: f.path);
    }
  });
}
