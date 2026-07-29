import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:lifeos/core/config/legal_urls.dart';
import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/l10n/app_localizations.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// Push the full-screen paywall as a modal route.
Future<void> showPaywall(
  BuildContext context, {
  SubscriptionTier highlight = SubscriptionTier.pro,
  String? contextLabel,
}) async {
  await Navigator.of(context, rootNavigator: true).push(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => PaywallScreen(
        highlightTier: highlight,
        contextLabel: contextLabel,
      ),
    ),
  );
}

/// `/paywall` — V2 (Claude Design Brief C, handoff 2026-06-11).
///
/// İlke: fiyat HER ZAMAN mağazadan (sabit fiyat yok); Free dürüst
/// (küçümseme dili yok); "Free ile devam et" primary CTA ile EŞİT görünür;
/// dark pattern yok (sahte sayaç/suçlayıcı vazgeçme yasak).
///
/// Durum varyantları:
///  - Trial'lı ürün: 3-node tarihli zaman çizelgesi (Finch pattern).
///    Konsollarda 14g intro offer TANIMLANINCA
///    `--dart-define=PAYWALL_TRIAL_DAYS=14` ile açılır — store'da olmayan
///    bir denemeyi göstermek 3.1.2 ihlali olurdu, default KAPALI.
///  - Trial'sız: çizelge yok + dürüst "deneme yok ama Free tam" cümlesi.
///  - Ürün yüklenemedi: "—" + Retry; satın alma CTA'sı fiyat gelene dek
///    pasif; "Free her zaman çalışır" güvencesi.
class PaywallScreen extends ConsumerStatefulWidget {
  const PaywallScreen({
    super.key,
    this.highlightTier = SubscriptionTier.pro,
    this.contextLabel,
  });

  final SubscriptionTier highlightTier;
  final String? contextLabel;

  /// 14 gün FREE_TRIAL her iki mağazada da TANIMLI (2026-06-12, API ile:
  /// ASC subscriptionIntroductoryOffers 175 bölge ×2 sub; Play trial14
  /// offer'ları monthly base plan'larda ACTIVE) → çizelge varsayılan açık.
  /// Mağaza tarafı değişirse --dart-define=PAYWALL_TRIAL_DAYS=0 ile kapat.
  static const int kTrialDays =
      int.fromEnvironment('PAYWALL_TRIAL_DAYS', defaultValue: 14);

  @override
  ConsumerState<PaywallScreen> createState() => _PaywallScreenState();
}

class _PaywallScreenState extends ConsumerState<PaywallScreen> {
  late SubscriptionTier _selectedTier;

  /// L-077: aylık/yıllık seçimi. Yıllık ürün mağazadan YÜKLENMEDİKÇE seçici
  /// çizilmez ve bu alan `monthly` kalır — konsolda SKU yokken paywall'da
  /// hiçbir yıllık öge görünmez.
  SubscriptionPeriod _selectedPeriod = SubscriptionPeriod.monthly;
  bool _isPurchasing = false;
  String? _errorMessage;

  // Apple 3.1.2: the paywall must carry FUNCTIONAL Terms of Use (EULA)
  // and Privacy Policy links — underlined-but-dead text gets rejected.
  //
  // URL'ler `core/config/legal_urls.dart`'tan gelir: gizlilik metni yasal
  // sitede AYRI SAYFA DEĞİL, ana sayfadaki `#privacy` çapasıdır —
  // `/privacy` 404 döner (2026-07-24 canlı simülatör turunda yakalandı).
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
    _selectedTier = widget.highlightTier == SubscriptionTier.free
        ? SubscriptionTier.pro
        : widget.highlightTier;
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
      backgroundColor: LifeTokens.bgPrimary,
      body: SafeArea(
        child: Column(
          children: [
            // Top bar: close · restore
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 12, 4),
              child: Row(
                children: [
                  GestureDetector(
                    onTap: () => Navigator.of(context).maybePop(),
                    child: Text(
                      '✕',
                      style: LifeType.body(context).copyWith(
                        fontSize: 18,
                        color: LifeTokens.inkTertiary,
                      ),
                    ),
                  ),
                  const Spacer(),
                  TextButton(
                    onPressed: _isPurchasing ? null : _restorePurchases,
                    style: TextButton.styleFrom(
                      foregroundColor: LifeTokens.inkSecondary,
                      textStyle: LifeType.body(context).copyWith(fontSize: 13),
                    ),
                    child: Text(l10n.restorePurchases),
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
                    style: LifeType.h1(context)
                        .copyWith(fontSize: 27, height: 1.12),
                  ),
                  const SizedBox(height: 10),
                  Container(
                    padding: const EdgeInsets.only(left: 12),
                    decoration: const BoxDecoration(
                      border: Border(
                        left:
                            BorderSide(color: LifeTokens.accent, width: 2),
                      ),
                    ),
                    child: Text('"${l10n.pw2HeroSub}"',
                        style: LifeType.aiVoice(context)),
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
                          fontSize: 11.5, color: LifeTokens.inkTertiary),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Center(
                    child: Text(
                      l10n.paywallFreeTierPromise,
                      textAlign: TextAlign.center,
                      style: LifeType.caption(context).copyWith(
                          fontSize: 11.5, color: LifeTokens.inkTertiary),
                    ),
                  ),
                  const SizedBox(height: 24),

                  // ── Legal footer (her varyantta) ──
                  Container(
                    padding: const EdgeInsets.only(top: 18),
                    decoration: const BoxDecoration(
                      border:
                          Border(top: BorderSide(color: LifeTokens.line)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(l10n.miscPaywallDisclaimerHeader,
                            style: LifeType.sectionLabel(context)),
                        const SizedBox(height: 8),
                        Text.rich(
                          TextSpan(
                            style: LifeType.caption(context).copyWith(
                              fontSize: 11.5,
                              height: 1.6,
                              color: LifeTokens.inkTertiary,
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
                                style: const TextStyle(
                                  color: LifeTokens.inkSecondary,
                                ),
                              ),
                              const TextSpan(text: ' · '),
                              TextSpan(
                                text: l10n.miscPaywallTermsOfUse,
                                recognizer: _termsTap,
                                style: const TextStyle(
                                  color: LifeTokens.inkSecondary,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                              const TextSpan(text: ' · '),
                              TextSpan(
                                text: l10n.miscPaywallPrivacyNotice,
                                recognizer: _privacyTap,
                                style: const TextStyle(
                                  color: LifeTokens.inkSecondary,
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
    final products = productsAsync.value;
    final loading = productsAsync.isLoading;
    final failed = productsAsync.hasError ||
        (products != null && products.isEmpty && !loading);
    final plus = products == null
        ? null
        : _find(products, SubscriptionTier.plus, SubscriptionPeriod.monthly);
    final proMonthly = products == null
        ? null
        : _find(products, SubscriptionTier.pro, SubscriptionPeriod.monthly);
    final proYearly = products == null
        ? null
        : _find(products, SubscriptionTier.pro, SubscriptionPeriod.yearly);
    final storeReady = plus != null || proMonthly != null || proYearly != null;

    // L-077: yıllık yalnız Pro'da var (K17). Seçili tier'da yıllık ürün
    // yoksa periyot fiilen aylıktır — `_selectedPeriod` ne olursa olsun
    // yanlış ürüne düşülmez.
    final yearlyForTier =
        _selectedTier == SubscriptionTier.pro ? proYearly : null;
    final effectivePeriod = yearlyForTier == null
        ? SubscriptionPeriod.monthly
        : _selectedPeriod;

    final selected = _selectedTier == SubscriptionTier.plus
        ? plus
        : (effectivePeriod == SubscriptionPeriod.yearly
            ? proYearly
            : proMonthly);

    return [
      Text(l10n.pw2TableTitle, style: LifeType.sectionLabel(context)),
      const SizedBox(height: 10),
      _ComparisonTable(
        l10n: l10n,
        plusPrice: plus?.price,
        // v2 P2 (adversarial tur): tablo SEÇİLİ periyodun fiyatını gösterir.
        // Sabit "aylık" iken yıllık seçilince aynı ekranda Pro sütununda
        // ₺149,99, CTA altında ₺1.199,99/yıl yazıyordu.
        proPrice: (effectivePeriod == SubscriptionPeriod.yearly
                ? proYearly?.price
                : proMonthly?.price) ??
            proMonthly?.price ??
            proYearly?.price,
        selected: _selectedTier,
        // v2 P2: tier değişince periyot AYLIĞA döner — "yapışkan yıllık"
        // kullanıcının bu turda seçmediği bir plana geri götürüyordu.
        onSelect: (t) => setState(() {
          _selectedTier = t;
          _selectedPeriod = SubscriptionPeriod.monthly;
        }),
      ),
      const SizedBox(height: 20),

      // L-077: aylık/yıllık seçici — YALNIZ yıllık ürün mağazadan gerçekten
      // yüklendiyse çizilir. "%X tasarruf" rozeti iki fiyat da aynı para
      // biriminde bilindiğinde hesaplanır; bilinemiyorsa çizilmez, UYDURULMAZ.
      if (yearlyForTier != null) ...[
        _PeriodSelector(
          l10n: l10n,
          selected: effectivePeriod,
          savingsPercent: _yearlySavingsPercent(proMonthly, proYearly),
          onSelect: (p) => setState(() => _selectedPeriod = p),
        ),
        const SizedBox(height: 16),
      ],

      // Durum varyantı
      if (failed && !storeReady)
        _StoreFailBlock(
          l10n: l10n,
          onRetry: _retryProducts,
        )
      else if (PaywallScreen.kTrialDays > 0 &&
          effectivePeriod == SubscriptionPeriod.monthly)
        _TrialTimeline(l10n: l10n, days: PaywallScreen.kTrialDays)
      else if (effectivePeriod == SubscriptionPeriod.yearly)
        // K17: deneme yalnız aylık planlarda — yıllık seçiliyken dürüst not.
        Container(
          padding: const EdgeInsets.only(left: 12),
          decoration: const BoxDecoration(
            border:
                Border(left: BorderSide(color: LifeTokens.line, width: 2)),
          ),
          child: Text(
            '"${l10n.pw2YearlyTrialNote}"',
            style: LifeType.aiVoice(context)
                .copyWith(fontSize: 13, color: LifeTokens.inkSecondary),
          ),
        )
      else
        // Trial'sız dürüst not.
        Container(
          padding: const EdgeInsets.only(left: 12),
          decoration: const BoxDecoration(
            border:
                Border(left: BorderSide(color: LifeTokens.line, width: 2)),
          ),
          child: Text(
            '"${l10n.pw2NoTrialNote}"',
            style: LifeType.aiVoice(context)
                .copyWith(fontSize: 13, color: LifeTokens.inkSecondary),
          ),
        ),
      const SizedBox(height: 22),

      // ── CTA yığını — "Free ile devam et" EŞİT görünür ──
      SizedBox(
        width: double.infinity,
        height: 48,
        child: FilledButton(
          onPressed:
              (_isPurchasing || selected == null) ? null : _onContinue,
          style: FilledButton.styleFrom(
            backgroundColor: LifeTokens.accent,
            foregroundColor: LifeTokens.bgPrimary,
            disabledBackgroundColor: LifeTokens.accentSoft,
            shape: const StadiumBorder(),
            textStyle: LifeType.body(context)
                .copyWith(fontSize: 15, fontWeight: FontWeight.w600),
          ),
          child: Text(
            // K17: deneme yalnız aylıklarda — yıllık üründe deneme CTA'sı
            // göstermek 3.1.2 yalanı olurdu.
            PaywallScreen.kTrialDays > 0 &&
                    selected != null &&
                    selected.period == SubscriptionPeriod.monthly
                ? l10n.pw2TrialCta
                : (_selectedTier == SubscriptionTier.plus
                    ? l10n.pw2GoPlus
                    : l10n.pw2GoPro),
          ),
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
          style: LifeType.caption(context)
              .copyWith(fontSize: 11.5, color: LifeTokens.inkTertiary),
        ),
      ),
      const SizedBox(height: 12),
      SizedBox(
        width: double.infinity,
        height: 48,
        child: OutlinedButton(
          onPressed: () => Navigator.of(context).maybePop(),
          style: OutlinedButton.styleFrom(
            foregroundColor: LifeTokens.inkPrimary,
            side: const BorderSide(color: LifeTokens.line),
            shape: const StadiumBorder(),
            textStyle: LifeType.body(context)
                .copyWith(fontSize: 15, fontWeight: FontWeight.w500),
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
            style: LifeType.caption(context)
                .copyWith(fontSize: 11, color: LifeTokens.inkTertiary),
          ),
        ),
      ],
    ];
  }

  /// L-077/L-081: `(tier, period)` İKİLİSİYLE arar. Eski hâli tier için İLK
  /// ürünü seçiyordu — iki Pro SKU'su varken hangisinin geleceği sıralamaya
  /// kalıyordu.
  SubscriptionProduct? _find(List<SubscriptionProduct> products,
      SubscriptionTier tier, SubscriptionPeriod period) {
    return products.cast<SubscriptionProduct?>().firstWhere(
          (p) => p?.tier == tier && p?.period == period,
          orElse: () => null,
        );
  }

  /// Yıllığın 12×aylığa göre yüzde tasarrufu. İki fiyat da bilinmiyorsa,
  /// para birimleri farklıysa ya da sonuç mantıklı aralıkta değilse `null` —
  /// rozet çizilmez, tahmin yazılmaz.
  int? _yearlySavingsPercent(
      SubscriptionProduct? monthly, SubscriptionProduct? yearly) {
    if (monthly == null || yearly == null) return null;
    if (monthly.currencyCode != yearly.currencyCode) return null;
    if (monthly.rawPrice <= 0 || yearly.rawPrice <= 0) return null;
    final percent =
        (100 - (yearly.rawPrice / (monthly.rawPrice * 12) * 100)).round();
    if (percent < 1 || percent > 99) return null;
    return percent;
  }

  void _retryProducts() {
    setState(() => _errorMessage = null);
    ref.invalidate(subscriptionProductsProvider);
  }

  Future<void> _onContinue() async {
    setState(() => _errorMessage = null);

    final productsAsync = ref.read(subscriptionProductsProvider);
    final products = productsAsync.value ?? const [];
    // `_content` ile AYNI etkin-periyot kuralı: seçili tier'da yıllık ürün
    // yoksa aylık alınır — ekranda gösterilenle satın alınan hep aynı ürün.
    final yearly = _selectedTier == SubscriptionTier.pro
        ? _find(products, SubscriptionTier.pro, SubscriptionPeriod.yearly)
        : null;
    final period =
        yearly == null ? SubscriptionPeriod.monthly : _selectedPeriod;
    final product = _find(products, _selectedTier, period);

    if (product == null) {
      setState(() {
        _errorMessage =
            AppLocalizations.of(context)!.miscPaywallProductUnavailable;
      });
      return;
    }

    setState(() => _isPurchasing = true);
    try {
      final result =
          await ref.read(subscriptionServiceProvider).purchase(product);
      if (!mounted) return;

      final l10n = AppLocalizations.of(context)!;
      switch (result) {
        case PurchaseSuccess():
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text(l10n.subscriptionActivated)),
          );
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
    } catch (e) {
      // purchase() içindeki beklenmedik istisnalar butonu sonsuz spinner'da
      // BIRAKMAMALI — kullanıcıya mesaj göster.
      if (!mounted) return;
      setState(() {
        _errorMessage =
            AppLocalizations.of(context)!.miscPaywallPurchaseFailed(e);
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(l10n.restoreCompleted)),
      );
    } catch (e) {
      if (!mounted) return;
      final l10n = AppLocalizations.of(context)!;
      setState(() => _errorMessage = l10n.miscPaywallRestoreFailed(e));
    } finally {
      if (mounted) setState(() => _isPurchasing = false);
    }
  }
}

// ─────────────────────────────────────────────────────────────────────
// Komponentler (Brief C envanteri)
// ─────────────────────────────────────────────────────────────────────

/// 3 kolonlu dürüst karşılaştırma — satırlar GERÇEK entitlement'lar.
/// ✓ sage · – ink-tertiary (gri, kırmızı değil) · "5" limiti amber.
class _ComparisonTable extends StatelessWidget {
  const _ComparisonTable({
    required this.l10n,
    required this.plusPrice,
    required this.proPrice,
    required this.selected,
    required this.onSelect,
  });

  final AppLocalizations l10n;
  final String? plusPrice;
  final String? proPrice;
  final SubscriptionTier selected;
  final ValueChanged<SubscriptionTier> onSelect;

  static const _check = '✓';
  static const _dash = '–';

  @override
  Widget build(BuildContext context) {
    // (etiket, free, plus, pro)
    final rows = <(String, String, String, String)>[
      (l10n.pw2RowDomains, _check, _check, _check),
      (l10n.pw2RowQuickAdd, _check, _check, _check),
      (l10n.pw2RowWeekly, _check, _check, _check),
      (l10n.pw2RowTrackers, '5', '∞', '∞'),
      (l10n.pw2RowAiJournal, _dash, _check, _check),
      (l10n.pw2RowCross, _dash, _check, _check),
      (l10n.pw2RowHealth, _check, _check, _check),
      (l10n.pw2RowMonthly, _dash, _check, _check),
      (l10n.pw2RowVoiceZ, _dash, _dash, _check),
      (l10n.pw2RowAnalytics, _dash, _dash, _check),
      (l10n.pw2RowSync, _dash, _dash, _check),
      (l10n.pw2RowExport, _dash, _dash, _check),
    ];

    return Container(
      decoration: BoxDecoration(
        border: Border.all(color: LifeTokens.line),
        borderRadius: BorderRadius.circular(12),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          // Başlık satırı — Plus/Pro dokunarak seçilir.
          Container(
            color: LifeTokens.bgElevated,
            child: Row(
              children: [
                const Expanded(flex: 5, child: SizedBox()),
                _planHeader(
                  context,
                  'Free',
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
                _planHeader(context, 'Plus', plusPrice ?? '—',
                    selectable: true,
                    highlighted: selected == SubscriptionTier.plus,
                    onTap: () => onSelect(SubscriptionTier.plus)),
                _planHeader(context, 'Pro', proPrice ?? '—',
                    selectable: true,
                    highlighted: selected == SubscriptionTier.pro,
                    onTap: () => onSelect(SubscriptionTier.pro)),
              ],
            ),
          ),
          for (var i = 0; i < rows.length; i++)
            Container(
              decoration: BoxDecoration(
                border: Border(
                  top: BorderSide(
                      color: LifeTokens.line.withValues(alpha: 0.6),
                      width: 0.5),
                ),
              ),
              padding:
                  const EdgeInsets.symmetric(horizontal: 12, vertical: 9),
              child: Row(
                children: [
                  Expanded(
                    flex: 5,
                    child: Text(
                      rows[i].$1,
                      style: LifeType.body(context).copyWith(
                          fontSize: 12.5, color: LifeTokens.inkSecondary),
                    ),
                  ),
                  _cell(context, rows[i].$2),
                  _cell(context, rows[i].$3),
                  _cell(context, rows[i].$4,
                      emphasized: selected == SubscriptionTier.pro),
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
                color: highlighted ? LifeTokens.accent : Colors.transparent,
                width: 2,
              ),
            ),
          ),
          child: Column(
            children: [
              Text(name,
                  style: LifeType.body(context).copyWith(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: highlighted
                        ? LifeTokens.accent
                        : LifeTokens.inkPrimary,
                  )),
              const SizedBox(height: 2),
              Text(price,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: LifeType.caption(context).copyWith(fontSize: 10)),
            ],
          ),
        ),
      ),
    );
  }

  Widget _cell(BuildContext context, String v, {bool emphasized = false}) {
    final color = switch (v) {
      _check => LifeTokens.success,
      _dash => LifeTokens.inkTertiary,
      _ => LifeTokens.warning, // sayısal limit (ör. "5") amber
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

/// 3-node tarihli deneme çizelgesi (Finch pattern) — yalnız mağazada
/// trial tanımlıyken görünür (kTrialDays > 0).
class _TrialTimeline extends StatelessWidget {
  const _TrialTimeline({required this.l10n, required this.days});

  final AppLocalizations l10n;
  final int days;

  String _fmt(DateTime d) => '${d.day}.${d.month.toString().padLeft(2, '0')}';

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final reminder = now.add(Duration(days: days - 2));
    final billing = now.add(Duration(days: days));
    final nodes = <(String, String)>[
      (l10n.pw2TrialN1T, l10n.pw2TrialN1D(_fmt(now))),
      (l10n.pw2TrialN2T, l10n.pw2TrialN2D(_fmt(reminder))),
      (l10n.pw2TrialN3T, l10n.pw2TrialN3D(_fmt(billing))),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(l10n.pw2TrialTitle, style: LifeType.sectionLabel(context)),
        const SizedBox(height: 4),
        Text(l10n.pw2TrialNoSurprise,
            style: LifeType.caption(context)
                .copyWith(color: LifeTokens.inkTertiary)),
        const SizedBox(height: 12),
        for (var i = 0; i < nodes.length; i++)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Column(
                  children: [
                    Container(
                      width: 10,
                      height: 10,
                      margin: const EdgeInsets.only(top: 3),
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: i == 0
                            ? LifeTokens.accent
                            : LifeTokens.bgPrimary,
                        border: Border.all(color: LifeTokens.accent),
                      ),
                    ),
                    if (i < nodes.length - 1)
                      Expanded(
                        child: Container(
                            width: 1.5, color: LifeTokens.accentSoft),
                      ),
                  ],
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(nodes[i].$1,
                            style: LifeType.body(context).copyWith(
                                fontSize: 13.5,
                                fontWeight: FontWeight.w600)),
                        Text(nodes[i].$2,
                            style: LifeType.caption(context)
                                .copyWith(fontSize: 12)),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
      ],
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
      return Expanded(
        child: GestureDetector(
          onTap: () => onSelect(period),
          behavior: HitTestBehavior.opaque,
          child: Container(
            padding: const EdgeInsets.symmetric(vertical: 10),
            decoration: BoxDecoration(
              color: active ? LifeTokens.bgElevated : Colors.transparent,
              borderRadius: BorderRadius.circular(9),
              border: Border.all(
                color: active ? LifeTokens.accent : Colors.transparent,
              ),
            ),
            child: Column(
              children: [
                Text(
                  label,
                  style: LifeType.body(context).copyWith(
                    fontSize: 13.5,
                    fontWeight: active ? FontWeight.w600 : FontWeight.w500,
                    color: active
                        ? LifeTokens.inkPrimary
                        : LifeTokens.inkSecondary,
                  ),
                ),
                if (badge != null) ...[
                  const SizedBox(height: 2),
                  Text(
                    badge,
                    style: LifeType.caption(context).copyWith(
                      fontSize: 10.5,
                      color: LifeTokens.success,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        border: Border.all(color: LifeTokens.line),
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
        color: LifeTokens.bgInset,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        children: [
          Text('—',
              style: LifeType.numLarge(context)
                  .copyWith(fontSize: 30, color: LifeTokens.inkTertiary)),
          const SizedBox(height: 6),
          Text(
            l10n.pw2StoreFailMsg,
            textAlign: TextAlign.center,
            style: LifeType.caption(context)
                .copyWith(fontSize: 12, height: 1.5),
          ),
          const SizedBox(height: 10),
          TextButton.icon(
            onPressed: onRetry,
            icon: const Icon(Icons.refresh, size: 16),
            style: TextButton.styleFrom(foregroundColor: LifeTokens.accent),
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
      decoration: const BoxDecoration(
        border: Border(
          left: BorderSide(color: LifeTokens.danger, width: 2),
        ),
      ),
      child: Text(
        message,
        style: LifeType.aiVoice(context).copyWith(
          fontSize: 13.5,
          color: LifeTokens.inkSecondary,
        ),
      ),
    );
  }
}
