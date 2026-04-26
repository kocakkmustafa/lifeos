import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:go_router/go_router.dart';

import 'package:lifeos/shared/theme/glass_theme.dart';
import 'package:lifeos/shared/widgets/glass_card.dart';
import 'package:lifeos/features/health/screens/bloodwork/bloodwork_catalog.dart';

/// Bloodwork hub — panel grid + recent entries CTA.
///
/// Deep links:
/// - `/health/bloodwork` → this screen
/// - `/health/bloodwork/panel/:id` → panel with marker list
/// - `/health/bloodwork/marker/:id` → single marker detail
/// - `/health/bloodwork/entry` → value entry form
class BloodworkScreen extends StatelessWidget {
  const BloodworkScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: GlassTheme.bgPrimary,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverAppBar(
              backgroundColor: Colors.transparent,
              pinned: true,
              expandedHeight: 120,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back_ios_rounded,
                    color: GlassTheme.textPrimary, size: 20),
                tooltip: 'Geri',
                onPressed: () => context.pop(),
              ),
              flexibleSpace: FlexibleSpaceBar(
                titlePadding:
                    const EdgeInsets.only(left: 56, bottom: 16, right: 16),
                title: Text('Kan Tahlili',
                    style: GlassTheme.manrope(
                        fontSize: 22, fontWeight: FontWeight.w700)),
              ),
              actions: [
                IconButton(
                  icon: const Icon(Icons.add_rounded,
                      color: GlassTheme.primary, size: 26),
                  tooltip: 'Yeni tahlil ekle',
                  onPressed: () {
                    HapticFeedback.lightImpact();
                    context.push('/health/bloodwork/entry');
                  },
                ),
              ],
            ),
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  _IntroPanel(),
                  const SizedBox(height: 12),
                  _MedicalDisclaimer(),
                  const SizedBox(height: 20),
                  Text('Paneller',
                      style: GlassTheme.manrope(
                          fontSize: 17, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  ...kBloodPanels.map((p) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: _PanelCard(panel: p),
                      )),
                  const SizedBox(height: 16),
                  Text('Kategoriler',
                      style: GlassTheme.manrope(
                          fontSize: 17, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 12),
                  _CategoryGrid(),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MedicalDisclaimer extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
      decoration: BoxDecoration(
        color: const Color(0xFFFF9800).withValues(alpha: 0.08),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
            color: const Color(0xFFFF9800).withValues(alpha: 0.35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.medical_information_outlined,
              color: Color(0xFFFF9800), size: 18),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Bu uygulama tanı koymaz ve tıbbi öneri vermez. '
              'Sonuçlarınızı her zaman bir hekimle değerlendirin. '
              'Acil durumlarda 112\'yi arayın.',
              style: GlassTheme.manrope(
                fontSize: 12,
                color: const Color(0xFFFFC68A),
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _IntroPanel extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return GlassCard(
      padding: const EdgeInsets.all(18),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: GlassTheme.primary.withValues(alpha: 0.12),
              border: Border.all(
                  color: GlassTheme.primary.withValues(alpha: 0.3)),
            ),
            child: const Icon(Icons.bloodtype_rounded,
                color: GlassTheme.primary, size: 22),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('${kBloodMarkers.length} marker izleme',
                    style: GlassTheme.headingSmall),
                const SizedBox(height: 4),
                const Text(
                  'Her değeri referans ve optimal aralıklarla karşılaştır; trend grafiği ile değişimi gör.',
                  style: GlassTheme.bodySmall,
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PanelCard extends StatelessWidget {
  final BloodPanel panel;
  const _PanelCard({required this.panel});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: () {
        HapticFeedback.selectionClick();
        context.push('/health/bloodwork/panel/${panel.id}');
      },
      padding: const EdgeInsets.all(16),
      semanticLabel: '${panel.name} paneli, ${panel.markerIds.length} marker',
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(GlassTheme.radiusMd),
              color: panel.accent.withValues(alpha: 0.12),
              border: Border.all(color: panel.accent.withValues(alpha: 0.3)),
            ),
            child: Icon(panel.icon, color: panel.accent, size: 24),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(panel.name,
                    style: GlassTheme.manrope(
                        fontSize: 16, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(panel.tagline,
                    style: GlassTheme.bodySmall, maxLines: 1),
                const SizedBox(height: 6),
                Text('${panel.markerIds.length} marker',
                    style: GlassTheme.label
                        .copyWith(color: panel.accent)),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded,
              color: GlassTheme.textTertiary, size: 22),
        ],
      ),
    );
  }
}

class _CategoryGrid extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: BloodMarkerCategory.values.map((c) {
        final count =
            kBloodMarkers.where((m) => m.category == c).length;
        return Container(
          padding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
          decoration: BoxDecoration(
            color: GlassTheme.cardGlass,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: GlassTheme.cardBorder),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(c.icon, size: 14, color: GlassTheme.primary),
              const SizedBox(width: 6),
              Text(c.label,
                  style: GlassTheme.bodySmall.copyWith(
                      color: GlassTheme.textPrimary,
                      fontWeight: FontWeight.w500)),
              const SizedBox(width: 6),
              Text('$count',
                  style: GlassTheme.label
                      .copyWith(color: GlassTheme.textTertiary)),
            ],
          ),
        );
      }).toList(),
    );
  }
}

// ══════════════════════════════════════════════════════════════════════════
// Panel detail — list markers in a panel
// ══════════════════════════════════════════════════════════════════════════

class BloodworkPanelScreen extends StatelessWidget {
  final String panelId;
  const BloodworkPanelScreen({super.key, required this.panelId});

  @override
  Widget build(BuildContext context) {
    final panel = kBloodPanels.firstWhere((p) => p.id == panelId,
        orElse: () => kBloodPanels.first);
    final markers = panel.markerIds
        .map(findMarker)
        .whereType<BloodMarker>()
        .toList();

    return Scaffold(
      backgroundColor: GlassTheme.bgPrimary,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back_ios_rounded,
              color: GlassTheme.textPrimary, size: 20),
          tooltip: 'Geri',
          onPressed: () => context.pop(),
        ),
        title: Text(panel.name,
            style: GlassTheme.manrope(
                fontSize: 18, fontWeight: FontWeight.w600)),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 0, 16, 32),
          children: [
            GlassCard(
              padding: const EdgeInsets.all(18),
              borderColor: panel.accent.withValues(alpha: 0.3),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(panel.icon, color: panel.accent, size: 22),
                      const SizedBox(width: 10),
                      Text(panel.tagline,
                          style: GlassTheme.bodyMedium.copyWith(
                              color: GlassTheme.textPrimary,
                              fontWeight: FontWeight.w500)),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(panel.description, style: GlassTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(height: 20),
            Text('${markers.length} marker',
                style: GlassTheme.label
                    .copyWith(color: GlassTheme.textTertiary)),
            const SizedBox(height: 8),
            ...markers.map((m) => Padding(
                  padding: const EdgeInsets.only(bottom: 10),
                  child: _MarkerRow(marker: m),
                )),
          ],
        ),
      ),
    );
  }
}

class _MarkerRow extends StatelessWidget {
  final BloodMarker marker;
  const _MarkerRow({required this.marker});

  @override
  Widget build(BuildContext context) {
    return GlassCard(
      onTap: () {
        HapticFeedback.selectionClick();
        context.push('/health/bloodwork/marker/${marker.id}');
      },
      padding: const EdgeInsets.all(14),
      child: Row(
        children: [
          Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: GlassTheme.cardGlass,
              border: Border.all(color: GlassTheme.cardBorder),
            ),
            child: Icon(marker.category.icon,
                size: 18, color: GlassTheme.textSecondary),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(marker.name,
                    style: GlassTheme.manrope(
                        fontSize: 14, fontWeight: FontWeight.w600)),
                const SizedBox(height: 2),
                Text(
                  '${marker.refLow.toStringAsFixed(marker.refLow < 10 ? 1 : 0)} – '
                  '${marker.refHigh.toStringAsFixed(marker.refHigh < 10 ? 1 : 0)} ${marker.unit}',
                  style: GlassTheme.bodySmall,
                ),
              ],
            ),
          ),
          const Icon(Icons.chevron_right_rounded,
              color: GlassTheme.textTertiary, size: 20),
        ],
      ),
    );
  }
}
