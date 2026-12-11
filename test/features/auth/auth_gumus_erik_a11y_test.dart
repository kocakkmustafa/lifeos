import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/services/auth_service.dart';
import 'package:lifeos/features/auth/auth_screen.dart';
import 'package:lifeos/features/legal/legal_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

import '../../support/stable_text_contrast_guideline.dart';

class _NoAuth extends Fake implements AuthService {
  @override
  AuthUser? get currentUser => null;
  @override
  Stream<AuthUser?> get onAuthStateChange => const Stream.empty();
  @override
  Stream<void> get onPasswordRecovery => const Stream.empty();
}

void main() {
  Future<void> mount(
    WidgetTester tester,
    Widget home,
    Brightness b, {
    double scale = 1,
  }) async {
    tester.view.physicalSize = const Size(390, 844);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [authServiceProvider.overrideWithValue(_NoAuth())],
        child: MaterialApp(
          theme: buildAppTheme(brightness: b),
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          builder: (c, w) => MediaQuery(
            data: MediaQuery.of(
              c,
            ).copyWith(textScaler: TextScaler.linear(scale)),
            child: w!,
          ),
          home: home,
        ),
      ),
    );
    await tester.pump(const Duration(seconds: 1));
  }

  for (final b in Brightness.values) {
    testWidgets('auth ${b.name}: 48 dp, kontrast, etiket', (tester) async {
      final h = tester.ensureSemantics();
      await mount(tester, const AuthScreen(popOnSuccess: false), b);
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      // LIFE-240: Aurora degradesinde Flutter'ın tam renk histogramı yazı
      // tipi kenar pikselini zemin sanabiliyor (Linux); aynı eşikle kovalı
      // histogram kullanılır, gerekçe yardımcı dosyada.
      await expectLater(tester, meetsGuideline(stableTextContrastGuideline));
      h.dispose();
    });

    testWidgets('auth ${b.name}: 2x metin ölçeği taşmaz', (tester) async {
      await mount(tester, const AuthScreen(popOnSuccess: false), b, scale: 2);
      expect(tester.takeException(), isNull);
      await tester.tap(find.text('Kayıt ol'));
      await tester.enterText(find.byKey(const Key('auth_password')), 'a');
      await tester.pump(const Duration(seconds: 1));
      expect(tester.takeException(), isNull);
    });

    testWidgets('kurallar ${b.name}: 2x taşmaz, kontrast', (tester) async {
      final h = tester.ensureSemantics();
      await mount(
        tester,
        const LegalScreen(docType: LegalDocType.terms),
        b,
        scale: 2,
      );
      expect(tester.takeException(), isNull);
      await expectLater(tester, meetsGuideline(stableTextContrastGuideline));
      h.dispose();
    });
  }
}
