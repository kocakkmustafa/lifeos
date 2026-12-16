// LIFE-019 (kalan): ilk açılış ve hesap ekranlarında açık/koyu temada
// erişilebilirlik kılavuzları (dokunma hedefi, etiket, metin karşıtlığı) ve
// 2x metin ölçeğinde taşma yok. Yaş kapısı, karşılama (ilk sayfa), e-posta
// doğrulama, şifre sıfırlama, rıza merkezi, gizlilik ve veri. Ağ yok; geçici
// şifreli Hive, sahte sağlayıcılar.
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_ce/hive.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/core/privacy/consent_providers.dart';
import 'package:lifeos/core/privacy/consent_service.dart';
import 'package:lifeos/core/privacy/consent_store.dart';
import 'package:lifeos/core/security/encrypted_box_opener.dart';
import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/core/storage/hive_service.dart';
import 'package:lifeos/features/auth/check_email_screen.dart';
import 'package:lifeos/features/auth/reset_password_screen.dart';
import 'package:lifeos/features/auth/turnstile_widget.dart';
import 'package:lifeos/features/onboarding/age_gate_screen.dart';
import 'package:lifeos/features/onboarding/domain/onboarding_v2_seeder.dart';
import 'package:lifeos/features/onboarding/onboarding_v2_screen.dart';
import 'package:lifeos/features/privacy/consent/consent_center_screen.dart';
import 'package:lifeos/features/privacy/privacy_data_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';
import 'package:lifeos/shared/design/atoms.dart';

import '../support/stable_text_contrast_guideline.dart';

class _Auth extends Fake implements AuthService {
  @override
  AuthUser? get currentUser =>
      const AuthUser(id: 'a11y-user', email: 'fixture@example.test');
  @override
  Stream<AuthUser?> get onAuthStateChange => const Stream.empty();
  @override
  Stream<void> get onPasswordRecovery => const Stream.empty();
}

class _Seeder implements OnboardingV2Seeder {
  @override
  Future<String> seedRoutine({
    required OnboardingIntent intent,
    required String localizedName,
  }) async => 'a11y-routine';
  @override
  Future<void> logFirstWater({required int cups}) async {}
}

class _Remote implements ConsentRemote {
  @override
  Future<void> put({
    required String consentVersion,
    required List<String> scope,
    required String account,
  }) async {}
  @override
  Future<void> delete({required String account}) async {}
}

List<dynamic> _rizaGecersiz() => [
  consentStoreProvider.overrideWithValue(InMemoryConsentStore()),
  consentAccountIdProvider.overrideWithValue('a11y-user'),
  consentRemoteProvider.overrideWithValue(_Remote()),
  consentEffectsProvider.overrideWithValue(const NoConsentEffects()),
];

Widget _uygulama(
  Widget home,
  List<dynamic> overrides, {
  required bool koyu,
  required double olcek,
}) {
  final router = GoRouter(
    routes: [GoRoute(path: '/', builder: (_, _) => home)],
  );
  return ProviderScope(
    overrides: [...overrides],
    child: MaterialApp.router(
      theme: buildAppTheme(
        brightness: koyu ? Brightness.dark : Brightness.light,
      ),
      locale: const Locale('tr'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: router,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(olcek)),
        child: child!,
      ),
    ),
  );
}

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

Future<void> _bosalt(WidgetTester t) async {
  await t.pumpWidget(const SizedBox());
  for (var i = 0; i < 8; i++) {
    await t.pump(const Duration(milliseconds: 500));
  }
}

/// Telefon genişliği; içerik tümüyle çizilsin diye uzun yüzey (2x'te daha uzun).
Size _yuzeyBoyutu(double olcek) => Size(390, olcek > 1 ? 14000 : 5500);

_Pompa _ekran(
  Widget Function() ekran,
  List<dynamic> Function() gecersiz,
  void Function() kanit,
) => (t, {required koyu, required olcek}) async {
  t.view.physicalSize = _yuzeyBoyutu(olcek);
  t.view.devicePixelRatio = 1;
  addTearDown(t.view.reset);
  await t.pumpWidget(_uygulama(ekran(), gecersiz(), koyu: koyu, olcek: olcek));
  await _bekle(t);
  kanit();
};

final _tr = lookupAppLocalizations(const Locale('tr'));

final _ekranlar = <String, _Pompa>{
  'Yaş kapısı': _ekran(
    () => AgeGateScreen(now: () => DateTime(2026, 12, 14)),
    () => [],
    () {
      expect(find.text(_tr.ageGateTitle), findsOneWidget);
      expect(find.byKey(const Key('ageGateContinue')), findsOneWidget);
    },
  ),
  'Karşılama (ilk sayfa)': _ekran(
    () => const OnboardingV2Screen(),
    () => [
      aiAvailableProvider.overrideWith((ref) async => false),
      onboardingV2SeederProvider.overrideWithValue(_Seeder()),
      subscriptionProductsProvider.overrideWith(
        (ref) async => const <SubscriptionProduct>[],
      ),
    ],
    // Vaat sayfası sonuna kadar çizildi: örnek içgörü kartı etiketiyle.
    () => expect(find.text(_tr.onboardingAhaExampleTag), findsOneWidget),
  ),
  'E-posta doğrulama': _ekran(
    () => const CheckEmailScreen(email: 'fixture@example.test'),
    () => [
      authServiceProvider.overrideWithValue(_Auth()),
      turnstileSiteKeyProvider.overrideWithValue(''),
    ],
    () {
      expect(find.byKey(const Key('check_email_title')), findsOneWidget);
      expect(find.byKey(const Key('check_email_resend')), findsOneWidget);
    },
  ),
  'Şifre sıfırlama': _ekran(
    () => const ResetPasswordScreen(),
    () => [authServiceProvider.overrideWithValue(_Auth())],
    () {
      expect(find.byKey(const Key('reset_password_field')), findsOneWidget);
      expect(find.byKey(const Key('reset_password_submit')), findsOneWidget);
    },
  ),
  'Rıza merkezi': _ekran(
    () => const ConsentCenterScreen(),
    _rizaGecersiz,
    () => expect(find.text(_tr.consentTitle), findsWidgets),
  ),
  'Gizlilik ve veri': _ekran(
    () => const PrivacyDataScreen(),
    _rizaGecersiz,
    () => expect(find.text(_tr.privacyPolicyButton), findsOneWidget),
  ),
};

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dizin;
  final sifre = HiveAesCipher(List<int>.generate(32, (i) => i + 1));

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    ConsentService.debugResetQueues();
    dizin = await Directory.systemTemp.createTemp('a11y_first_run_');
    EncryptedBoxOpener.debugCipherProvider = () async => sifre;
    await HiveService.initForTesting('${dizin.path}/hive', cipher: sifre);
    ScopeService.setCurrentUserId('a11y-user');
  });
  tearDown(() async {
    ScopeService.setCurrentUserId(null);
    EncryptedBoxOpener.debugCipherProvider = null;
    await Hive.close();
    try {
      await dizin.delete(recursive: true);
    } catch (_) {}
  });

  // Ortak LifeButton (yaş kapısı "Devam" vb.): ekran okuyucu onu düğme
  // olarak duyurmalı, pasifken "devre dışı" demeli; etkinken dokunma hedefi
  // en az 48 dp olmalı.
  group('LifeButton', () {
    Widget kap(
      VoidCallback? onPressed, {
      bool koyu = false,
      LifeButtonStyle stil = LifeButtonStyle.primary,
    }) => MaterialApp(
      theme: buildAppTheme(
        brightness: koyu ? Brightness.dark : Brightness.light,
      ),
      home: Scaffold(
        body: Center(
          child: LifeButton(
            key: const Key('btn'),
            label: 'Devam',
            onPressed: onPressed,
            style: stil,
          ),
        ),
      ),
    );

    testWidgets('etkin: düğme olarak duyurulur', (t) async {
      final h = t.ensureSemantics();
      await t.pumpWidget(kap(() {}));
      expect(
        t.getSemantics(find.byKey(const Key('btn'))),
        matchesSemantics(
          label: 'Devam',
          isButton: true,
          hasEnabledState: true,
          isEnabled: true,
          isFocusable: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      h.dispose();
    });

    testWidgets('pasif: devre dışı düğme olarak duyurulur', (t) async {
      final h = t.ensureSemantics();
      await t.pumpWidget(kap(null));
      expect(
        t.getSemantics(find.byKey(const Key('btn'))),
        matchesSemantics(label: 'Devam', isButton: true, hasEnabledState: true),
      );
      h.dispose();
    });

    // Her stil (primary, accent, ghost, danger) kendi renk çiftiyle.
    for (final stil in LifeButtonStyle.values) {
      for (final koyu in [false, true]) {
        for (final k in <String, AccessibilityGuideline>{
          'Android dokunma hedefi': androidTapTargetGuideline,
          'iOS dokunma hedefi': iOSTapTargetGuideline,
          'etiketli dokunma hedefi': labeledTapTargetGuideline,
          'metin karşıtlığı': stableTextContrastGuideline,
        }.entries) {
          testWidgets('${stil.name} etkin (${koyu ? 'koyu' : 'açık'}): '
              '${k.key}', (t) async {
            final h = t.ensureSemantics();
            await t.pumpWidget(kap(() {}, koyu: koyu, stil: stil));
            await expectLater(t, meetsGuideline(k.value));
            h.dispose();
          });
        }
      }
    }
  });

  for (final e in _ekranlar.entries) {
    for (final koyu in [false, true]) {
      group('${e.key} (${koyu ? 'koyu' : 'açık'})', () {
        final kilavuzlar = <String, AccessibilityGuideline Function()>{
          'Android dokunma hedefi': () => androidTapTargetGuideline,
          'iOS dokunma hedefi': () => iOSTapTargetGuideline,
          'etiketli dokunma hedefi': () => labeledTapTargetGuideline,
          // LIFE-240: Aurora degrade zeminde (karşılama, şifre sıfırlama)
          // platformdan bağımsız kararlı karşıtlık denetimi; eşikler aynı.
          'metin karşıtlığı': () => stableTextContrastGuideline,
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
          try {
            await e.value(t, koyu: koyu, olcek: 2);
            expect(t.takeException(), isNull);
          } finally {
            await _bosalt(t);
          }
        });
      });
    }
  }
}
