import 'dart:async';

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:lifeos/core/config/legal_urls.dart';
import 'package:lifeos/core/error/app_failure_from.dart';
import 'package:lifeos/core/error/app_failure_message.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/entitlement_sign_in_check.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/core/services/purchase_verification.dart';
import 'package:lifeos/core/services/scope_service.dart';
import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/features/paywall/restore_refusal_text.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/store_subscriptions.dart';
import 'package:lifeos/shared/design/aurora_glass.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';
import 'package:lifeos/shared/widgets/staying_snack_bar.dart';

/// Push the full-screen paywall as a modal route.
Future<void> showPaywall(
  BuildContext context, {
  SubscriptionTier highlight = SubscriptionTier.pro,
  String? contextLabel,
}) async {
  await Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) =>
          PaywallScreen(highlightTier: highlight, contextLabel: contextLabel),
    ),
  );
}

/// `/paywall` — V2 (Claude Design Brief C, handoff 2026-06-11).
///
/// İlke: fiyat HER ZAMAN mağazadan (sabit fiyat yok); Free dürüst
/// (küçümseme dili yok); "Ücretsiz devam et" primary CTA ile EŞİT görünür;
/// dark pattern yok (sahte sayaç/suçlayıcı vazgeçme yasak).
///
/// Prices and applicable offers are confirmed by the store.
/// Product metadata alone does not establish this account's trial eligibility.
class PaywallScreen extends ConsumerStatefulWidget {
  const PaywallScreen({
    super.key,
    this.highlightTier = SubscriptionTier.pro,
    this.contextLabel,
  });

  final SubscriptionTier highlightTier;
  final String? contextLabel;

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends ConsumerState<PaywallScreen> {
  bool _isPurchasing = false;
  String? _errorMessage;

  // L2-181: the answer to Restore stands at the top of the page, under the
  // button that asked; the page goes there when it comes.
  String? _restoreError;
  final _scroll = ScrollController();

  void _showRestoreAnswer() {
    if (!_scroll.hasClients || _scroll.offset <= 0) return;
    if (AuroraSettings.still(context)) return _scroll.jumpTo(0);
    unawaited(
      _scroll.animateTo(
        0,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      ),
    );
  }

  // L2-181: a refused restore is told here, also when the store delivers the
  // purchase after the restore call returned. One restore can answer several
  // purchases; the most useful reason stays.
  StreamSubscription<RestoreRefusal>? _refusals;
  bool _restoreAsked = false;
  RestoreRefusal? _refusal;

  // L2-181: right after a sign-in the server's answer is open; no price and
  // no purchase until it is in.
  late final EntitlementSignInCheck _signInCheck;

  // Apple 3.1.2: the paywall must carry FUNCTIONAL Terms of Use (EULA)
  // and Privacy Policy links — underlined-but-dead text gets rejected.
  //
  // URL'ler `core/config/legal_urls.dart`'tan gelir; LifeOS gizlilik
  // politikası Yula Lab sitesinde ayrı ve canlı bir sayfadır.
  late final TapGestureRecognizer _termsTap = TapGestureRecognizer()
    ..onTap = () => _openLegal(LegalUrls.terms);
  late final TapGestureRecognizer _privacyTap = TapGestureRecognizer()
    ..onTap = () => _openLegal(LegalUrls.privacy);

  Future<void> _openLegal(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
    }
  }

  @override
  void initState() {
    super.initState();
    _signInCheck = ref.read(entitlementSignInCheckProvider)
      ..addListener(_onSignInCheck);
    _refusals = ref.read(restoreRefusalsProvider).stream.listen((refusal) {
      if (!mounted || !_restoreAsked) return;
      if (_refusal != null && _refusal!.index >= refusal.index) return;
      setState(() => _refusal = refusal);
      if (!_hasConfirmedPremium()) _showRestoreAnswer();
    });
  }

  @override
  void dispose() {
    _signInCheck.removeListener(_onSignInCheck);
    unawaited(_refusals?.cancel());
    _scroll.dispose();
    _termsTap.dispose();
    _privacyTap.dispose();
    super.dispose();
  }

  void _onSignInCheck() {
    if (!mounted) return;
    setState(() {
      // A new account (or a new ask) starts clean: a refusal or an error told
      // to the account before is not shown to this one.
      if (_signInCheck.current == EntitlementCheckPhase.checking) {
        _refusal = null;
        _restoreAsked = false;
        _errorMessage = null;
        _restoreError = null;
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;
    final productsAsync = ref.watch(subscriptionProductsProvider);

    return Scaffold(
      backgroundColor: LifePalette.of(context).bgPrimary,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar: close · restore
            Padding(
              padding: const EdgeInsetsDirectional.fromSTEB(20, 12, 12, 4),
              child: Row(
                children: [
                  IconButton(
                    key: const ValueKey('paywall-close-button'),
                    tooltip: l10n.close,
                    onPressed: () => Navigator.of(context).maybePop(),
                    constraints: const BoxConstraints(
                      minWidth: 48,
                      minHeight: 48,
                    ),
                    icon: Icon(
                      Icons.close,
                      size: 22,
                      color: LifePalette.of(context).inkTertiary,
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton(
                        onPressed: _isPurchasing ? null : _restorePurchases,
                        style: TextButton.styleFrom(
                          foregroundColor: LifePalette.of(context).accentText,
                          minimumSize: const Size(48, 48),
                          textStyle: LifeType.body(
                            context,
                          ).copyWith(fontSize: 14, fontWeight: FontWeight.w600),
                        ),
                        child: Text(
                          l10n.restorePurchases,
                          textAlign: TextAlign.end,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                controller: _scroll,
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
                children: [
                  if (_restoreError != null) ...[
                    Semantics(
                      liveRegion: true,
                      child: _ErrorBanner(
                        key: const ValueKey('paywall-restore-error'),
                        message: _restoreError!,
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (_refusal != null && !_hasConfirmedPremium()) ...[
                    Semantics(
                      liveRegion: true,
                      child: _ErrorBanner(
                        key: const ValueKey('paywall-restore-refusal'),
                        message: restoreRefusalText(l10n, _refusal!),
                      ),
                    ),
                    const SizedBox(height: 16),
                  ],
                  if (widget.contextLabel != null) ...[
                    Text(
                      widget.contextLabel!.toUpperCase(),
                      style: LifeType.sectionLabel(context),
                    ),
                    const SizedBox(height: 8),
                  ],
                  // ── Hero ──
                  Text(
                    l10n.pw2Hero,
                    style: LifeType.h1(
                      context,
                    ).copyWith(fontSize: 27, height: 1.12),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsetsDirectional.only(start: 12),
                    decoration: BoxDecoration(
                      border: BorderDirectional(
                        start: BorderSide(
                          color: LifePalette.of(context).accent,
                          width: 2,
                        ),
                      ),
                    ),
                    child: Text(
                      '"${l10n.pw2HeroSub}"',
                      style: LifeType.aiVoice(context),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── Karşılaştırma + durum varyantları + CTA ──
                  ..._content(l10n, productsAsync),

                  if (_errorMessage != null) ...[
                    const SizedBox(height: 12),
                    _ErrorBanner(message: _errorMessage!),
                  ],
                  const SizedBox(height: 16),
                  // 10.3 gizlilik cümle #5 + 10.7 TR fiyat ilkesi — paywall'ın
                  // dürüstlük katmanı; iki ayrı tek-satırlık teyit, tablo/
                  // sheet düzenini bozmaz (paywall_sheet.dart kendi UI'ı
                  // olmadığı için burada çiftlenmiyor).
                  Center(
                    child: Text(
                      l10n.privacyHook5,
                      textAlign: TextAlign.center,
                      style: LifeType.caption(context).copyWith(
                        fontSize: 12,
                        color: LifePalette.of(context).inkTertiary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Center(
                    child: Text(
                      l10n.paywallFreeTierPromise,
                      textAlign: TextAlign.center,
                      style: LifeType.caption(context).copyWith(
                        fontSize: 12,
                        color: LifePalette.of(context).inkTertiary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── Legal footer (her varyantta) ──
                  Container(
                    padding: const EdgeInsets.only(top: 18),
                    decoration: BoxDecoration(
                      border: Border(
                        top: BorderSide(color: LifePalette.of(context).line),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          l10n.miscPaywallDisclaimerHeader,
                          style: LifeType.sectionLabel(context),
                        ),
                        const SizedBox(height: 8),
                        Text.rich(
                          TextSpan(
                            style: LifeType.caption(context).copyWith(
                              fontSize: 12,
                              height: 1.6,
                              color: LifePalette.of(context).inkTertiary,
                            ),
                            children: [
                              TextSpan(text: l10n.miscPaywallDisclaimerBody),
                              // v2 L12.2 — bu metin ALTI ÇİZİLİ olduğu için
                              // link gibi görünüyordu ama `recognizer` yoktu:
                              // tıklanınca hiçbir şey olmuyordu (yanındaki
                              // Şartlar/Gizlilik span'lerinde recognizer VAR).
                              // Ölü link 3.1.2(c)/5.1.1 ret sebebi; bu bir
                              // link değil, açıklama cümlesinin parçası —
                              // link görünümü kaldırıldı.
                              TextSpan(
                                text: l10n.miscPaywallRightOfWithdrawal,
                                style: TextStyle(
                                  color: LifePalette.of(context).inkSecondary,
                                ),
                              ),
                              const TextSpan(text: ' · '),
                              TextSpan(
                                text: l10n.miscPaywallTermsOfUse,
                                recognizer: _termsTap,
                                style: TextStyle(
                                  color: LifePalette.of(context).inkSecondary,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                              const TextSpan(text: ' · '),
                              TextSpan(
                                text: l10n.miscPaywallPrivacyNotice,
                                recognizer: _privacyTap,
                                style: TextStyle(
                                  color: LifePalette.of(context).inkSecondary,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                              const TextSpan(text: '.'),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  List<Widget> _content(
    AppLocalizations l10n,
    AsyncValue<List<SubscriptionProduct>> productsAsync,
  ) {
    // premiumServiceProvider sabittir; yetki Hive'da yaşar ve değişince yalnız
    // appRefreshProvider bildirir — taze okuma için ikisi birlikte izlenir.
    ref.watch(appRefreshProvider);
    // L2-180: an active subscriber (Plus, Pro or Premium) never sees an offer,
    // whatever the store answers or whether it answers at all: the decision
    // reads the local entitlement only, never the product list.
    // L2-181: while the server's answer for an account just signed in is
    // open, neither a right nor an offer is shown (the storage may still be
    // the account before).
    if (_signInCheck.storageMoving) return _checkingContent(l10n);
    // A right this phone knows for this account is shown at once.
    if (_isSubscribed()) return _subscribedContent(l10n);
    final check = _signInCheck.current;
    if (check == EntitlementCheckPhase.checking) {
      return _checkingContent(l10n);
    }
    // The answer could not be read: a right this phone knows stayed above;
    // nothing is offered to someone who may hold one already.
    if (check == EntitlementCheckPhase.failed) {
      return _checkFailedContent(l10n);
    }

    final products = productsAsync.value;
    final loading = productsAsync.isLoading;
    final failed =
        productsAsync.hasError ||
        (products != null && products.isEmpty && !loading);
    // From 2.0 the app offers the monthly plan only. A yearly plan is never
    // drawn or selected; holders of one keep it and can restore it.
    final selected = products == null
        ? null
        : _find(products, SubscriptionTier.pro, SubscriptionPeriod.monthly);
    final storeReady = selected != null;

    return [
      Text(l10n.pw2TableTitle, style: LifeType.sectionLabel(context)),
      const SizedBox(height: 10),
      _ComparisonTable(
        l10n: l10n,
        // Rule 2026-10-23: no AI promise until the provider is live.
        aiAvailable: watchAiAvailable(ref),
        premiumPrice: selected?.price,
      ),
      const SizedBox(height: 20),

      // Durum varyantı
      if (failed && !storeReady)
        _StoreFailBlock(l10n: l10n, onRetry: _retryProducts)
      else
        Container(
          padding: const EdgeInsetsDirectional.only(start: 12),
          decoration: BoxDecoration(
            border: BorderDirectional(
              start: BorderSide(color: LifePalette.of(context).line, width: 2),
            ),
          ),
          child: Text(
            '"${l10n.pw2OfferConfirmationNote}"',
            style: LifeType.aiVoice(context).copyWith(
              fontSize: 13,
              color: LifePalette.of(context).inkSecondary,
            ),
          ),
        ),
      const SizedBox(height: 16),

      // L2-180: everything the buyer must read stays ABOVE the purchase
      // button: price from the store, period, automatic renewal, end of a
      // trial, the way to cancel, and the immediate start.
      _PurchaseTerms(l10n: l10n, price: selected?.price),
      const SizedBox(height: 22),

      // ── CTA yığını — "Ücretsiz devam et" EŞİT görünür ──
      SizedBox(
        width: double.infinity,
        height: 48,
        child: FilledButton(
          key: const ValueKey('premium-purchase-button'),
          // Zaten-abone koruması: etkin yetki varken satın alma başlatılmaz.
          onPressed: (_isPurchasing || selected == null) ? null : _onContinue,
          style: FilledButton.styleFrom(
            backgroundColor: LifePalette.of(context).accent,
            foregroundColor: LifePalette.of(context).bgPrimary,
            // accentSoft yarı saydamdır (rgba .08); opak yüzey için bgPrimary
            // üzerine karıştırılır, metin inkSecondary (≥4.5:1).
            disabledBackgroundColor: Color.alphaBlend(
              LifePalette.of(context).accentSoft,
              LifePalette.of(context).bgPrimary,
            ),
            disabledForegroundColor: LifePalette.of(context).inkSecondary,
            shape: const StadiumBorder(),
            textStyle: LifeType.body(
              context,
            ).copyWith(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          child: Text(l10n.pw2GoPro),
        ),
      ),
      if (selected == null) ...[
        const SizedBox(height: 6),
        Center(
          child: Text(
            l10n.pw2CtaWaitsPrice,
            style: LifeType.caption(context).copyWith(
              fontSize: 12,
              color: LifePalette.of(context).inkTertiary,
            ),
          ),
        ),
      ],
      const SizedBox(height: 12),
      SizedBox(
        width: double.infinity,
        height: 48,
        child: OutlinedButton(
          onPressed: () => Navigator.of(context).maybePop(),
          style: OutlinedButton.styleFrom(
            foregroundColor: LifePalette.of(context).inkPrimary,
            side: BorderSide(color: LifePalette.of(context).line),
            shape: const StadiumBorder(),
            textStyle: LifeType.body(
              context,
            ).copyWith(fontSize: 15, fontWeight: FontWeight.w500),
          ),
          child: Text(l10n.onb2ContinueFree),
        ),
      ),
      if (failed && !storeReady) ...[
        const SizedBox(height: 10),
        Center(
          child: Text(
            l10n.pw2FreeWorks,
            textAlign: TextAlign.center,
            style: LifeType.caption(context).copyWith(
              fontSize: 12,
              color: LifePalette.of(context).inkTertiary,
            ),
          ),
        ),
      ],
    ];
  }

  /// L-077/L-081: `(tier, period)` İKİLİSİYLE arar. Eski hâli tier için İLK
  /// ürünü seçiyordu — iki Pro SKU'su varken hangisinin geleceği sıralamaya
  /// kalıyordu.
  SubscriptionProduct? _find(
    List<SubscriptionProduct> products,
    SubscriptionTier tier,
    SubscriptionPeriod period,
  ) {
    return products.cast<SubscriptionProduct?>().firstWhere(
      (p) =>
          p != null &&
          SubscriptionService.isNewSaleProductId(p.id) &&
          p.tier == tier &&
          p.period == period,
      orElse: () => null,
    );
  }

  /// Plus, Pro or Premium that has not run out. Reads the local entitlement.
  bool _isSubscribed() {
    final tier = ref.read(premiumServiceProvider).currentTier;
    return tier == PremiumTier.plus || tier == PremiumTier.pro;
  }

  /// Nothing is missing then, so a refused purchase needs no explanation. A
  /// Plus holder, or one whose right is not confirmed yet, reads the reason.
  bool _hasConfirmedPremium() {
    final premium = ref.read(premiumServiceProvider);
    return premium.currentTier == PremiumTier.pro &&
        premium.isEntitlementVerified;
  }

  /// The store's own page: the only place where a subscription ends.
  Future<void> _openStoreSubscriptions() async {
    final opened = await openStoreSubscriptions();
    if (!opened && mounted) {
      setState(
        () => _errorMessage = AppLocalizations.of(context)!.genericError,
      );
    }
  }

  /// L2-181: an old Plus plan can still renew or be restored, and a function
  /// outside it leads here. Plus is not Premium, so the screen says what Plus
  /// includes and how to change. It offers no second plan beside a running one.
  List<Widget> _plusContent(AppLocalizations l10n) => [
    Container(
      key: const ValueKey('paywall-subscribed'),
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        border: Border.all(color: LifePalette.of(context).line),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.paywallPlusTitle,
            style: LifeType.body(context).copyWith(fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 8),
          for (final row in [
            l10n.pw2RowTrackers,
            l10n.pw2RowMonthly,
            l10n.settingsRowDoctorReportTitle,
            if (watchAiAvailable(ref)) l10n.pw2RowAiJournal,
          ])
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                '✓ $row',
                semanticsLabel: row,
                style: LifeType.body(context),
              ),
            ),
          const SizedBox(height: 8),
          Text(l10n.paywallPlusOther, style: LifeType.body(context)),
        ],
      ),
    ),
    const SizedBox(height: 12),
    SizedBox(
      width: double.infinity,
      child: OutlinedButton(
        key: const ValueKey('paywall-manage-subscription'),
        onPressed: _openStoreSubscriptions,
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(48, 48),
          foregroundColor: LifePalette.of(context).inkPrimary,
          side: BorderSide(color: LifePalette.of(context).line),
          shape: const StadiumBorder(),
        ),
        child: Text(
          l10n.paywallManageSubscription,
          textAlign: TextAlign.center,
        ),
      ),
    ),
  ];

  /// L2-181: the account was just signed in; its purchases are being read.
  List<Widget> _checkingContent(AppLocalizations l10n) => [
    Semantics(
      liveRegion: true,
      child: Container(
        key: const ValueKey('paywall-checking-account'),
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: LifePalette.of(context).line),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Row(
          children: [
            const ExcludeSemantics(
              child: SizedBox(
                width: 20,
                height: 20,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                l10n.pw2CheckingAccount,
                style: LifeType.body(context),
              ),
            ),
          ],
        ),
      ),
    ),
    const SizedBox(height: 12),
    _closeButton(l10n),
  ];

  /// L2-181: the server could not be asked; the person reads it, can ask
  /// again, and is offered nothing meanwhile.
  List<Widget> _checkFailedContent(AppLocalizations l10n) => [
    _CheckFailedNote(l10n: l10n, onRetry: _signInCheck.retry),
    const SizedBox(height: 12),
    _closeButton(l10n),
  ];

  Widget _closeButton(AppLocalizations l10n) => ConstrainedBox(
    constraints: const BoxConstraints(minWidth: double.infinity, minHeight: 48),
    child: OutlinedButton(
      onPressed: () => Navigator.of(context).maybePop(),
      style: OutlinedButton.styleFrom(
        foregroundColor: LifePalette.of(context).inkPrimary,
        side: BorderSide(color: LifePalette.of(context).line),
        shape: const StadiumBorder(),
      ),
      child: Text(l10n.close),
    ),
  );

  List<Widget> _subscribedContent(AppLocalizations l10n) => [
    if (ref.read(premiumServiceProvider).currentTier == PremiumTier.plus)
      ..._plusContent(l10n)
    else
      Container(
        key: const ValueKey('paywall-subscribed'),
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: LifePalette.of(context).line),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          l10n.pw2AlreadyPremium,
          style: LifeType.body(context).copyWith(fontWeight: FontWeight.w600),
        ),
      ),
    const SizedBox(height: 12),
    SizedBox(
      width: double.infinity,
      height: 48,
      child: OutlinedButton(
        onPressed: () => Navigator.of(context).maybePop(),
        style: OutlinedButton.styleFrom(
          foregroundColor: LifePalette.of(context).inkPrimary,
          side: BorderSide(color: LifePalette.of(context).line),
          shape: const StadiumBorder(),
        ),
        child: Text(l10n.close),
      ),
    ),
  ];

  /// Another step begins: the answers told before go, a late one to an earlier
  /// Restore is not told any more.
  void _clearAnswers() {
    ScaffoldMessenger.of(context).settle(Matter.purchase);
    setState(() {
      _errorMessage = null;
      _restoreError = null;
      _refusal = null;
      _restoreAsked = false;
    });
  }

  void _retryProducts() {
    // A Restore that still runs keeps its answer.
    if (!_isPurchasing) _clearAnswers();
    ref.invalidate(subscriptionProductsProvider);
  }

  Future<void> _onContinue() async {
    _clearAnswers();

    // Savunma denetimi: etkin yetki varsa purchase() asla çağrılmaz.
    if (_isSubscribed()) return;

    final productsAsync = ref.read(subscriptionProductsProvider);
    final products = productsAsync.value ?? const [];
    final product = _find(
      products,
      SubscriptionTier.pro,
      SubscriptionPeriod.monthly,
    );

    if (product == null) {
      setState(() {
        _errorMessage = AppLocalizations.of(
          context,
        )!.miscPaywallProductUnavailable;
      });
      return;
    }

    setState(() => _isPurchasing = true);
    try {
      final result = await ref
          .read(subscriptionServiceProvider)
          .purchase(product);
      if (!mounted) return;

      final l10n = AppLocalizations.of(context)!;
      switch (result) {
        case PurchaseSuccess():
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text(l10n.subscriptionActivated)));
          Navigator.of(context).maybePop();
        case PurchaseCancelled():
          break;
        case PurchasePending():
          setState(() {
            _errorMessage = l10n.miscPaywallPurchasePending;
          });
        case PurchaseError():
          setState(() => _errorMessage = result.message);
      }
    } catch (e, st) {
      // purchase() içindeki beklenmedik istisnalar butonu sonsuz spinner'da
      // BIRAKMAMALI — kullanıcıya mesaj göster (ham metin yok, LIFE-177e).
      if (!mounted) return;
      setState(() {
        _errorMessage = appFailureMessage(
          AppLocalizations.of(context)!,
          appFailureFrom(e, st),
        ).toString();
      });
    } finally {
      if (mounted) setState(() => _isPurchasing = false);
    }
  }

  Future<void> _restorePurchases() async {
    // The answer belongs to the account that asked.
    final account = ScopeService.generation;
    bool moved() =>
        account != ScopeService.generation || _signInCheck.storageMoving;
    ScaffoldMessenger.of(context).settle(Matter.purchase);
    setState(() {
      _isPurchasing = true;
      _errorMessage = null;
      _restoreError = null;
      _restoreAsked = true;
      _refusal = null;
    });
    try {
      await ref.read(subscriptionServiceProvider).restorePurchases();
      if (!mounted || moved()) return;
      // A refusal is the answer; "appears after verification" would contradict
      // it.
      if (_refusal != null && !_hasConfirmedPremium()) return;
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(context).showSnackBar(
        stayingSnackBar(l10n.restoreCompleted, matter: Matter.purchase),
      );
      // The copy describes only the restore request. Draining delivered store
      // events does not establish a verified receipt or completed entitlement.
    } catch (_) {
      if (!mounted || moved()) return;
      final l10n = AppLocalizations.of(context)!;
      setState(
        () => _restoreError = l10n.miscPaywallRestoreFailed(l10n.genericError),
      );
      _showRestoreAnswer();
    } finally {
      if (mounted) setState(() => _isPurchasing = false);
    }
  }
}

// ─────────────────────────────────────────────────────────────────────
// Komponentler (Brief C envanteri)
// ─────────────────────────────────────────────────────────────────────

/// Premium-only yeni satış karşılaştırması — legacy Plus/Pro görünmez.
/// ✓ sage · – ink-tertiary (gri, kırmızı değil) · "5" limiti amber.
class _ComparisonTable extends StatelessWidget {
  const _ComparisonTable({
    required this.l10n,
    required this.premiumPrice,
    required this.aiAvailable,
  });

  final AppLocalizations l10n;
  final String? premiumPrice;
  final bool aiAvailable;

  static const _check = '✓';
  static const _dash = '–';

  @override
  Widget build(BuildContext context) {
    // (etiket, free, premium)
    final rows = <(String, String, String)>[
      (l10n.pw2RowDomains, _check, _check),
      (l10n.pw2RowQuickAdd, _check, _check),
      (l10n.pw2RowWeekly, _check, _check),
      (l10n.pw2RowTrackers, '5', '∞'),
      if (aiAvailable) (l10n.pw2RowAiJournal, _dash, _check),
      // Kapısız: brain içgörü ekranı PremiumFeatureGate arkasında değil.
      (l10n.pw2RowCross, _check, _check),
      (l10n.pw2RowHealth, _check, _check),
      (l10n.pw2RowMonthly, _dash, _check),
      if (aiAvailable) (l10n.pw2RowVoiceZ, _dash, _check),
      (l10n.pw2RowAnalytics, _dash, _check),
      // L2-180: the doctor report is the one export that asks for Premium.
      (l10n.settingsRowDoctorReportTitle, _dash, _check),
      // K7: kullanıcının kendi verisi ücret duvarına girmez (your_data_screen
      // dışa aktarma satırları kapısız).
      (l10n.pw2RowExport, _check, _check),
    ];

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: LifePalette.of(context).line),
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Başlık satırı — yeni satışta tek ürün ailesi Premium'dur.
          Container(
            color: LifePalette.of(context).bgElevated,
            child: Row(
              children: [
                const Expanded(flex: 5, child: SizedBox()),
                _planHeader(
                  context,
                  // YENİ-69 (a): plan adı çevrilir; "Premium" İngilizce kalır.
                  l10n.miscPaywallFree,
                  // Biçimli sıfır DEĞİL, kelime. Eskiden
                  // `NumberFormat.simpleCurrency().format(0)` kullanılıyordu:
                  // o CİHAZ locale'ine göre biçimlenirken (TR'de "TL0,00")
                  // Plus/Pro fiyatları MAĞAZADAN geliyor ($8.99/$15.99) →
                  // aynı tabloda iki para birimi görünüyordu (TR kullanıcı +
                  // US App Store hesabı gerçek kombinasyonu; 2026-07-25 canlı
                  // UI turunda yakalandı). Onboarding 7/7 zaten "Ücretsiz"
                  // diyor — iki yüzey artık aynı dili konuşuyor.
                  l10n.miscPaywallFree,
                  selectable: false,
                  highlighted: false,
                ),
                _planHeader(
                  context,
                  'Premium',
                  premiumPrice ?? '—',
                  selectable: false,
                  highlighted: true,
                ),
              ],
            ),
          ),
          for (var i = 0; i < rows.length; i++)
            Container(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                    color: LifePalette.of(context).line.withValues(alpha: 0.6),
                    width: 0.5,
                  ),
                ),
              ),
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              child: Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: Text(
                      rows[i].$1,
                      style: LifeType.body(context).copyWith(
                        fontSize: 13,
                        color: LifePalette.of(context).inkSecondary,
                      ),
                    ),
                  ),
                  _cell(context, rows[i].$2),
                  _cell(context, rows[i].$3, emphasized: true),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Widget _planHeader(
    BuildContext context,
    String name,
    String price, {
    required bool selectable,
    required bool highlighted,
    VoidCallback? onTap,
  }) {
    return Expanded(
      flex: 2,
      child: GestureDetector(
        onTap: onTap,
        behavior: HitTestBehavior.opaque,
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            border: Border(
              top: BorderSide(
                color: highlighted
                    ? LifePalette.of(context).accent
                    : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Column(
            children: [
              Text(
                name,
                style: LifeType.body(context).copyWith(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: highlighted
                      ? LifePalette.of(context).accent
                      : LifePalette.of(context).inkPrimary,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                price,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: LifeType.caption(context).copyWith(fontSize: 12),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cell(BuildContext context, String v, {bool emphasized = false}) {
    final color = switch (v) {
      _check => LifePalette.of(context).success,
      _dash => LifePalette.of(context).inkTertiary,
      _ => LifePalette.of(context).warning, // sayısal limit (ör. "5") amber
    };
    return Expanded(
      flex: 2,
      child: Text(
        v,
        textAlign: TextAlign.center,
        style: LifeType.body(context).copyWith(
          fontSize: 13,
          color: color,
          fontWeight: emphasized && v == _check ? FontWeight.w700 : null,
        ),
      ),
    );
  }
}

/// L2-180: the facts a buyer must be able to read before the purchase
/// button. The price is the store's own text; nothing is fixed in the app.
/// No line is clipped (`maxLines` unset), so very large text only makes the
/// block longer inside the scrolling page.
class _PurchaseTerms extends StatelessWidget {
  const _PurchaseTerms({required this.l10n, required this.price});

  final AppLocalizations l10n;
  final String? price;

  @override
  Widget build(BuildContext context) {
    final p = LifePalette.of(context);
    final lines = <(String, String)>[
      if (price != null) ('price-period', l10n.pw2TermsPricePeriod(price!)),
      ('renewal', l10n.pw2TermsRenewal),
      ('trial-end', l10n.pw2TermsTrialEnd),
      ('cancel', l10n.pw2TermsCancel),
      ('immediate-start', l10n.pw2TermsImmediateStart),
    ];
    return Column(
      key: const ValueKey('paywall-purchase-terms'),
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        for (final (key, text) in lines)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Text(
              text,
              key: ValueKey('paywall-term-$key'),
              style: key == 'price-period'
                  ? LifeType.body(
                      context,
                    ).copyWith(fontWeight: FontWeight.w600, color: p.inkPrimary)
                  : LifeType.caption(context).copyWith(
                      fontSize: 13,
                      height: 1.4,
                      color: p.inkSecondary,
                    ),
            ),
          ),
      ],
    );
  }
}

/// Mağazaya ulaşılamadı bloğu: "—" + Retry (PriceBlock).
/// L2-181: the server could not be asked about this account's purchases.
/// Nothing is claimed; the person reads it and can ask again.
class _CheckFailedNote extends StatelessWidget {
  const _CheckFailedNote({required this.l10n, required this.onRetry});

  final AppLocalizations l10n;
  final Future<void> Function() onRetry;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      liveRegion: true,
      child: Container(
        key: const ValueKey('paywall-check-failed'),
        width: double.infinity,
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          border: Border.all(color: LifePalette.of(context).line),
          borderRadius: BorderRadius.circular(12),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(l10n.pw2CheckFailed, style: LifeType.body(context)),
            const SizedBox(height: 8),
            TextButton(
              key: const ValueKey('paywall-check-retry'),
              onPressed: () => unawaited(onRetry()),
              style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
              child: Text(l10n.retry),
            ),
          ],
        ),
      ),
    );
  }
}

class _StoreFailBlock extends StatelessWidget {
  const _StoreFailBlock({required this.l10n, required this.onRetry});

  final AppLocalizations l10n;
  final VoidCallback onRetry;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LifePalette.of(context).bgInset,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text(
            '—',
            style: LifeType.numLarge(context).copyWith(
              fontSize: 30,
              color: LifePalette.of(context).inkTertiary,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            l10n.pw2StoreFailMsg,
            textAlign: TextAlign.center,
            style: LifeType.caption(
              context,
            ).copyWith(fontSize: 12, height: 1.5),
          ),
          const SizedBox(height: 10),
          TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh, size: 16),
            style: TextButton.styleFrom(
              foregroundColor: LifePalette.of(context).accent,
            ),
            label: Text(l10n.retry),
          ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  final String message;
  const _ErrorBanner({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 10),
      margin: const EdgeInsets.only(top: 4),
      decoration: BoxDecoration(
        border: Border(
          left: BorderSide(color: LifePalette.of(context).danger, width: 2),
        ),
      ),
      child: Text(
        message,
        style: LifeType.aiVoice(
          context,
        ).copyWith(fontSize: 13.5, color: LifePalette.of(context).inkSecondary),
      ),
    );
  }
}
