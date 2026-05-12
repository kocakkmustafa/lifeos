import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/core/services/subscription_service.dart';
import 'package:lifeos/l10n/app_localizations.dart';

/// Full-screen paywall presenting the three subscription tiers (Free, Plus,
/// Pro) and handling the StoreKit / Play Billing purchase flow.
///
/// Routing:
///   - From feature gates: pushed as a modal full-screen route via
///     `Navigator.of(context, rootNavigator: true).push(...)`
///   - From settings: same, with [highlightTier] preselected
///
/// Restoration: the "Restore Purchases" link calls
/// `SubscriptionService.restorePurchases()` which is required by App Store
/// Review Guideline 3.1.1.
class PaywallScreen extends ConsumerStatefulWidget {
  const PaywallScreen({
    super.key,
    this.highlightTier = SubscriptionTier.pro,
    this.contextLabel,
  });

  /// Which tier to highlight by default (Pro = recommended).
  final SubscriptionTier highlightTier;

  /// Optional context label shown above the title — e.g. "AI Companion için"
  /// when the paywall was triggered by a Pro-only feature.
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
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    final productsAsync = ref.watch(subscriptionProductsProvider);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.of(context).maybePop(),
          tooltip: l10n.close,
        ),
        actions: [
          TextButton(
            onPressed: _restorePurchases,
            child: Text(l10n.restorePurchases),
          ),
        ],
        backgroundColor: Colors.transparent,
        elevation: 0,
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (widget.contextLabel != null) ...[
                Text(
                  widget.contextLabel!.toUpperCase(),
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    letterSpacing: 1.4,
                  ),
                ),
                const SizedBox(height: 8),
              ],
              Text(
                'LifeOS Premium',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                l10n.premiumTagline,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 24),
              _PeriodToggle(
                selected: _selectedPeriod,
                onChanged: (p) => setState(() => _selectedPeriod = p),
              ),
              const SizedBox(height: 20),
              productsAsync.when(
                loading: () => const Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: CircularProgressIndicator(),
                  ),
                ),
                error: (e, _) => _ErrorBanner(
                  message: '${l10n.productsLoadError} $e',
                ),
                data: (products) => _buildTierCards(theme, products),
              ),
              const SizedBox(height: 16),
              if (_errorMessage != null)
                _ErrorBanner(message: _errorMessage!),
              const SizedBox(height: 8),
              SizedBox(
                width: double.infinity,
                height: 56,
                child: FilledButton(
                  onPressed: _isPurchasing ? null : _onContinue,
                  child: _isPurchasing
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : Text(_selectedTier == SubscriptionTier.free
                          ? l10n.continueFree
                          : l10n.startSubscription),
                ),
              ),
              const SizedBox(height: 12),
              const _FinePrint(),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTierCards(
    ThemeData theme,
    List<SubscriptionProduct> products,
  ) {
    final plusProduct = _findProduct(products, SubscriptionTier.plus);
    final proProduct = _findProduct(products, SubscriptionTier.pro);

    return Column(
      children: [
        _TierCard(
          tier: SubscriptionTier.free,
          title: 'Free',
          subtitle: 'Temel takip ve günlük rutinler.',
          price: 'Ücretsiz',
          features: const [
            'Sağlık, finans, eğitim, yaşam ve araç modülleri',
            '5 aktif rutine kadar takip',
            'Haftalık özet (manuel)',
            'Tek alan içgörüleri',
          ],
          isSelected: _selectedTier == SubscriptionTier.free,
          isHighlighted: false,
          onTap: () => setState(() => _selectedTier = SubscriptionTier.free),
        ),
        const SizedBox(height: 12),
        _TierCard(
          tier: SubscriptionTier.plus,
          title: 'Plus',
          subtitle: 'Çapraz alan içgörüleri ve AI günlük analizi.',
          price: plusProduct?.price ?? _fallbackPrice(SubscriptionTier.plus),
          period: _selectedPeriod,
          features: const [
            'Free özelliklerinin tamamı',
            'AI günlük (Z-Raporu) analizi',
            'Çapraz alan korelasyon içgörüleri',
            'HealthKit / Health Connect senkronizasyonu',
            'Sınırsız tracker',
            'Aylık derinlemesine rapor',
            'Özel temalar',
          ],
          isSelected: _selectedTier == SubscriptionTier.plus,
          isHighlighted: false,
          onTap: () => setState(() => _selectedTier = SubscriptionTier.plus),
        ),
        const SizedBox(height: 12),
        _TierCard(
          tier: SubscriptionTier.pro,
          title: 'Pro',
          subtitle: 'AI Mentor: koç, diyetisyen, psikolog ve finans danışmanı.',
          price: proProduct?.price ?? _fallbackPrice(SubscriptionTier.pro),
          period: _selectedPeriod,
          features: const [
            'Plus özelliklerinin tamamı',
            'AI Companion (sesli Z-Raporu)',
            'Çoklu-ajan koçluk (Coach, Diyetisyen, Psikolog, Finans)',
            'Proaktif uyarılar (HRV düşüşü, bütçe aşımı, ruh hali)',
            'Gelişmiş analitik & nedensel zincir analizi',
            'PDF/CSV dışa aktarım',
            'Bulut senkronizasyonu (çoklu cihaz)',
            'Öncelikli destek',
          ],
          isSelected: _selectedTier == SubscriptionTier.pro,
          isHighlighted: true,
          onTap: () => setState(() => _selectedTier = SubscriptionTier.pro),
        ),
      ],
    );
  }

  SubscriptionProduct? _findProduct(
    List<SubscriptionProduct> products,
    SubscriptionTier tier,
  ) {
    return products.cast<SubscriptionProduct?>().firstWhere(
          (p) => p?.tier == tier && p?.period == _selectedPeriod,
          orElse: () => null,
        );
  }

  /// Display-only fallback when the store hasn't returned product metadata
  /// yet (e.g. during the first cold start or in offline mode).
  String _fallbackPrice(SubscriptionTier tier) {
    if (tier == SubscriptionTier.pro) {
      return switch (_selectedPeriod) {
        SubscriptionPeriod.lifetime => '₺1499',
        SubscriptionPeriod.yearly => '₺899/yıl',
        SubscriptionPeriod.monthly => '₺99/ay',
      };
    }
    return switch (_selectedPeriod) {
      SubscriptionPeriod.lifetime => '₺799',
      SubscriptionPeriod.yearly => '₺499/yıl',
      SubscriptionPeriod.monthly => '₺49/ay',
    };
  }

  Future<void> _onContinue() async {
    setState(() {
      _errorMessage = null;
    });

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
    final result = await ref
        .read(subscriptionServiceProvider)
        .purchase(product);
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
        // User cancelled — no-op (do not surface an error).
        break;
      case PurchasePending():
        setState(() {
          _errorMessage = 'Satın alma onay bekliyor. Onaylandığında bilgilendirileceksin.';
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

class _PeriodToggle extends StatelessWidget {
  const _PeriodToggle({required this.selected, required this.onChanged});

  final SubscriptionPeriod selected;
  final ValueChanged<SubscriptionPeriod> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final l10n = AppLocalizations.of(context)!;
    return Container(
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      padding: const EdgeInsets.all(4),
      child: Row(
        children: [
          Expanded(
            child: _PeriodOption(
              label: 'Aylık',
              isSelected: selected == SubscriptionPeriod.monthly,
              onTap: () => onChanged(SubscriptionPeriod.monthly),
            ),
          ),
          Expanded(
            child: _PeriodOption(
              label: 'Yıllık',
              badge: '%25',
              isSelected: selected == SubscriptionPeriod.yearly,
              onTap: () => onChanged(SubscriptionPeriod.yearly),
            ),
          ),
          Expanded(
            child: _PeriodOption(
              label: l10n.lifetimeAccess,
              badge: l10n.oneTimePayment,
              isSelected: selected == SubscriptionPeriod.lifetime,
              onTap: () => onChanged(SubscriptionPeriod.lifetime),
            ),
          ),
        ],
      ),
    );
  }
}

class _PeriodOption extends StatelessWidget {
  const _PeriodOption({
    required this.label,
    required this.isSelected,
    required this.onTap,
    this.badge,
  });

  final String label;
  final bool isSelected;
  final VoidCallback onTap;
  final String? badge;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? theme.colorScheme.primary : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              label,
              style: theme.textTheme.labelLarge?.copyWith(
                fontWeight: FontWeight.w700,
                color: isSelected
                    ? theme.colorScheme.onPrimary
                    : theme.colorScheme.onSurface,
              ),
            ),
            if (badge != null) ...[
              const SizedBox(height: 2),
              Text(
                badge!,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: isSelected
                      ? theme.colorScheme.onPrimary.withValues(alpha: 0.85)
                      : theme.colorScheme.primary,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _TierCard extends StatelessWidget {
  const _TierCard({
    required this.tier,
    required this.title,
    required this.subtitle,
    required this.price,
    required this.features,
    required this.isSelected,
    required this.isHighlighted,
    required this.onTap,
    this.period,
  });

  final SubscriptionTier tier;
  final String title;
  final String subtitle;
  final String price;
  final SubscriptionPeriod? period;
  final List<String> features;
  final bool isSelected;
  final bool isHighlighted;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final borderColor = isSelected
        ? theme.colorScheme.primary
        : theme.colorScheme.outlineVariant;
    final periodSuffix = period == SubscriptionPeriod.yearly
        ? '/yıl'
        : period == SubscriptionPeriod.monthly
            ? '/ay'
            : '';

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          decoration: BoxDecoration(
            color: theme.colorScheme.surface,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor, width: isSelected ? 2 : 1),
          ),
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(
                              title,
                              style: theme.textTheme.titleLarge?.copyWith(
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                            if (isHighlighted) ...[
                              const SizedBox(width: 8),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 8,
                                  vertical: 3,
                                ),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.primary,
                                  borderRadius: BorderRadius.circular(20),
                                ),
                                child: Text(
                                  'En Popüler',
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: theme.colorScheme.onPrimary,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          subtitle,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.end,
                    children: [
                      Text(
                        price,
                        style: theme.textTheme.titleMedium?.copyWith(
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                      if (periodSuffix.isNotEmpty)
                        Text(
                          periodSuffix.replaceAll('/', ''),
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurfaceVariant,
                          ),
                        ),
                    ],
                  ),
                ],
              ),
              const SizedBox(height: 14),
              ...features.map((f) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.check_circle,
                          size: 18,
                          color: theme.colorScheme.primary,
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            f,
                            style: theme.textTheme.bodyMedium,
                          ),
                        ),
                      ],
                    ),
                  )),
            ],
          ),
        ),
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      margin: const EdgeInsets.only(top: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: theme.colorScheme.errorContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline, color: theme.colorScheme.error, size: 20),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              message,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onErrorContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FinePrint extends StatelessWidget {
  const _FinePrint();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Text(
      'Abonelikler otomatik yenilenir. Yenileme döneminden 24 saat öncesine '
      'kadar Apple/Google hesabından iptal edebilirsin. Apple ID veya Google '
      'hesabından ücretlendirme onaylanır. Detaylar için Gizlilik Politikası '
      've Kullanım Koşulları sayfalarına göz at.',
      style: theme.textTheme.bodySmall?.copyWith(
        color: theme.colorScheme.onSurfaceVariant,
      ),
      textAlign: TextAlign.center,
    );
  }
}

/// Convenience helper to launch the paywall as a modal full-screen route.
/// Returns true when the user successfully purchased a tier.
Future<bool> showPaywall(
  BuildContext context, {
  SubscriptionTier highlight = SubscriptionTier.pro,
  String? contextLabel,
}) async {
  final result = await Navigator.of(context, rootNavigator: true).push<bool>(
    MaterialPageRoute(
      fullscreenDialog: true,
      builder: (_) => PaywallScreen(
        highlightTier: highlight,
        contextLabel: contextLabel,
      ),
    ),
  );
  return result ?? false;
}
