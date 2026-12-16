import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:lifeos/core/config/legal_urls.dart';
import 'package:lifeos/core/error/app_failure_from.dart';
import 'package:lifeos/core/error/app_failure_message.dart';
import 'package:lifeos/core/services/app_refresh.dart';
import 'package:lifeos/core/services/premium_service.dart';
import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/life_strings.dart';
import 'package:lifeos/shared/design/life_strings_ben_c.dart';
import 'package:lifeos/shared/design/tokens.dart';
import 'package:lifeos/app/di/ai_gateway_providers.dart';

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
  /// L-077: aylık/yıllık seçimi. Yıllık ürün mağazadan YÜKLENMEDİKÇE seçici
  /// çizilmez ve bu alan `monthly` kalır — konsolda SKU yokken paywall'da
  /// hiçbir yıllık öge görünmez.
  SubscriptionPeriod _selectedPeriod = SubscriptionPeriod.monthly;
  bool _isPurchasing = false;
  String? _errorMessage;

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
  }

  @override
  void dispose() {
    _termsTap.dispose();
    _privacyTap.dispose();
    super.dispose();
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
                padding: const EdgeInsets.fromLTRB(24, 8, 24, 28),
                children: [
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
    // Satılan ürün Pro'dur: yalnız Pro iken satın alma engellenir (Plus
    // tutucusu önceki gibi Pro alabilir).
    ref.watch(appRefreshProvider);
    final alreadyEntitled =
        ref.watch(premiumServiceProvider).currentTier == PremiumTier.pro;
    final products = productsAsync.value;
    final loading = productsAsync.isLoading;
    final failed =
        productsAsync.hasError ||
        (products != null && products.isEmpty && !loading);
    final premiumMonthly = products == null
        ? null
        : _find(products, SubscriptionTier.pro, SubscriptionPeriod.monthly);
    final premiumYearly = products == null
        ? null
        : _find(products, SubscriptionTier.pro, SubscriptionPeriod.yearly);
    final storeReady = premiumMonthly != null || premiumYearly != null;

    // L-077: yıllık yalnız Pro'da var (K17). Seçili tier'da yıllık ürün
    // yoksa periyot fiilen aylıktır — `_selectedPeriod` ne olursa olsun
    // yanlış ürüne düşülmez.
    final effectivePeriod = premiumYearly == null
        ? SubscriptionPeriod.monthly
        : _selectedPeriod;

    final selected = effectivePeriod == SubscriptionPeriod.yearly
        ? premiumYearly
        : premiumMonthly;

    return [
      Text(l10n.pw2TableTitle, style: LifeType.sectionLabel(context)),
      const SizedBox(height: 10),
      _ComparisonTable(
        l10n: l10n,
        // Owner rule 2026-10-23: no AI promise until the provider is live.
        aiAvailable: watchAiAvailable(ref),
        premiumPrice:
            (effectivePeriod == SubscriptionPeriod.yearly
                ? premiumYearly?.price
                : premiumMonthly?.price) ??
            premiumMonthly?.price ??
            premiumYearly?.price,
      ),
      const SizedBox(height: 20),

      // L-077: aylık/yıllık seçici — YALNIZ yıllık ürün mağazadan gerçekten
      // yüklendiyse çizilir. "%X tasarruf" rozeti iki fiyat da aynı para
      // biriminde bilindiğinde hesaplanır; bilinemiyorsa çizilmez, UYDURULMAZ.
      if (premiumYearly != null) ...[
        _PeriodSelector(
          l10n: l10n,
          selected: effectivePeriod,
          savingsPercent: _yearlySavingsPercent(premiumMonthly, premiumYearly),
          onSelect: (p) => setState(() => _selectedPeriod = p),
        ),
        const SizedBox(height: 16),
      ],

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
      const SizedBox(height: 22),

      // ── CTA yığını — "Ücretsiz devam et" EŞİT görünür ──
      SizedBox(
        width: double.infinity,
        height: 48,
        child: FilledButton(
          key: const ValueKey('premium-purchase-button'),
          // Zaten-abone koruması: etkin yetki varken satın alma başlatılmaz.
          onPressed: (_isPurchasing || selected == null || alreadyEntitled)
              ? null
              : _onContinue,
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
          child: Text(alreadyEntitled ? l10n.pw2AlreadyPremium : l10n.pw2GoPro),
        ),
      ),
      const SizedBox(height: 6),
      Center(
        child: Text(
          selected == null
              ? l10n.pw2CtaWaitsPrice
              // L-077/L-081: yıllık ürünün altında "/ay" yazmaz — periyoda
              // göre doğru etiket.
              : (selected.period == SubscriptionPeriod.yearly
                    ? l10n.pw2PriceCaptionYearly(selected.price)
                    : l10n.pw2PriceCaption(selected.price)),
          style: LifeType.caption(
            context,
          ).copyWith(fontSize: 12, color: LifePalette.of(context).inkTertiary),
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

  /// Yıllığın 12×aylığa göre yüzde tasarrufu. İki fiyat da bilinmiyorsa,
  /// para birimleri farklıysa ya da sonuç mantıklı aralıkta değilse `null` —
  /// rozet çizilmez, tahmin yazılmaz.
  int? _yearlySavingsPercent(
    SubscriptionProduct? monthly,
    SubscriptionProduct? yearly,
  ) {
    if (monthly == null || yearly == null) return null;
    if (monthly.currencyCode != yearly.currencyCode) return null;
    if (monthly.rawPrice <= 0 || yearly.rawPrice <= 0) return null;
    final percent = (100 - (yearly.rawPrice / (monthly.rawPrice * 12) * 100))
        .round();
    if (percent < 1 || percent > 99) return null;
    return percent;
  }

  void _retryProducts() {
    setState(() => _errorMessage = null);
    ref.invalidate(subscriptionProductsProvider);
  }

  Future<void> _onContinue() async {
    setState(() => _errorMessage = null);

    // Savunma denetimi: etkin yetki varsa purchase() asla çağrılmaz.
    if (ref.read(premiumServiceProvider).currentTier == PremiumTier.pro) {
      return;
    }

    final productsAsync = ref.read(subscriptionProductsProvider);
    final products = productsAsync.value ?? const [];
    // `_content` ile AYNI etkin-periyot kuralı: seçili tier'da yıllık ürün
    // yoksa aylık alınır — ekranda gösterilenle satın alınan hep aynı ürün.
    final yearly = _find(
      products,
      SubscriptionTier.pro,
      SubscriptionPeriod.yearly,
    );
    final period = yearly == null
        ? SubscriptionPeriod.monthly
        : _selectedPeriod;
    final product = _find(products, SubscriptionTier.pro, period);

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
    setState(() {
      _isPurchasing = true;
      _errorMessage = null;
    });
    try {
      await ref.read(subscriptionServiceProvider).restorePurchases();
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(l10n.restoreCompleted)));
      // The copy describes only the restore request. Draining delivered store
      // events does not establish a verified receipt or completed entitlement.
    } catch (_) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      setState(
        () => _errorMessage = l10n.miscPaywallRestoreFailed(l10n.genericError),
      );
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

/// L-077: aylık/yıllık periyot seçici — yalnız yıllık ürün mağazadan
/// yüklendiyse çizilir. Tasarruf rozeti `savingsPercent` null ise görünmez
/// (uydurma yüzde yok).
class _PeriodSelector extends StatelessWidget {
  const _PeriodSelector({
    required this.l10n,
    required this.selected,
    required this.savingsPercent,
    required this.onSelect,
  });

  final AppLocalizations l10n;
  final SubscriptionPeriod selected;
  final int? savingsPercent;
  final ValueChanged<SubscriptionPeriod> onSelect;

  @override
  Widget build(BuildContext context) {
    Widget option(SubscriptionPeriod period, String label, {String? badge}) {
      final active = selected == period;
      final p = LifePalette.of(context);
      final ls = LifeStrings.of(context);
      return Expanded(
        child: Semantics(
          button: true,
          selected: active,
          // Renk tek başına anlam taşımaz: durum metni de okunur.
          value: active ? ls.cPlanSelected : ls.cPlanNotSelected,
          excludeSemantics: false,
          child: GestureDetector(
            onTap: () => onSelect(period),
            behavior: HitTestBehavior.opaque,
            child: Container(
              constraints: const BoxConstraints(minHeight: 48),
              padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
              decoration: BoxDecoration(
                color: active ? p.bgElevated : Colors.transparent,
                borderRadius: BorderRadius.circular(LifeTokens.radiusSm),
                border: Border.all(
                  color: active ? p.accent : Colors.transparent,
                  width: active ? 1.5 : 1,
                ),
              ),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  // Seçim halkası 22px
                  Container(
                    width: 22,
                    height: 22,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: active ? p.accent : p.inkSecondary,
                        width: 2,
                      ),
                    ),
                    alignment: Alignment.center,
                    child: active
                        ? Container(
                            width: 10,
                            height: 10,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: p.accent,
                            ),
                          )
                        : null,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          label,
                          style: LifeType.body(context).copyWith(
                            fontSize: 14,
                            fontWeight: active
                                ? FontWeight.w600
                                : FontWeight.w500,
                            color: active ? p.inkPrimary : p.inkSecondary,
                          ),
                        ),
                        if (badge != null) ...[
                          const SizedBox(height: 2),
                          Text(
                            badge,
                            style: LifeType.caption(context).copyWith(
                              fontSize: 12,
                              color: p.success,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        border: Border.all(color: LifePalette.of(context).line),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          option(SubscriptionPeriod.monthly, l10n.pw2PeriodMonthly),
          const SizedBox(width: 4),
          option(
            SubscriptionPeriod.yearly,
            l10n.pw2PeriodYearly,
            badge: savingsPercent == null
                ? null
                : l10n.pw2YearlySavings(savingsPercent!),
          ),
        ],
      ),
    );
  }
}

/// Mağazaya ulaşılamadı bloğu: "—" + Retry (PriceBlock).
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
  const _ErrorBanner({required this.message});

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
