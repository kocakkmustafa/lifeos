import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'package:lifeos/features/brain/domain/subscription_tier.dart';
import 'package:lifeos/shared/design/atoms.dart';
import 'package:lifeos/shared/design/tokens.dart';

/// `/paywall` — "Planlar / Yükselt" (LifeOS v2 abonelik vitrini).
///
/// SADECE UI SCAFFOLD + tier gösterimi. Gerçek satın-alma (in_app_purchase
/// plugin + store ürünleri) AYRI bir manuel adımdır; bu ekran hiçbir ödeme
/// akışı tetiklemez — "Seç" bilgilendirici bir snackbar gösterir.
///
/// Üç plan (Free / Orta / Tam) [SubscriptionTier]'a 1:1 eşlenir; her plan için
/// her [AppCapability] [TierPolicy.allows] ile ✓/✗ olarak çizilir. Böylece kapı
/// (gating) mantığı tek doğru kaynaktır — UI ondan türer, kopyalamaz.
///
/// [BrainSettingsScreen]/[ZReportScreen] ile aynı iskelet: [LifePageScaffold] +
/// [LifeTopBar]; renk/tipo yalnız tokens'tan. En çok önerilen plan ([Tam])
/// accent kenarlıkla görsel olarak öne çıkar.
class PaywallScreen extends ConsumerWidget {
  const PaywallScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LifePageScaffold(
      topBar: const LifeTopBar(leftLabel: 'Planlar'),
      child: ListView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 40),
        children: [
          Text('Planlar', style: LifeType.h1(context).copyWith(fontSize: 24)),
          const SizedBox(height: 6),
          Text(
            'Beynini ne kadar açacağını sen seç. Her zaman tek dokunuşla '
            'yükseltebilir ya da düşürebilirsin.',
            style: LifeType.caption(context),
          ),
          const SizedBox(height: LifeTokens.space5),

          // ── Üst vurgu: 1 ay ücretsiz deneme ────────────────────────
          const _TrialBanner(),

          const SizedBox(height: LifeTokens.space6),

          // ── 3 plan kartı ───────────────────────────────────────────
          for (final spec in _planSpecs) ...[
            _PlanCard(spec: spec),
            const SizedBox(height: LifeTokens.space4),
          ],

          // ── Dipnot: gizlilik / iade ────────────────────────────────
          const SizedBox(height: LifeTokens.space3),
          Container(
            padding: const EdgeInsets.only(top: 16),
            decoration: const BoxDecoration(
              border: Border(top: BorderSide(color: LifeTokens.line)),
            ),
            child: Text(
              'Abonelikler App Store / Google Play üzerinden yönetilir; '
              'dilediğin an iptal edebilirsin. Beynin her planda %100 '
              'cihazında ve şifreli kalır.',
              style: LifeType.caption(context).copyWith(fontSize: 11),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tek bir planın bildirimsel tarifi. Hangi [SubscriptionTier]'ı temsil ettiğini
/// taşır → özellik listesi [TierPolicy] ile bundan türetilir.
class _PlanSpec {
  const _PlanSpec({
    required this.tier,
    required this.name,
    required this.tagline,
    required this.ctaLabel,
    this.highlighted = false,
  });

  final SubscriptionTier tier;
  final String name;
  final String tagline;
  final String ctaLabel;

  /// En çok önerilen plan mı? (accent kenarlık + "Önerilen" rozeti).
  final bool highlighted;
}

/// Plan vitrini — Free / Orta / Tam. [Tam] vurgulu.
const List<_PlanSpec> _planSpecs = [
  _PlanSpec(
    tier: SubscriptionTier.free,
    name: 'Free',
    tagline: 'Tek alanda temel takip — ücretsiz başla.',
    ctaLabel: 'Ücretsiz devam et',
  ),
  _PlanSpec(
    tier: SubscriptionTier.mid,
    name: 'Orta',
    tagline: 'AI beyni + tüm alanlar + alanlar-arası içgörü.',
    ctaLabel: 'Orta\'ya geç',
  ),
  _PlanSpec(
    tier: SubscriptionTier.full,
    name: 'Tam',
    tagline: 'Her şey açık — canlı veri ve sınırsız geçmiş dahil.',
    ctaLabel: 'Tam\'a yükselt',
    highlighted: true,
  ),
];

/// İnsan-okur Türkçe etiketleri (görsel sırayla). Liste sabit → her plan kartı
/// aynı satırları gösterir, yalnız ✓/✗ değişir.
const List<({AppCapability cap, String label})> _capabilityRows = [
  (cap: AppCapability.multiDomain, label: 'Tüm yaşam alanları'),
  (cap: AppCapability.aiBrain, label: 'AI beyni (cihaz-içi Gemma)'),
  (cap: AppCapability.crossDomainInsight, label: 'Alanlar-arası içgörü'),
  (cap: AppCapability.voiceZReport, label: 'Sesli Z-rapor'),
  (cap: AppCapability.photoAnalysis, label: 'Yemek fotoğrafı analizi'),
  (cap: AppCapability.externalData, label: 'Canlı fiyat/haber/hava'),
  (cap: AppCapability.unlimitedHistory, label: 'Sınırsız geçmiş'),
];

/// "1 ay ücretsiz deneme — tüm alanlar açık." üst vurgusu (accentSoft zemin).
class _TrialBanner extends StatelessWidget {
  const _TrialBanner();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: LifeTokens.accentSoft,
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        border: Border.all(color: LifeTokens.accent),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.auto_awesome_outlined,
              size: 18, color: LifeTokens.accent),
          const SizedBox(width: 12),
          Expanded(
            child: RichText(
              text: TextSpan(
                style: LifeType.body(context).copyWith(
                  fontSize: 14,
                  color: LifeTokens.inkPrimary,
                ),
                children: const [
                  TextSpan(
                    text: '1 ay ücretsiz deneme',
                    style: TextStyle(fontWeight: FontWeight.w700),
                  ),
                  TextSpan(text: ' — tüm alanlar açık.'),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Tek plan kartı. [BrainSettingsScreen] kart diliyle uyumlu: bgInset zemin,
/// 12px köşe, hairline kenarlık. Vurgulu plan accent kenarlık + "Önerilen"
/// rozeti taşır.
class _PlanCard extends StatelessWidget {
  const _PlanCard({required this.spec});

  final _PlanSpec spec;

  void _onSelect(BuildContext context) {
    // Gerçek satın-alma henüz yok: in_app_purchase plugin + store ürünleri
    // ayrı bir manuel adımdır. Şimdilik nazikçe bilgi veriyoruz.
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text(
          'Abonelik satın alma yakında — store kurulumu tamamlandığında '
          'aktif olur.',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final highlighted = spec.highlighted;
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: highlighted ? LifeTokens.accentSoft : LifeTokens.bgInset,
        borderRadius: BorderRadius.circular(LifeTokens.radiusCard),
        border: Border.all(
          color: highlighted ? LifeTokens.accent : LifeTokens.line,
          width: highlighted ? 2 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Başlık satırı: plan adı + "Önerilen" rozeti ──────────
          Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              Text(spec.name, style: LifeType.h2(context)),
              if (highlighted) ...[
                const SizedBox(width: 10),
                const _RecommendedBadge(),
              ],
            ],
          ),
          const SizedBox(height: 4),
          Text(
            spec.tagline,
            style: LifeType.caption(context).copyWith(fontSize: 13),
          ),

          // ── Free için ek notlar (alan + geçmiş limiti) ───────────
          if (spec.tier == SubscriptionTier.free) ...[
            const SizedBox(height: LifeTokens.space2),
            Text(
              'Tek alan · Son $kFreeHistoryDays gün',
              style: LifeType.caption(context).copyWith(
                fontSize: 12,
                color: LifeTokens.inkTertiary,
              ),
            ),
          ],

          const SizedBox(height: LifeTokens.space3),

          // ── Özellik listesi: her yetenek için ✓/✗ ────────────────
          for (final row in _capabilityRows)
            _FeatureRow(
              label: row.label,
              included: TierPolicy.allows(spec.tier, row.cap),
            ),

          const SizedBox(height: LifeTokens.space4),

          // ── CTA butonu (Tam → accent vurgulu) ────────────────────
          SizedBox(
            width: double.infinity,
            child: LifeButton(
              label: spec.ctaLabel,
              icon: highlighted ? Icons.arrow_forward : null,
              style: highlighted
                  ? LifeButtonStyle.accent
                  : LifeButtonStyle.primary,
              onPressed: () => _onSelect(context),
            ),
          ),
        ],
      ),
    );
  }
}

/// "Önerilen" rozeti — accent zeminli küçük pill.
class _RecommendedBadge extends StatelessWidget {
  const _RecommendedBadge();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: LifeTokens.accent,
        borderRadius: BorderRadius.circular(LifeTokens.radiusPill),
      ),
      child: Text(
        'Önerilen',
        style: LifeType.caption(context).copyWith(
          fontSize: 11,
          color: Colors.white,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}

/// Tek özellik satırı: ✓ (success) / ✗ (tertiary) + etiket. Dahil edilmeyen
/// özellik soluklaşır → kullanıcı planlar arası farkı hızla tarar.
class _FeatureRow extends StatelessWidget {
  const _FeatureRow({required this.label, required this.included});

  final String label;
  final bool included;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 5),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            included ? Icons.check : Icons.close,
            size: 16,
            color: included ? LifeTokens.success : LifeTokens.inkTertiary,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: LifeType.body(context).copyWith(
                fontSize: 14,
                color:
                    included ? LifeTokens.inkPrimary : LifeTokens.inkTertiary,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
