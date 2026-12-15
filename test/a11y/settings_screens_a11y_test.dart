// LIFE-019c: Ayarlar ve alt ekranları açık/koyu temada erişilebilirlik
// kılavuzları ve 2x metin ölçeğinde taşma yok. Ağ yok; geçici şifreli Hive,
// sahte sağlayıcılar. (SettingsScreen açık teması main_screens_a11y_test.dart'ta.)
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:hive_ce/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/app/di/provider_credential_providers.dart';
import 'package:lifeos/app/di/repository_providers.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/memory_facts_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/domain/ai/memory_fact.dart';
import 'package:lifeos/features/settings/mcp_connect_screen.dart';
import 'package:lifeos/features/settings/memory_facts_screen.dart';
import 'package:lifeos/features/settings/mentor_persona_screen.dart';
import 'package:lifeos/features/settings/settings_screen.dart';
import 'package:lifeos/features/settings/sync_backups_screen.dart';
import 'package:lifeos/features/settings/today_focus_screen.dart';
import 'package:lifeos/features/settings/user_profile_screen.dart';
import 'package:lifeos/features/settings/your_data_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

import '../helpers/provider_credential_test_fakes.dart';
import '../support/in_memory_today_focus_store.dart';

const _boyut = Size(390, 844);

class _Hafiza extends MemoryFactsService {
  final _olgular = [
    const MemoryFact(
      id: 'a',
      content: 'Sabahları yürüyüşü sever',
      addedAt: '2026-09-01T00:00:00Z',
    ),
    const MemoryFact(
      id: 'b',
      content: 'Akşam kahve içmez',
      addedAt: '2026-09-02T00:00:00Z',
    ),
  ];
  @override
  List<MemoryFact> all() => List.of(_olgular);
  @override
  List<MemoryFact>? snapshotIfAvailable() => List.of(_olgular);
}

Widget _uygulama(
  Widget home,
  List<dynamic> overrides, {
  required bool koyu,
  required double olcek,
}) => ProviderScope(
  overrides: [...overrides],
  child: MaterialApp(
    theme: buildAppTheme(brightness: koyu ? Brightness.dark : Brightness.light),
    locale: const Locale('tr'),
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(
        context,
      ).copyWith(textScaler: TextScaler.linear(olcek)),
      child: child!,
    ),
    home: home,
  ),
);

typedef _Pompa =
    Future<void> Function(
      WidgetTester t, {
      required bool koyu,
      required double olcek,
    });

Future<void> _bekle(WidgetTester t) async {
  for (var i = 0; i < 6; i++) {
    await t.pump(const Duration(milliseconds: 100));
  }
}

/// Veritabanı açma yeniden denemesinin (500 ms) bekleyen zamanlayıcısını boşaltır.
Future<void> _bosalt(WidgetTester t) async {
  for (var i = 0; i < 8; i++) {
    await t.pump(const Duration(milliseconds: 500));
  }
}

_Pompa _ekran(Widget Function() ekran, List<dynamic> Function() gecersiz) =>
    (t, {required koyu, required olcek}) async {
      t.view.physicalSize = _boyut;
      t.view.devicePixelRatio = 1;
      addTearDown(t.view.reset);
      await t.pumpWidget(
        _uygulama(ekran(), gecersiz(), koyu: koyu, olcek: olcek),
      );
      await _bekle(t);
    };

final _ekranlar = <String, _Pompa>{
  'Ayarlar': _ekran(
    () => const SettingsScreen(),
    () => [
      aiAvailableProvider.overrideWith((ref) async => false),
      providerCredentialServiceProvider.overrideWithValue(
        CredentialFixture.onlineAccepted().service,
      ),
    ],
  ),
  'Verileriniz': _ekran(() => const YourDataScreen(), () => []),
  'Senkron yedekleri': _ekran(() => const SyncBackupsScreen(), () => []),
  'Bugün odak': _ekran(
    () => const TodayFocusScreen(),
    () => [
      todayFocusStoreProvider.overrideWithValue(InMemoryTodayFocusStore()),
    ],
  ),
  'Hafıza olguları': _ekran(
    () => const MemoryFactsScreen(),
    () => [
      memoryFactsServiceProvider.overrideWithValue(_Hafiza()),
      aiAvailableProvider.overrideWith((_) async => false),
    ],
  ),
  'Kullanıcı profili': _ekran(() => const UserProfileScreen(), () => []),
  'Mentör kişiliği': _ekran(() => const MentorPersonaScreen(), () => []),
  'MCP bağlantısı': _ekran(() => const McpConnectScreen(), () => []),
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dizin;
  final sifre = HiveAesCipher(List<int>.generate(32, (i) => i + 1));

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    dizin = await Directory.systemTemp.createTemp('a11y_settings_');
    EncryptedBoxOpener.debugCipherProvider = () async => sifre;
    await HiveService.initForTesting('${dizin.path}/hive', cipher: sifre);
    ScopeService.setCurrentUserId('a11y-settings-user');
  });
  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    try {
      await dizin.delete(recursive: true);
    } catch (_) {}
  });

  for (final e in _ekranlar.entries) {
    for (final koyu in [false, true]) {
      if (e.key == 'Ayarlar' && !koyu) continue; // açık: main_screens testi
      group('${e.key} (${koyu ? 'koyu' : 'açık'})', () {
        final kilavuzlar = <String, AccessibilityGuideline Function()>{
          'Android dokunma hedefi': () => androidTapTargetGuideline,
          'iOS dokunma hedefi': () => iOSTapTargetGuideline,
          'etiketli dokunma hedefi': () => labeledTapTargetGuideline,
          'metin karşıtlığı': () => textContrastGuideline,
        };
        for (final k in kilavuzlar.entries) {
          testWidgets(k.key, (t) async {
            final h = t.ensureSemantics();
            try {
              await e.value(t, koyu: koyu, olcek: 1);
              await expectLater(t, meetsGuideline(k.value()));
            } finally {
              await _bosalt(t);
              h.dispose();
            }
          });
        }
        testWidgets('2x metin ölçeği: taşma yok', (t) async {
          await e.value(t, koyu: koyu, olcek: 2);
          expect(t.takeException(), isNull);
          await _bosalt(t);
        });
      });
    }
  }
}
