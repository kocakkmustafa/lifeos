import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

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
/// 1:1 port of `Paywall.html`: serif hero "Premium ile derinleş." + italic
/// AI lede, 3-segment period toggle pill, 3 tier cards (Free/Plus/Pro)
/// with Pro accent border + "ÖNERİLEN" badge, mono prices, restore
/// top-right ghost, hairline KVKK disclaimer.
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
  SubscriptionPeriod _selectedPeriod = SubscriptionPeriod.yearly;
  bool _isPurchasing = false;
  String? _errorMessage;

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
                    'Premium ile\nderinleş.',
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
                      '"Çoklu-ajan koçluk · proaktif uyarılar · sınırsız tracker."',
                      style: LifeType.aiVoice(context),
                    ),
                  ),
                  const SizedBox(height: 26),

                  // Period toggle
                  _PeriodToggle(
                    selected: _selectedPeriod,
                    onChanged: (p) => setState(() => _selectedPeriod = p),
                  ),
                  const SizedBox(height: 22),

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
                        message: '${l10n.productsLoadError} $e'),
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
                        Text('BİLGİLENDİRME',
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
                                text: _selectedPeriod ==
                                        SubscriptionPeriod.lifetime
                                    ? 'Ömür boyu lisans, tek seferlik ödemedir; otomatik yenilenmez. Hesap aktif olduğu sürece tüm gelecek güncellemeler dahildir. '
                                    : 'Abonelik, dönem sonunda otomatik yenilenir; istediğin an iptal edebilirsin. Ödeme App Store / Google Play üzerinden alınır. ',
                              ),
                              const TextSpan(
                                text: 'Cayma hakkı',
                                style: TextStyle(
                                  color: LifeTokens.inkSecondary,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                              const TextSpan(text: ' · '),
                              const TextSpan(
                                text: 'Kullanım koşulları',
                                style: TextStyle(
                                  color: LifeTokens.inkSecondary,
                                  decoration: TextDecoration.underline,
                                ),
                              ),
                              const TextSpan(text: ' · '),
                              const TextSpan(
                                text: 'KVKK aydınlatma',
                                style: TextStyle(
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
    final plus = _findProduct(products, SubscriptionTier.plus);
    final pro = _findProduct(products, SubscriptionTier.pro);
    return Column(
      children: [
        _TierCard(
          title: 'Free',
          tagline: '"Defteri tanı."',
          priceParts: const _PriceParts(free: true),
          features: const [
            ('5 alan, temel takip', false, false),
            ('3 tracker · günlük log', false, false),
            ('Haftalık tek AI cümle', false, false),
            ('7 günlük geçmiş', true, false),
          ],
          ctaLabel: 'Mevcut planın',
          ctaMuted: true,
          recommended: false,
          onTap: () =>
              setState(() => _selectedTier = SubscriptionTier.free),
          onCta: () => Navigator.of(context).maybePop(),
        ),
        const SizedBox(height: 14),
        _TierCard(
          title: 'Plus',
          tagline: '"Defteri besle."',
          priceParts:
              _priceParts(plus?.price, SubscriptionTier.plus),
          features: const [
            ('Sınırsız tracker · 5 alan', false, false),
            ('Günlük AI içgörü · 4 ajan', false, false),
            ('Sınırsız geçmiş + arama', false, false),
            ('iCloud / Drive yedek', false, false),
            ('Banka senkronizasyonu · 2 hesap', false, false),
          ],
          ctaLabel: _selectedPeriod == SubscriptionPeriod.lifetime
              ? 'Plus · ömür boyu'
              : 'Plus\'a geç',
          ctaMuted: false,
          recommended: false,
          onTap: () =>
              setState(() => _selectedTier = SubscriptionTier.plus),
          onCta: _isPurchasing ? null : _onContinuePlus,
        ),
        const SizedBox(height: 14),
        _TierCard(
          title: 'Pro',
          tagline: '"Defter konuşsun."',
          priceParts: _priceParts(pro?.price, SubscriptionTier.pro),
          features: const [
            ('Plus\'taki her şey', false, true),
            ('Çoklu-ajan koçluk · sınırsız sohbet', false, false),
            ('Proaktif uyarılar · korelasyon motoru', false, false),
            ('Sınırsız banka + OBD-II + wearable', false, false),
            ('Aile paylaşımı · 5 üyeye kadar', false, false),
          ],
          ctaLabel: _selectedPeriod == SubscriptionPeriod.lifetime
              ? 'Pro · ömür boyu · ${pro?.price ?? '₺2.999'}'
              : 'Pro\'ya geç · ${pro?.price ?? _fallbackPrice(SubscriptionTier.pro)}',
          ctaMuted: false,
          recommended: true,
          onTap: () =>
              setState(() => _selectedTier = SubscriptionTier.pro),
          onCta: _isPurchasing ? null : _onContinuePro,
        ),
      ],
    );
  }

  _PriceParts _priceParts(String? raw, SubscriptionTier tier) {
    final p = raw ?? _fallbackPrice(tier);
    final period = _selectedPeriod;
    final periodLabel = switch (period) {
      SubscriptionPeriod.lifetime => '· tek seferlik',
      SubscriptionPeriod.yearly => '/yıl',
      SubscriptionPeriod.monthly => '/ay',
    };
    final strike = period == SubscriptionPeriod.yearly
        ? (tier == SubscriptionTier.pro ? '₺1.199' : '₺599')
        : null;
    return _PriceParts(amount: p, periodLabel: periodLabel, strike: strike);
  }

  SubscriptionProduct? _findProduct(
      List<SubscriptionProduct> products, SubscriptionTier tier) {
    return products.cast<SubscriptionProduct?>().firstWhere(
          (p) => p?.tier == tier && p?.period == _selectedPeriod,
          orElse: () => null,
        );
  }

  String _fallbackPrice(SubscriptionTier tier) {
    if (tier == SubscriptionTier.pro) {
      return switch (_selectedPeriod) {
        SubscriptionPeriod.lifetime => '₺2.999',
        SubscriptionPeriod.yearly => '₺899',
        SubscriptionPeriod.monthly => '₺99',
      };
    }
    return switch (_selectedPeriod) {
      SubscriptionPeriod.lifetime => '₺1.499',
      SubscriptionPeriod.yearly => '₺449',
      SubscriptionPeriod.monthly => '₺49',
    };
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
            'Seçilen ürün şu anda mağazadan getirilemiyor. Birkaç saniye sonra tekrar deneyin.';
      });
      return;
    }

    setState(() => _isPurchasing = true);
    final result =
        await ref.read(subscriptionServiceProvider).purchase(product);
    if (!mounted) return;
    setState(() => _isPurchasing = false);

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
          _errorMessage =
              'Satın alma onay bekliyor. Onaylandığında bilgilendirileceksin.';
        });
      case PurchaseError():
        setState(() => _errorMessage = result.message);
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
      setState(() => _errorMessage = 'Geri yükleme başarısız: $e');
    } finally {
      if (mounted) setState(() => _isPurchasing = false);
    }
  }
}

class _PriceParts {
  final String? amount;
  final String? periodLabel;
  final String? strike;
  final bool free;
  const _PriceParts({
    this.amount,
    this.periodLabel,
    this.strike,
    this.free = false,
  });
}

class _PeriodToggle extends StatelessWidget {
  final SubscriptionPeriod selected;
  final ValueChanged<SubscriptionPeriod> onChanged;

  const _PeriodToggle({required this.selected, required this.onChanged});

  Widget _opt(BuildContext c, SubscriptionPeriod p, String label,
      {String? disc}) {
    final on = selected == p;
    return Expanded(
      child: GestureDetector(
        onTap: () => onChanged(p),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          padding: const EdgeInsets.symmetric(vertical: 9, horizontal: 8),
          decoration: BoxDecoration(
            color: on ? LifeTokens.inkPrimary : Colors.transparent,
            borderRadius: BorderRadius.circular(999),
          ),
          alignment: Alignment.center,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                label,
                style: LifeType.body(c).copyWith(
                  fontSize: 12.5,
                  color: on ? LifeTokens.bgPrimary : LifeTokens.inkSecondary,
                ),
              ),
              if (disc != null) ...[
                const SizedBox(width: 4),
                Text(
                  disc,
                  style: LifeType.numCaption(c).copyWith(
                    fontSize: 10.5,
                    color: on
                        ? LifeTokens.bgPrimary.withValues(alpha: 0.7)
                        : LifeTokens.inkTertiary,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: LifeTokens.bgElevated,
        border: Border.all(color: LifeTokens.line),
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        children: [
          _opt(context, SubscriptionPeriod.monthly, 'Aylık'),
          _opt(context, SubscriptionPeriod.yearly, 'Yıllık', disc: '%25'),
          _opt(context, SubscriptionPeriod.lifetime, 'Ömür Boyu'),
        ],
      ),
    );
  }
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
                  Text('Ücretsiz',
                      style: LifeType.h1(context).copyWith(
                        fontSize: 22,
                        color: LifeTokens.inkSecondary,
                      ))
                else
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: [
                      Text('₺',
                          style: LifeType.numCaption(context).copyWith(
                            fontSize: 14,
                            color: LifeTokens.inkTertiary,
                          )),
                      const SizedBox(width: 2),
                      Text(
                        (priceParts.amount ?? '').replaceAll('₺', ''),
                        style: LifeType.numLarge(context).copyWith(fontSize: 32),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        priceParts.periodLabel ?? '',
                        style: LifeType.numCaption(context).copyWith(
                          fontSize: 13,
                          color: LifeTokens.inkTertiary,
                        ),
                      ),
                      if (priceParts.strike != null) ...[
                        const SizedBox(width: 6),
                        Text(
                          priceParts.strike!,
                          style: LifeType.numCaption(context).copyWith(
                            fontSize: 12,
                            color: LifeTokens.inkTertiary,
                            decoration: TextDecoration.lineThrough,
                          ),
                        ),
                      ],
                    ],
                  ),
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
                  'ÖNERİLEN',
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
