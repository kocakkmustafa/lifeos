import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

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

/// `/paywall` — Claude Design V2.
///
/// 3-tier aylık abonelik: Free / Plus / Pro (ÖNERİLEN).
///
/// Fiyatlar HER ZAMAN mağaza ürün metadatasından gelir (Apple 3.1.2) —
/// ürün yüklenemeyen katmanda fiyat "—" + Retry CTA çizilir; sabit
/// fallback fiyat YOK (gerçek mağaza fiyatından sapan fiyat = red riski).
///
/// Period toggle (Monthly/Yearly/Lifetime) v1.5.0 ile kaldırıldı; sabit
/// aylık fiyatla net konumlandırma sağlanıyor.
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
  late SubscriptionTier _selectedTier;
  bool _isPurchasing = false;
  String? _errorMessage;

  // Apple 3.1.2: the paywall must carry FUNCTIONAL Terms of Use (EULA)
  // and Privacy Policy links — underlined-but-dead text gets rejected.
  late final TapGestureRecognizer _termsTap = TapGestureRecognizer()
    ..onTap = () => _openLegal('https://lifeos-legal.vercel.app/terms');
  late final TapGestureRecognizer _privacyTap = TapGestureRecognizer()
    ..onTap = () => _openLegal('https://lifeos-legal.vercel.app/privacy');

  Future<void> _openLegal(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.inAppBrowserView);
    }
  }

  @override
  void dispose() {
    _termsTap.dispose();
    _privacyTap.dispose();
    super.dispose();
  }

  @override
  void initState() {
    super.initState();
    _selectedTier = widget.highlightTier == SubscriptionTier.free
        ? SubscriptionTier.pro
        : widget.highlightTier;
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
                  // Hero
                  Text(
                    l10n.miscPaywallHero,
                    style: LifeType.h1(context).copyWith(
                      fontSize: 28,
                      height: 1.1,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.only(left: 12),
                    decoration: const BoxDecoration(
                      border: Border(
                        left: BorderSide(
                            color: LifeTokens.accent, width: 2),
                      ),
                    ),
                    child: Text(
                      l10n.miscPaywallTagline,
                      style: LifeType.aiVoice(context),
                    ),
                  ),
                  const SizedBox(height: 26),

                  productsAsync.when(
                    loading: () => const Padding(
                      padding: EdgeInsets.symmetric(vertical: 48),
                      child: Center(
                        child: CircularProgressIndicator(
                          color: LifeTokens.accent,
                        ),
                      ),
                    ),
                    error: (e, _) => _ErrorBanner(
                        message:
                            '${l10n.productsLoadError} ${l10n.miscPaywallProductsLoadError(e)}'),
                    data: (products) => _buildTiers(products),
                  ),
                  const SizedBox(height: 16),
                  if (_errorMessage != null)
                    _ErrorBanner(message: _errorMessage!),
                  const SizedBox(height: 24),

                  // Disclaimer
                  Container(
                    padding: const EdgeInsets.only(top: 18),
                    decoration: const BoxDecoration(
                      border: Border(
                          top: BorderSide(color: LifeTokens.line)),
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
                              TextSpan(
                                text: l10n.miscPaywallDisclaimerBody,
                              ),
                              TextSpan(
                                text: l10n.miscPaywallRightOfWithdrawal,
                                style: const TextStyle(
                                  color: LifeTokens.inkSecondary,
                                  decoration: TextDecoration.underline,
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

  Widget _buildTiers(List<SubscriptionProduct> products) {
    final l10n = AppLocalizations.of(context)!;
    final plus = _findProduct(products, SubscriptionTier.plus);
    final pro = _findProduct(products, SubscriptionTier.pro);
    return Column(
      children: [
        _TierCard(
          title: 'Free',
          tagline: l10n.miscPaywallTierFreeTagline,
          priceParts: const _PriceParts(free: true),
          features: [
            (l10n.miscPaywallFreeFeature1, false, false),
            (l10n.miscPaywallFreeFeature2, false, false),
            (l10n.miscPaywallFreeFeature3, false, false),
            (l10n.miscPaywallFreeFeature4, true, false),
          ],
          ctaLabel: l10n.miscPaywallFreeCta,
          ctaMuted: true,
          recommended: false,
          onTap: () =>
              setState(() => _selectedTier = SubscriptionTier.free),
          onCta: () => Navigator.of(context).maybePop(),
        ),
        const SizedBox(height: 14),
        _TierCard(
          title: 'Plus',
          tagline: l10n.miscPaywallTierPlusTagline,
          priceParts: _priceParts(plus?.price),
          features: [
            (l10n.miscPaywallPlusFeature1, false, false),
            (l10n.miscPaywallPlusFeature2, false, false),
            (l10n.miscPaywallPlusFeature3, false, false),
            (l10n.miscPaywallPlusFeature4, false, false),
            (l10n.miscPaywallPlusFeature5, false, false),
          ],
          ctaLabel: plus == null ? l10n.retry : l10n.miscPaywallPlusCta,
          ctaMuted: false,
          recommended: false,
          onTap: () =>
              setState(() => _selectedTier = SubscriptionTier.plus),
          onCta: _isPurchasing
              ? null
              : (plus == null ? _retryProducts : _onContinuePlus),
        ),
        const SizedBox(height: 14),
        _TierCard(
          title: 'Pro',
          tagline: l10n.miscPaywallTierProTagline,
          priceParts: _priceParts(pro?.price),
          features: [
            (l10n.miscPaywallProFeature1, false, true),
            (l10n.miscPaywallProFeature2, false, false),
            (l10n.miscPaywallProFeature3, false, false),
            (l10n.miscPaywallProFeature4, false, false),
            (l10n.miscPaywallProFeature5, false, false),
          ],
          ctaLabel:
              pro == null ? l10n.retry : l10n.miscPaywallProCta(pro.price),
          ctaMuted: false,
          recommended: true,
          onTap: () =>
              setState(() => _selectedTier = SubscriptionTier.pro),
          onCta: _isPurchasing
              ? null
              : (pro == null ? _retryProducts : _onContinuePro),
        ),
      ],
    );
  }

  // Apple 3.1.2: fiyat YALNIZCA mağaza ürününden gösterilir. Metadata yoksa
  // (sandbox gecikmesi, Billing kapalı, IAP henüz onaysız) fiyat alanı "—"
  // kalır ve CTA, ürün listesini yenileyen Retry'a döner.
  _PriceParts _priceParts(String? raw) {
    if (raw == null) return const _PriceParts();
    return _PriceParts(
        amount: raw,
        periodLabel: AppLocalizations.of(context)!.miscPaywallPeriodMonthly);
  }

  void _retryProducts() {
    setState(() => _errorMessage = null);
    ref.invalidate(subscriptionProductsProvider);
  }

  SubscriptionProduct? _findProduct(
      List<SubscriptionProduct> products, SubscriptionTier tier) {
    return products.cast<SubscriptionProduct?>().firstWhere(
          (p) => p?.tier == tier,
          orElse: () => null,
        );
  }

  Future<void> _onContinuePlus() async {
    setState(() => _selectedTier = SubscriptionTier.plus);
    await _onContinue();
  }

  Future<void> _onContinuePro() async {
    setState(() => _selectedTier = SubscriptionTier.pro);
    await _onContinue();
  }

  Future<void> _onContinue() async {
    setState(() => _errorMessage = null);

    if (_selectedTier == SubscriptionTier.free) {
      if (mounted) Navigator.of(context).maybePop();
      return;
    }

    final productsAsync = ref.read(subscriptionProductsProvider);
    final products = productsAsync.valueOrNull ?? const [];
    final product = _findProduct(products, _selectedTier);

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
      // purchase() içindeki beklenmedik istisnalar (ürün sorgusu boş dönerse
      // StateError, StoreKit/Billing platform hatası) butonu sonsuz
      // spinner'da BIRAKMAMALI — kullanıcıya mesaj göster.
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

class _PriceParts {
  final String? amount;
  final String? periodLabel;
  final bool free;
  const _PriceParts({
    this.amount,
    this.periodLabel,
    this.free = false,
  });
}

class _TierCard extends StatelessWidget {
  final String title;
  final String tagline;
  final _PriceParts priceParts;
  final List<(String, bool muted, bool bold)> features;
  final String ctaLabel;
  final bool ctaMuted;
  final bool recommended;
  final VoidCallback onTap;
  final VoidCallback? onCta;

  const _TierCard({
    required this.title,
    required this.tagline,
    required this.priceParts,
    required this.features,
    required this.ctaLabel,
    required this.ctaMuted,
    required this.recommended,
    required this.onTap,
    required this.onCta,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Container(
            padding: EdgeInsets.symmetric(
                horizontal: recommended ? 19.5 : 20,
                vertical: recommended ? 21.5 : 22),
            decoration: BoxDecoration(
              color: LifeTokens.bgPrimary,
              border: Border.all(
                color: recommended ? LifeTokens.accent : LifeTokens.line,
                width: recommended ? 1.5 : 1,
              ),
              borderRadius: BorderRadius.circular(14),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title,
                    style: LifeType.h2(context).copyWith(fontSize: 18)),
                const SizedBox(height: 4),
                Text(tagline,
                    style: LifeType.aiVoice(context).copyWith(
                      fontSize: 13,
                      color: LifeTokens.inkTertiary,
                    )),
                const SizedBox(height: 16),
                if (priceParts.free)
                  Text(AppLocalizations.of(context)!.miscPaywallFree,
                      style: LifeType.h1(context).copyWith(
                        fontSize: 22,
                        color: LifeTokens.inkSecondary,
                      ))
                else
                  _PriceRow(parts: priceParts),
                const SizedBox(height: 16),
                for (final f in features) _featureRow(context, f),
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  height: 44,
                  child: ctaMuted
                      ? Container(
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            border: Border.all(color: LifeTokens.line),
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: Text(
                            ctaLabel,
                            style: LifeType.body(context).copyWith(
                              fontSize: 14,
                              color: LifeTokens.inkTertiary,
                            ),
                          ),
                        )
                      : FilledButton(
                          onPressed: onCta,
                          style: FilledButton.styleFrom(
                            backgroundColor: recommended
                                ? LifeTokens.accent
                                : Colors.transparent,
                            foregroundColor: recommended
                                ? LifeTokens.bgPrimary
                                : LifeTokens.inkPrimary,
                            side: recommended
                                ? null
                                : const BorderSide(color: LifeTokens.line),
                            shape: const StadiumBorder(),
                            textStyle: LifeType.body(context).copyWith(
                              fontSize: 14,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          child: Text(ctaLabel),
                        ),
                ),
              ],
            ),
          ),
          if (recommended)
            Positioned(
              top: -8,
              left: 20,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 3),
                decoration: BoxDecoration(
                  color: LifeTokens.accent,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  AppLocalizations.of(context)!.miscPaywallRecommended,
                  style: LifeType.sectionLabel(context).copyWith(
                    fontSize: 9.5,
                    color: LifeTokens.bgPrimary,
                    letterSpacing: 0.1 * 9.5,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }

  Widget _featureRow(BuildContext c, (String, bool, bool) f) {
    final (text, muted, bold) = f;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            margin: const EdgeInsets.only(top: 12),
            width: 8,
            height: 1,
            color: muted ? LifeTokens.line : LifeTokens.inkTertiary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              text,
              style: LifeType.body(c).copyWith(
                fontSize: 14,
                color: muted
                    ? LifeTokens.inkTertiary
                    : (bold ? LifeTokens.inkPrimary : LifeTokens.inkSecondary),
                fontWeight: bold ? FontWeight.w500 : FontWeight.w400,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Renders the price row: leading currency glyph, big number, period suffix.
///
/// Mağazadan dönen fiyat ya `$8.90` ya da `₺99,99` formatında gelir; bu widget
/// her iki formatı da düzgün gösterir.
class _PriceRow extends StatelessWidget {
  final _PriceParts parts;
  const _PriceRow({required this.parts});

  @override
  Widget build(BuildContext context) {
    final amount = parts.amount ?? '';
    if (amount.isEmpty) {
      // Mağaza fiyatı henüz yok — uydurma fiyat yerine placeholder
      // (CTA bu durumda Retry gösterir).
      return Text('—',
          style: LifeType.numLarge(context)
              .copyWith(fontSize: 32, color: LifeTokens.inkTertiary));
    }
    // Para birimi sembolünü öndeki ilk non-digit char olarak yakala
    // (ör. "$8.90" → "$" + "8.90"; "₺99,99" → "₺" + "99,99").
    String currency = '';
    String number = amount;
    if (amount.isNotEmpty &&
        RegExp(r'^[^\d]').hasMatch(amount)) {
      currency = amount.substring(0, 1);
      number = amount.substring(1).trimLeft();
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.baseline,
      textBaseline: TextBaseline.alphabetic,
      children: [
        if (currency.isNotEmpty) ...[
          Text(currency,
              style: LifeType.numCaption(context).copyWith(
                fontSize: 14,
                color: LifeTokens.inkTertiary,
              )),
          const SizedBox(width: 2),
        ],
        Text(
          number,
          style: LifeType.numLarge(context).copyWith(fontSize: 32),
        ),
        const SizedBox(width: 4),
        Text(
          parts.periodLabel ?? '',
          style: LifeType.numCaption(context).copyWith(
            fontSize: 13,
            color: LifeTokens.inkTertiary,
          ),
        ),
      ],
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
