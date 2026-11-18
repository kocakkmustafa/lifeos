// LIFE-UI-07: Ben ve Ayarlar dürüstlük + paywall değişmezlik.
//
//  - Paywall'da sabit fiyat yok; geri yükleme düğmesi ve yenilenme metni var;
//    devre dışı CTA opak zeminde (accentSoft yarı saydam).
//  - Ayarlar hub'ında serbest veri giriş alanı yok.
//  - Sohbet yazamayan alanlarda (profil, kişi, ayar) "Sohbette ..." vaadi yok.
//  - Ben ekranlarında 12 pt altı sabit yazı yok.
//  - Ayar alt ekranları Ben dok sekmesine bağlı.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:lifeos/app/shell/dock_sections.dart';

String _read(String p) => File(p).readAsStringSync();

String _stripComments(String s) => s
    .replaceAll(RegExp(r'/\*.*?\*/', dotAll: true), '')
    .split('\n')
    .map((l) => l.replaceFirst(RegExp(r'//.*$'), ''))
    .join('\n');

const _benScreens = [
  'lib/features/settings/settings_screen.dart',
  'lib/features/settings/appearance_preferences.dart',
  'lib/features/settings/language_controls.dart',
  'lib/features/settings/today_focus_screen.dart',
  'lib/features/settings/mentor_persona_screen.dart',
  'lib/features/settings/memory_facts_screen.dart',
  'lib/features/settings/mcp_connect_screen.dart',
  'lib/features/settings/user_profile_screen.dart',
  'lib/features/settings/your_data_screen.dart',
  'lib/features/privacy/privacy_data_screen.dart',
  'lib/features/legal/legal_screen.dart',
  'lib/features/health/widgets/health_connect_card.dart',
  'lib/features/paywall/paywall_screen.dart',
  'lib/features/paywall/entitlement_repair_banner.dart',
  'lib/features/paywall/premium_feature_gate.dart',
  'lib/features/backup_restore/backup_restore_screen.dart',
  'lib/features/export/export_screen.dart',
  'lib/features/import/presentation/import_screen.dart',
  'lib/features/archive_center/archive_center_screen.dart',
  'lib/features/diagnostics/diagnostics_screen.dart',
  'lib/features/diagnostics/support_summary_card.dart',
  'lib/features/health_logs/health_logs_screen.dart',
];

void main() {
  group('paywall', () {
    final src = _stripComments(
      _read('lib/features/paywall/paywall_screen.dart'),
    );
    final strings = _stripComments(
      _read('lib/shared/design/life_strings_ben_c.dart'),
    );

    test('sabit fiyat/para tutarı yok (yalnız mağaza değeri)', () {
      final price = RegExp(r'\d+[.,]\d{2}\s*(₺|TL|USD|EUR|€)|[₺€]\s*\d');
      for (final text in [src, strings]) {
        expect(price.hasMatch(text), isFalse);
      }
    });

    test('geri yükle düğmesi ve yenilenme/iptal metni var', () {
      expect(src, contains('_restorePurchases'));
      expect(src, contains('l10n.restorePurchases'));
      expect(src, contains('miscPaywallDisclaimerBody'));
      expect(src, contains('pw2OfferConfirmationNote'));
    });

    test('devre dışı CTA opak zemin (accentSoft yarı saydam)', () {
      expect(src, contains('disabledBackgroundColor: Color.alphaBlend('));
    });
  });

  group('ayarlar', () {
    test("hub'da serbest veri giriş alanı yok", () {
      final src = _read('lib/features/settings/settings_screen.dart');
      final hub = src.split('Future<void> _confirmSignOut').first;
      expect(hub.contains('TextField'), isFalse);
      expect(hub.contains('TextFormField'), isFalse);
    });

    test('sohbet yazamayan ekranlarda sohbet vaadi yok', () {
      for (final f in _benScreens) {
        final src = _stripComments(_read(f));
        expect(src.contains('LifeChatLink'), isFalse, reason: f);
        expect(src.contains('chatAdd'), isFalse, reason: f);
        expect(src.contains('chatFix'), isFalse, reason: f);
        expect(src.contains('chatReply'), isFalse, reason: f);
      }
      for (final f in [
        'life_strings_ben_a.dart',
        'life_strings_ben_b.dart',
        'life_strings_ben_c.dart',
        'life_strings_ben_d.dart',
      ]) {
        final src = _stripComments(_read('lib/shared/design/$f'));
        expect(src.contains('Sohbette'), isFalse, reason: f);
        expect(src.contains('in chat'), isFalse, reason: f);
      }
    });

    test('Ben ekranlarında 12 pt altı sabit yazı yok', () {
      final small = RegExp(r'fontSize:\s*(\d{1,2}(\.\d+)?)\b');
      for (final f in _benScreens) {
        for (final m in small.allMatches(_stripComments(_read(f)))) {
          expect(
            double.parse(m.group(1)!) >= 12,
            isTrue,
            reason: '$f: ${m.group(0)}',
          );
        }
      }
    });

    test('ayar alt ekranları Ben dok sekmesine bağlı', () {
      for (final p in [
        '/settings',
        '/settings/profile',
        '/settings/your-data',
        '/settings/privacy',
        '/settings/backup',
        '/settings/export',
        '/settings/import',
        '/settings/archive-center',
        '/settings/diagnostics',
        '/settings/ai-memory',
      ]) {
        expect(dockSectionForPath(p), 'me', reason: p);
      }
    });
  });
}
