import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/l10n/app_localizations.dart';

const _expected = {
  'en':
      "Couldn't load the model. Check available device memory. New downloads need a network connection, download consent, and a verified Hugging Face credential. You can try again.",
  'tr':
      'Model yüklenemedi. Kullanılabilir cihaz belleğini kontrol et. Yeni indirmeler ağ bağlantısı, indirme onayı ve doğrulanmış Hugging Face kimlik bilgisi gerektirir. Tekrar deneyebilirsin.',
};

void main() {
  for (final locale in ['en', 'tr']) {
    test(
      'download failure states all new-download conditions $locale',
      () async {
        final l10n = await AppLocalizations.delegate.load(Locale(locale));
        final arb =
            jsonDecode(File('lib/l10n/app_$locale.arb').readAsStringSync())
                as Map<String, dynamic>;

        expect(l10n.brainSettingsDownloadFailed, _expected[locale]);
        expect(arb['brainSettingsDownloadFailed'], _expected[locale]);
      },
    );

    test(
      'download failure does not restrict credentials to a subset $locale',
      () async {
        final l10n = await AppLocalizations.delegate.load(Locale(locale));
        final arb =
            jsonDecode(File('lib/l10n/app_$locale.arb').readAsStringSync())
                as Map<String, dynamic>;

        for (final copy in [
          l10n.brainSettingsDownloadFailed,
          arb['brainSettingsDownloadFailed'] as String,
        ]) {
          expect(copy, isNot(contains('embedder')));
          expect(copy, isNot(contains('1B')));
        }
      },
    );
  }
}
