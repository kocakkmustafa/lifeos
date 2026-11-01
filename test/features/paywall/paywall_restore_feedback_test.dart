// Prepared candidate: copy to test/features/paywall only during integration.
// Follow-up candidate: original U02 host72FAIL is preserved in the receipt.
// This correction is UNRUN; no SDK/formatter/device/store/provider was invoked.
//
// Designed only: 14 locales x 5 restore/lifetime cases = 70; 14 locales x
// 2 widths x 2 text scales = 56 layout/accessibility/real-pop cases; total 126.
// The 54 extra new6 cases have not run; prior current8 U02 had72FAIL.
// Prerequisites: 03-shared-controls.patch, all seventeen generated locale outputs,
// and the approved restoreCompleted supplements (including the TR overlay).
//
// The real PaywallScreen and showPaywall route are used. Only the service
// boundary and product loading are overridden. Completing a fake Future
// represents the UI receiving a restore callback, NOT a native-store test,
// receipt verification, entitlement grant, sandbox acceptance or account
// isolation proof. SubscriptionService restore-event regressions remain a
// separate required suite. No account, receipt, network or platform exists
// in this fixture; no fake premium state is promoted to an acceptance claim.

import 'dart:async';
import 'dart:ui' show Tristate;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/features/paywall/paywall_screen.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/app_theme.dart';

const _openKey = ValueKey('paywall-test-open');
const _originKey = ValueKey('paywall-test-origin');
const _closeKey = ValueKey('paywall-close-button');
const _purchaseKey = ValueKey('premium-purchase-button');
const _sensitiveMarker = 'SYNTHETIC_PRIVATE_RESTORE_TOKEN_92f0';

class _LocaleCase {
  const _LocaleCase(
    this.locale,
    this.localeName,
    this.close,
    this.requestedCopy,
    this.legacyCompletedCopy,
  );

  final Locale locale;
  final String localeName;
  final String close;
  final String requestedCopy;
  final String legacyCompletedCopy;

  TextDirection get direction =>
      locale.languageCode == 'ar' ? TextDirection.rtl : TextDirection.ltr;
}

// Independent copy expectations, frozen from common/supplement-en.json,
// locale-*/supplement-*.json and the root-approved TR overlay on 2026-10-20.
// These literals deliberately do not derive their expectations from the ARB
// under test: leaving an old "restore completed" translation must fail.
const _locales = <_LocaleCase>[
  _LocaleCase(
    Locale('tr'),
    'tr',
    'Kapat',
    'Geri yükleme istendi. Erişim, satın alma doğrulandıktan sonra görünür. '
        'Bir değişiklik olmazsa mağazada kullandığınız hesabı kontrol edin.',
    'Geri yükleme tamamlandı.',
  ),
  _LocaleCase(
    Locale('en'),
    'en',
    'Close',
    'Restore requested. Access appears after purchase verification. '
        'If nothing changes, check the account used in your store.',
    'Restore completed.',
  ),
  _LocaleCase(
    Locale('es', '419'),
    'es_419',
    'Cerrar',
    'Restauración solicitada. El acceso aparecerá después de verificar '
        'la compra. Si nada cambia, revisa la cuenta que usaste en la tienda.',
    'Restauración completada.',
  ),
  _LocaleCase(
    Locale('pt', 'BR'),
    'pt_BR',
    'Fechar',
    'Restauração solicitada. O acesso aparece após a verificação da compra. '
        'Se nada mudar, confira a conta usada na loja.',
    'Restauração concluída.',
  ),
  _LocaleCase(
    Locale('de'),
    'de',
    'Schließen',
    'Wiederherstellung angefordert. Der Zugriff erscheint nach der Kaufprüfung. '
        'Wenn sich nichts ändert, prüfe das im Store verwendete Konto.',
    'Wiederherstellung abgeschlossen.',
  ),
  _LocaleCase(
    Locale('fr'),
    'fr',
    'Fermer',
    'Restauration demandée. L’accès apparaît après vérification de l’achat. '
        'Si rien ne change, vérifiez le compte utilisé dans votre boutique.',
    'Restauration terminée.',
  ),
  _LocaleCase(
    Locale('ja'),
    'ja',
    '閉じる',
    '購入の復元をリクエストしました。購入の確認後に利用権が反映されます。'
        '変化がない場合は、ストアで使用しているアカウントを確認してください。',
    '復元が完了しました。',
  ),
  _LocaleCase(
    Locale('ar'),
    'ar',
    'إغلاق',
    'طُلبت الاستعادة. يظهر الوصول بعد التحقّق من الشراء. '
        'إذا لم يتغيّر شيء، تحقّق من الحساب المستخدم في متجرك.',
    'اكتملت الاستعادة.',
  ),
  _LocaleCase(
    Locale('it'),
    'it',
    'Chiudi',
    'Ripristino richiesto. L\'accesso sarà disponibile dopo la verifica dell\'acquisto. Se non cambia nulla, controlla l\'account utilizzato nello store.',
    'Ripristino completato.',
  ),
  _LocaleCase(
    Locale('ko'),
    'ko',
    '닫기',
    '복원을 요청했습니다. 구매 확인이 완료되면 이용 권한이 표시됩니다. 변경 사항이 없으면 스토어에서 사용한 계정을 확인하세요.',
    '복원이 완료되었습니다.',
  ),
  _LocaleCase(
    Locale('id'),
    'id',
    'Tutup',
    'Pemulihan diminta. Akses akan muncul setelah pembelian diverifikasi. Jika tidak ada perubahan, periksa akun yang digunakan di toko aplikasi Anda.',
    'Pemulihan selesai.',
  ),
  _LocaleCase(
    Locale('pl'),
    'pl',
    'Zamknij',
    'Zlecono przywrócenie zakupów. Dostęp pojawi się po weryfikacji zakupu. Jeśli nic się nie zmieni, sprawdź konto używane w sklepie.',
    'Przywracanie zakończone.',
  ),
  _LocaleCase(
    Locale('hi'),
    'hi',
    'बंद करें',
    'बहाली का अनुरोध भेज दिया गया है। खरीद की पुष्टि होने के बाद पहुँच दिखाई देगी। कोई बदलाव न दिखे तो स्टोर में इस्तेमाल किया गया खाता जाँचें।',
    'बहाली पूरी हुई।',
  ),
  _LocaleCase(
    Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hans'),
    'zh_Hans',
    '关闭',
    '已请求恢复购买。购买验证完成后，将显示相应访问权限。如果没有变化，请检查你在商店中使用的账户。',
    '恢复已完成。',
  ),
];

class _ControlledSubscription extends Fake implements SubscriptionService {
  final requests = <Completer<void>>[];
  int initializeCalls = 0;
  int productCalls = 0;
  int purchaseCalls = 0;

  @override
  Future<void> restorePurchases() {
    final request = Completer<void>();
    requests.add(request);
    return request.future;
  }

  // Unexpected paths fail instead of constructing a real native service or
  // silently converting the empty-product fixture into another scenario.
  @override
  Future<void> initialize() async {
    initializeCalls++;
    throw StateError('This UI fixture must not initialize a store.');
  }

  @override
  Future<List<SubscriptionProduct>> loadProducts() async {
    productCalls++;
    throw StateError('Products must come from the empty provider override.');
  }

  @override
  Future<PurchaseResult> purchase(SubscriptionProduct product) async {
    purchaseCalls++;
    throw StateError('An empty catalog must not initiate a purchase.');
  }

  void expectNoOtherServiceCalls() {
    expect(initializeCalls, 0);
    expect(productCalls, 0);
    expect(purchaseCalls, 0);
  }
}

class _Fixture {
  _Fixture(this.localeCase);

  final _LocaleCase localeCase;
  final service = _ControlledSubscription();
  final navigatorKey = GlobalKey<NavigatorState>();
  bool returnedToOrigin = false;
  late final AppLocalizations labels;

  Widget app(double scale) => ProviderScope(
    overrides: [
      subscriptionServiceProvider.overrideWithValue(service),
      subscriptionProductsProvider.overrideWith(
        (ref) async => const <SubscriptionProduct>[],
      ),
    ],
    child: MaterialApp(
      navigatorKey: navigatorKey,
      theme: buildAppTheme(),
      locale: localeCase.locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(
          context,
        ).copyWith(textScaler: TextScaler.linear(scale)),
        child: child!,
      ),
      home: Scaffold(
        body: Builder(
          builder: (context) => Center(
            child: FilledButton(
              key: _openKey,
              onPressed: () async {
                await showPaywall(context);
                returnedToOrigin = true;
              },
              child: const Text('Fixture origin', key: _originKey),
            ),
          ),
        ),
      ),
    ),
  );
}

Future<void> _pumpTransition(WidgetTester tester) async {
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 500));
  await tester.pump();
}

Future<_Fixture> _mount(
  WidgetTester tester,
  _LocaleCase localeCase, {
  double width = 900,
  double scale = 1,
}) async {
  // testWidgets explicitly owns semanticsEnabled:true; an extra manual handle
  // scheduled with addTearDown would outlive the framework's verification.
  tester.view.physicalSize = Size(width, 2400);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  expect(
    AppLocalizations.supportedLocales,
    contains(localeCase.locale),
    reason: 'Do not count an English fallback as a shipped locale.',
  );
  final fixture = _Fixture(localeCase);
  await tester.pumpWidget(fixture.app(scale));
  await tester.pump();
  await tester.tap(find.byKey(_openKey));
  await _pumpTransition(tester);
  final context = tester.element(find.byType(PaywallScreen));
  fixture.labels = AppLocalizations.of(context)!;
  expect(fixture.labels.localeName, localeCase.localeName);
  expect(Localizations.localeOf(context), localeCase.locale);
  expect(Directionality.of(context), localeCase.direction);
  expect(
    MediaQuery.textScalerOf(context).scale(10),
    closeTo(10 * scale, 0.001),
  );
  expect(fixture.labels.close, localeCase.close);
  expect(fixture.navigatorKey.currentState!.canPop(), isTrue);
  expect(fixture.returnedToOrigin, isFalse);
  _expectTopBarBounds(tester, fixture);
  expect(tester.takeException(), isNull);
  return fixture;
}

Finder _restoreButton(_Fixture fixture) =>
    find.widgetWithText(TextButton, fixture.labels.restorePurchases);

List<SemanticsNode> _accessibleNodes(WidgetTester tester) =>
    tester.semantics.simulatedAccessibilityTraversal().toList();

SemanticsNode _buttonNode(WidgetTester tester, String label) {
  final matches = _accessibleNodes(tester).where((node) {
    final data = node.getSemanticsData();
    return (data.label == label || data.tooltip == label) &&
        data.flagsCollection.isButton &&
        !data.flagsCollection.isHidden;
  }).toList();
  expect(matches, hasLength(1), reason: 'Expected one button named "$label".');
  return matches.single;
}

void _expectButton(SemanticsNode node, {required bool enabled}) {
  final data = node.getSemanticsData();
  expect(data.flagsCollection.isButton, isTrue);
  expect(
    data.flagsCollection.isEnabled,
    enabled ? Tristate.isTrue : Tristate.isFalse,
  );
  expect(data.hasAction(SemanticsAction.tap), enabled);
}

Future<void> _semanticsTap(WidgetTester tester, SemanticsNode node) async {
  expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue);
  tester.binding.performSemanticsAction(
    SemanticsActionEvent(
      viewId: tester.view.viewId,
      nodeId: node.id,
      type: SemanticsAction.tap,
    ),
  );
  await _pumpTransition(tester);
}

Future<void> _reveal(WidgetTester tester, Finder target) async {
  final scrollable = find
      .descendant(
        of: find.byType(PaywallScreen),
        matching: find.byType(Scrollable),
      )
      .first;
  // A prior assertion may have scrolled beyond a lazily built target. Start
  // at the beginning so this helper works in both directions across cases.
  tester.state<ScrollableState>(scrollable).position.jumpTo(0);
  await tester.pump();
  await tester.scrollUntilVisible(target, 200, scrollable: scrollable);
  await tester.pump();
  expect(target.hitTestable(), findsOneWidget);
  expect(tester.takeException(), isNull);
}

Future<void> _expectPurchaseUnavailable(
  WidgetTester tester,
  _Fixture fixture,
) async {
  await _reveal(tester, find.byKey(_purchaseKey));
  expect(
    tester.widget<FilledButton>(find.byKey(_purchaseKey)).onPressed,
    isNull,
  );
  _expectButton(_buttonNode(tester, fixture.labels.pw2GoPro), enabled: false);
  fixture.service.expectNoOtherServiceCalls();
}

void _expectSensitiveMarkerAbsent(WidgetTester tester) {
  expect(
    find.textContaining(_sensitiveMarker, findRichText: true),
    findsNothing,
  );
  for (final node in _accessibleNodes(tester)) {
    final data = node.getSemanticsData();
    expect(data.label, isNot(contains(_sensitiveMarker)));
    expect(data.value, isNot(contains(_sensitiveMarker)));
  }
}

void _expectNoSuccessClaim(WidgetTester tester, _Fixture fixture) {
  expect(find.text(fixture.localeCase.legacyCompletedCopy), findsNothing);
  expect(find.text(fixture.labels.subscriptionActivated), findsNothing);
}

void _expectTopBarBounds(WidgetTester tester, _Fixture fixture) {
  final bar = find
      .ancestor(of: find.byKey(_closeKey), matching: find.byType(Row))
      .first;
  final renderFlex = tester.renderObject<RenderFlex>(bar);
  final bounds = tester.getRect(bar);
  final restore = tester.getRect(_restoreButton(fixture));
  final diagnostic = 'Paywall top-bar RenderFlex: ${renderFlex.toStringDeep()}';
  expect(
    restore.left,
    greaterThanOrEqualTo(bounds.left - 0.001),
    reason: diagnostic,
  );
  expect(
    restore.right,
    lessThanOrEqualTo(bounds.right + 0.001),
    reason: diagnostic,
  );
  expect(_restoreButton(fixture).hitTestable(), findsOneWidget);
}

void _expectCloseTarget(WidgetTester tester, _Fixture fixture) {
  final close = find.byKey(_closeKey);
  expect(close.hitTestable(), findsOneWidget);
  expect(tester.widget<IconButton>(close).tooltip, fixture.localeCase.close);
  expect(find.byTooltip(fixture.localeCase.close), findsOneWidget);
  final target = tester.getRect(close);
  expect(target.width, greaterThanOrEqualTo(48));
  expect(target.height, greaterThanOrEqualTo(48));
  expect(target.left, greaterThanOrEqualTo(0));
  expect(target.right, lessThanOrEqualTo(tester.view.physicalSize.width));
  final node = _buttonNode(tester, fixture.localeCase.close);
  _expectButton(node, enabled: true);
  // IconButton's actual Tooltip feeds SemanticsData.tooltip (not label).
  expect(node.getSemanticsData().tooltip, fixture.localeCase.close);
  expect(node.rect.width, greaterThanOrEqualTo(48));
  expect(node.rect.height, greaterThanOrEqualTo(48));
  _expectTopBarBounds(tester, fixture);
  final restore = tester.getRect(_restoreButton(fixture));
  expect(target.overlaps(restore), isFalse);
  if (fixture.localeCase.direction == TextDirection.rtl) {
    expect(target.center.dx, greaterThan(restore.center.dx));
  } else {
    expect(target.center.dx, lessThan(restore.center.dx));
  }
}

void _expectReturned(WidgetTester tester, _Fixture fixture) {
  expect(find.byType(PaywallScreen), findsNothing);
  expect(find.byKey(_originKey).hitTestable(), findsOneWidget);
  expect(fixture.returnedToOrigin, isTrue);
  expect(fixture.navigatorKey.currentState!.canPop(), isFalse);
  fixture.service.expectNoOtherServiceCalls();
  expect(tester.takeException(), isNull);
}

void main() {
  for (final localeCase in _locales) {
    final language = localeCase.localeName;

    testWidgets('$language pending restore blocks reentry and purchase', (
      tester,
    ) async {
      final fixture = await _mount(tester, localeCase);
      await _expectPurchaseUnavailable(tester, fixture);
      _expectButton(
        _buttonNode(tester, fixture.labels.restorePurchases),
        enabled: true,
      );
      await tester.tap(_restoreButton(fixture));
      await tester.pump();
      expect(fixture.service.requests, hasLength(1));
      expect(fixture.service.requests.single.isCompleted, isFalse);
      expect(
        tester.widget<TextButton>(_restoreButton(fixture)).onPressed,
        isNull,
      );
      _expectButton(
        _buttonNode(tester, fixture.labels.restorePurchases),
        enabled: false,
      );
      await tester.tap(_restoreButton(fixture));
      await tester.pump();
      expect(fixture.service.requests, hasLength(1));
      expect(find.byType(SnackBar), findsNothing);
      _expectNoSuccessClaim(tester, fixture);
      await _expectPurchaseUnavailable(tester, fixture);
      _expectCloseTarget(tester, fixture);
      fixture.service.requests.single.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(
        tester.widget<TextButton>(_restoreButton(fixture)).onPressed,
        isNotNull,
      );
      _expectButton(
        _buttonNode(tester, fixture.labels.restorePurchases),
        enabled: true,
      );
      fixture.service.expectNoOtherServiceCalls();
      expect(tester.takeException(), isNull);
    }, semanticsEnabled: true);

    testWidgets('$language callback without receipt reports only requested', (
      tester,
    ) async {
      final fixture = await _mount(tester, localeCase);
      await tester.tap(_restoreButton(fixture));
      await tester.pump();
      expect(fixture.service.requests, hasLength(1));
      fixture.service.requests.single.complete();
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 250));
      expect(fixture.labels.restoreCompleted, localeCase.requestedCopy);
      final feedback = find.descendant(
        of: find.byType(SnackBar),
        matching: find.text(localeCase.requestedCopy),
      );
      expect(feedback.hitTestable(), findsOneWidget);
      _expectNoSuccessClaim(tester, fixture);
      expect(find.byType(PaywallScreen), findsOneWidget);
      expect(fixture.returnedToOrigin, isFalse);
      expect(fixture.navigatorKey.currentState!.canPop(), isTrue);
      await _expectPurchaseUnavailable(tester, fixture);
      fixture.service.expectNoOtherServiceCalls();
      expect(tester.takeException(), isNull);
    }, semanticsEnabled: true);

    testWidgets(
      '$language error is generic, excludes private text and retries',
      (tester) async {
        final fixture = await _mount(tester, localeCase);
        await tester.tap(_restoreButton(fixture));
        await tester.pump();
        expect(fixture.service.requests, hasLength(1));
        fixture.service.requests.single.completeError(
          StateError('$_sensitiveMarker receipt/token diagnostic'),
        );
        await tester.pump();
        final safeError = fixture.labels.miscPaywallRestoreFailed(
          fixture.labels.genericError,
        );
        await _reveal(tester, find.text(safeError));
        expect(find.text(safeError), findsOneWidget);
        expect(find.byType(SnackBar), findsNothing);
        _expectSensitiveMarkerAbsent(tester);
        _expectNoSuccessClaim(tester, fixture);
        _expectButton(
          _buttonNode(tester, fixture.labels.restorePurchases),
          enabled: true,
        );
        await tester.tap(_restoreButton(fixture));
        await tester.pump();
        expect(fixture.service.requests, hasLength(2));
        expect(find.text(safeError), findsNothing);
        expect(
          tester.widget<TextButton>(_restoreButton(fixture)).onPressed,
          isNull,
        );
        fixture.service.requests[1].complete();
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 250));
        expect(
          find.text(localeCase.requestedCopy).hitTestable(),
          findsOneWidget,
        );
        expect(
          tester.widget<TextButton>(_restoreButton(fixture)).onPressed,
          isNotNull,
        );
        _expectSensitiveMarkerAbsent(tester);
        _expectNoSuccessClaim(tester, fixture);
        await _expectPurchaseUnavailable(tester, fixture);
        fixture.service.expectNoOtherServiceCalls();
        expect(tester.takeException(), isNull);
      },
      semanticsEnabled: true,
    );

    for (final failsLate in [false, true]) {
      final outcome = failsLate ? 'failure' : 'success';
      testWidgets('$language unmount ignores late restore $outcome', (
        tester,
      ) async {
        final fixture = await _mount(tester, localeCase);
        await tester.tap(_restoreButton(fixture));
        await tester.pump();
        expect(fixture.service.requests, hasLength(1));
        expect(fixture.service.requests.single.isCompleted, isFalse);
        _expectCloseTarget(tester, fixture);
        await _semanticsTap(tester, _buttonNode(tester, localeCase.close));
        _expectReturned(tester, fixture);
        if (failsLate) {
          fixture.service.requests.single.completeError(
            StateError('$_sensitiveMarker late reply'),
          );
        } else {
          fixture.service.requests.single.complete();
        }
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 350));
        _expectReturned(tester, fixture);
        expect(find.byType(SnackBar), findsNothing);
        expect(find.text(localeCase.requestedCopy), findsNothing);
        expect(
          find.text(
            fixture.labels.miscPaywallRestoreFailed(
              fixture.labels.genericError,
            ),
          ),
          findsNothing,
        );
        _expectSensitiveMarkerAbsent(tester);
        _expectNoSuccessClaim(tester, fixture);
      }, semanticsEnabled: true);
    }

    for (final width in [320.0, 1024.0]) {
      for (final scale in [1.0, 2.0]) {
        testWidgets(
          '$language width=$width scale=$scale localized48dp close really pops',
          (tester) async {
            final fixture = await _mount(
              tester,
              localeCase,
              width: width,
              scale: scale,
            );
            _expectCloseTarget(tester, fixture);
            // Exercise the real scroll content as well as the fixed top bar.
            // RenderFlex/other Flutter errors are never intercepted or ignored.
            await _expectPurchaseUnavailable(tester, fixture);
            await _reveal(tester, find.text(fixture.labels.onb2ContinueFree));
            await _reveal(
              tester,
              find.text(fixture.labels.miscPaywallDisclaimerHeader),
            );
            _expectCloseTarget(tester, fixture);
            if (scale == 1) {
              await tester.tap(find.byKey(_closeKey));
              await _pumpTransition(tester);
            } else {
              await _semanticsTap(
                tester,
                _buttonNode(tester, localeCase.close),
              );
            }
            _expectReturned(tester, fixture);
            expect(fixture.service.requests, isEmpty);
          },
          semanticsEnabled: true,
        );
      }
    }
  }
}
